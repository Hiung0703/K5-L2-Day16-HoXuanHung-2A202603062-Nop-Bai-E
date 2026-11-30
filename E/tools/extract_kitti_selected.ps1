$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Net.Http

$url = 'https://s3.eu-central-1.amazonaws.com/avg-kitti/data_object_image_2.zip'
$outDir = Join-Path $PSScriptRoot '..\kitti\images\training\image_2'
$ids = @(Import-Csv (Join-Path $PSScriptRoot '..\evidence\annotations.csv') | Where-Object method -eq 'expected' | Select-Object -ExpandProperty sample_id -Unique | ForEach-Object { $_.Substring($_.Length - 6) })
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$client = [System.Net.Http.HttpClient]::new()
$client.Timeout = [TimeSpan]::FromMinutes(20)
function Get-RangeBytes([Int64]$start, [Int64]$end) {
  $request = [System.Net.Http.HttpRequestMessage]::new([System.Net.Http.HttpMethod]::Get, $url)
  $request.Headers.Range = [System.Net.Http.Headers.RangeHeaderValue]::new($start, $end)
  $response = $client.SendAsync($request).GetAwaiter().GetResult()
  $null = $response.EnsureSuccessStatusCode()
  return $response.Content.ReadAsByteArrayAsync().GetAwaiter().GetResult()
}
function U16([byte[]]$b, [int]$i) { return [BitConverter]::ToUInt16($b, $i) }
function U32([byte[]]$b, [int]$i) { return [BitConverter]::ToUInt32($b, $i) }

# Official Content-Length reported by the KITTI S3 object (verified with HTTP HEAD).
$total = [Int64]12569945557
$tailStart = [Math]::Max([Int64]0, $total - 65557)
$tail = Get-RangeBytes $tailStart ($total - 1)
$eocd = -1
for ($i = $tail.Length - 22; $i -ge 0; $i--) {
  if ((U32 $tail $i) -eq 0x06054b50) { $eocd = $i; break }
}
if ($eocd -lt 0) { throw 'ZIP end record not found' }
$centralSize = [Int64](U32 $tail ($eocd + 12))
$centralOffset = [Int64](U32 $tail ($eocd + 16))
if ($centralOffset -eq 4294967295 -or $centralSize -eq 4294967295) {
  $zip64 = -1
  for ($i = $tail.Length - 56; $i -ge 0; $i--) {
    if ((U32 $tail $i) -eq 0x06064b50) { $zip64 = $i; break }
  }
  if ($zip64 -lt 0) { throw 'ZIP64 end record not found' }
  $centralSize = [BitConverter]::ToInt64($tail, $zip64 + 40)
  $centralOffset = [BitConverter]::ToInt64($tail, $zip64 + 48)
}
$central = Get-RangeBytes $centralOffset ($centralOffset + $centralSize - 1)
Write-Output "ZIP total=$total centralOffset=$centralOffset centralSize=$centralSize centralBytes=$($central.Length)"

Add-Type @"
using System;
using System.Collections.Generic;
using System.Text;
public static class FastZipIndex {
  static ushort U16(byte[] b, int p) { return (ushort)(b[p] | (b[p+1] << 8)); }
  static uint U32(byte[] b, int p) { return (uint)(b[p] | (b[p+1] << 8) | (b[p+2] << 16) | (b[p+3] << 24)); }
  static long U64(byte[] b, int p) { ulong v=0; for(int i=0;i<8;i++) v |= ((ulong)b[p+i]) << (8*i); return (long)v; }
  public static Dictionary<string,long[]> Find(byte[] b, string[] ids) {
    var wanted = new HashSet<string>(ids); var result = new Dictionary<string,long[]>(); int p=0;
    while(p <= b.Length-46 && U32(b,p)==0x02014b50) {
      int nl=U16(b,p+28), xl=U16(b,p+30), cl=U16(b,p+32); string name=Encoding.UTF8.GetString(b,p+46,nl);
      if(name.EndsWith(".png") && name.Contains("image_2/")) { string id=name.Substring(name.Length-10,6); if(wanted.Contains(id)) {
        long cs=U32(b,p+20), us=U32(b,p+24), lo=U32(b,p+42); int ep=p+46+nl, end=ep+xl;
        if(cs==4294967295L || us==4294967295L || lo==4294967295L) { int q=ep; while(q+4<=end) { int tag=U16(b,q), sz=U16(b,q+2); q+=4; if(tag==1) { if(us==4294967295L){us=U64(b,q);q+=8;} if(cs==4294967295L){cs=U64(b,q);q+=8;} if(lo==4294967295L){lo=U64(b,q);q+=8;} break; } q+=sz; } }
        result[id]=new long[]{U16(b,p+10),cs,us,lo};
      } }
      p += 46+nl+xl+cl;
    }
    return result;
  }
}
"@

$entries = @{}
$parsed = [FastZipIndex]::Find($central, [string[]]$ids)
foreach($key in $parsed.Keys) {
  $value=$parsed[$key]
  $entries[$key] = [pscustomobject]@{ Method=$value[0]; Compressed=$value[1]; Uncompressed=$value[2]; Offset=$value[3]; Name="training/image_2/$key.png" }
}
if ($entries.Count -ne $ids.Count) { throw "Expected $($ids.Count) image entries, found $($entries.Count)" }

foreach ($id in $ids) {
  $entry = $entries[$id]
  $local = Get-RangeBytes $entry.Offset ($entry.Offset + 30 + 65535)
  $localNameLen = U16 $local 26
  $localExtraLen = U16 $local 28
  $dataStart = $entry.Offset + 30 + $localNameLen + $localExtraLen
  $compressed = Get-RangeBytes $dataStart ($dataStart + $entry.Compressed - 1)
  $target = Join-Path $outDir "$id.png"
  if ($entry.Method -eq 0) {
    [IO.File]::WriteAllBytes($target, $compressed)
  } elseif ($entry.Method -eq 8) {
    $input = [IO.MemoryStream]::new()
    $input.Write($compressed, 0, $compressed.Length)
    $input.Position = 0
    $deflate = [IO.Compression.DeflateStream]::new($input, [IO.Compression.CompressionMode]::Decompress)
    $output = [IO.MemoryStream]::new()
    $deflate.CopyTo($output)
    [IO.File]::WriteAllBytes($target, $output.ToArray())
    $deflate.Dispose(); $output.Dispose(); $input.Dispose()
  } else { throw "Unsupported compression method $($entry.Method) for $id" }
  Write-Output "$id $($entry.Uncompressed) bytes -> $target"
}
