from __future__ import annotations

import csv
import io
import json
import urllib.request
import zipfile
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
URL = "https://s3.eu-central-1.amazonaws.com/avg-kitti/data_object_image_2.zip"
image_dir = ROOT / "kitti" / "images" / "training" / "image_2"
overlay_dir = ROOT / "evidence" / "overlays"
image_dir.mkdir(parents=True, exist_ok=True)
overlay_dir.mkdir(parents=True, exist_ok=True)

class RemoteZip:
    def __init__(self, url: str, size: int):
        self.url = url
        self.size = size
        self.pos = 0

    def seek(self, offset: int, whence: int = 0) -> int:
        if whence == 0:
            self.pos = offset
        elif whence == 1:
            self.pos += offset
        elif whence == 2:
            self.pos = self.size + offset
        else:
            raise ValueError(whence)
        return self.pos

    def tell(self) -> int:
        return self.pos

    def seekable(self) -> bool:
        return True

    def read(self, n: int = -1) -> bytes:
        if n == 0:
            return b""
        end = self.size - 1 if n < 0 else min(self.size - 1, self.pos + n - 1)
        request = urllib.request.Request(self.url, headers={"Range": f"bytes={self.pos}-{end}"})
        with urllib.request.urlopen(request, timeout=120) as response:
            data = response.read()
        self.pos += len(data)
        return data

def load_rows():
    rows = []
    with (ROOT / "evidence" / "annotations.csv").open(encoding="utf-8-sig", newline="") as f:
        rows = list(csv.DictReader(f))
    return rows

rows = load_rows()
sample_ids = sorted({r["sample_id"].split("-")[-1] for r in rows})
remote = RemoteZip(URL, 12569945557)
with zipfile.ZipFile(remote) as zf:
    names = set(zf.namelist())
    for sample in sample_ids:
        name = f"training/image_2/{sample}.png"
        if name not in names:
            raise FileNotFoundError(name)
        target = image_dir / f"{sample}.png"
        if not target.exists():
            target.write_bytes(zf.read(name))

font = ImageFont.load_default()
for sample in sample_ids:
    source = image_dir / f"{sample}.png"
    image = Image.open(source).convert("RGB")
    draw = ImageDraw.Draw(image)
    sample_rows = [r for r in rows if r["sample_id"].endswith(sample) and r["method"] in {"baseline", "proposed"}]
    for row in sample_rows:
        x1, y1, x2, y2 = (float(row[k]) for k in ("x1", "y1", "x2", "y2"))
        color = (220, 50, 47) if row["method"] == "baseline" else (35, 140, 70)
        label = f"{row['method']}:{row['target_class'] or 'review'}"
        draw.rectangle((x1, y1, x2, y2), outline=color, width=3)
        draw.rectangle((x1, max(0, y1 - 12), x1 + 8 * len(label) + 4, y1), fill=color)
        draw.text((x1 + 2, max(0, y1 - 11)), label, fill=(255, 255, 255), font=font)
    image.save(overlay_dir / f"{sample}_baseline_vs_proposed.png")

dimensions = {}
for sample in sample_ids:
    with Image.open(image_dir / f"{sample}.png") as im:
        dimensions[sample] = {"width": im.width, "height": im.height}
(ROOT / "evidence" / "image_dimensions.json").write_text(json.dumps(dimensions, indent=2), encoding="utf-8")
print(json.dumps({"samples": sample_ids, "dimensions": dimensions, "overlays": len(sample_ids)}))
