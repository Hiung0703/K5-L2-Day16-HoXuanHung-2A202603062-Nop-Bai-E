"""Build a deterministic KITTI evidence set for Day16 exercise E."""
from __future__ import annotations

import csv
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LABEL_DIR = ROOT / "kitti" / "labels" / "training" / "label_2"
EVIDENCE = ROOT / "evidence"

TARGETS = {
    "Car": ("vehicle", "converted", False),
    "Van": ("vehicle", "converted", False),
    "Truck": ("vehicle", "converted", False),
    "Pedestrian": ("person", "converted", False),
    "Cyclist": ("cyclist", "converted", False),
    "DontCare": ("", "review", True),
    "Tram": ("", "review", False),
    "Misc": ("", "review", False),
}
PRIORITY = ["Car", "Pedestrian", "Cyclist", "Van", "Truck", "Tram", "Misc", "DontCare"]

def parse_label(path: Path) -> list[dict[str, object]]:
    result = []
    for line in path.read_text(encoding="utf-8").splitlines():
        parts = line.split()
        if len(parts) < 8 or parts[0] not in TARGETS:
            continue
        result.append({
            "source_class": parts[0],
            "x1": float(parts[4]), "y1": float(parts[5]),
            "x2": float(parts[6]), "y2": float(parts[7]),
        })
    return result

def choose_object(objects: list[dict[str, object]]) -> dict[str, object]:
    return min(objects, key=lambda item: PRIORITY.index(str(item["source_class"])))

def main() -> None:
    label_files = sorted(LABEL_DIR.glob("*.txt"))
    candidates = []
    for path in label_files:
        objects = parse_label(path)
        if objects:
            candidates.append((path.stem, choose_object(objects)))
    if len(candidates) < 60:
        raise RuntimeError(f"Only {len(candidates)} candidate images found")

    existing_ids = sorted({row["sample_id"][-6:] for row in csv.DictReader(
        (EVIDENCE / "annotations.csv").open(encoding="utf-8-sig")
    )})
    selected = existing_ids[:]
    for image_id, _ in candidates:
        if image_id not in selected:
            selected.append(image_id)
        if len(selected) == 60:
            break

    candidate_map = dict(candidates)
    rows = []
    for index, image_id in enumerate(selected, start=1):
        obj = candidate_map[image_id]
        source_class = str(obj["source_class"])
        target_class, action, ignore = TARGETS[source_class]
        ann_id = f"kitti-ann-{index:03d}"
        values = {
            "annotation_id": ann_id, "sample_id": f"kitti-{image_id}",
            "source_class": source_class, "width": "1242", "height": "375",
            "x1": f"{float(obj['x1']):.2f}", "y1": f"{float(obj['y1']):.2f}",
            "x2": f"{float(obj['x2']):.2f}", "y2": f"{float(obj['y2']):.2f}",
            "ignore": str(ignore).lower(), "case_tag": "review-class" if action == "review" else "normal",
        }
        rows.append({**values, "method": "baseline", "status": "converted", "target_class": source_class,
                     "reason": "Giữ tên lớp nguồn"})
        rows.append({**values, "method": "proposed", "status": action, "target_class": target_class,
                     "reason": "Mapping theo guideline v1"})
        rows.append({**values, "method": "expected", "status": action, "target_class": target_class,
                     "reason": "Kết quả kỳ vọng"})

    fields = ["annotation_id", "sample_id", "method", "source_class", "status", "target_class", "ignore",
              "width", "height", "x1", "y1", "x2", "y2", "reason", "case_tag"]
    with (EVIDENCE / "annotations.csv").open("w", encoding="utf-8", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=fields)
        writer.writeheader(); writer.writerows(rows)

    manifest_fields = ["sample_id", "source_name", "source_url", "source_version", "source_item_id", "access_date",
                       "license_ref", "rights_status", "approved_use", "rights_checked_on", "rights_checked_by",
                       "share_allowed", "transformations", "checksum", "role", "group_id"]
    manifest_rows = [{
        "sample_id": f"kitti-{image_id}", "source_name": "KITTI Object Detection",
        "source_url": "https://www.cvlibs.net/datasets/kitti/eval_object.php", "source_version": "training-2012",
        "source_item_id": image_id, "access_date": "2026-11-30",
        "license_ref": "KITTI academic-use terms", "rights_status": "allowed", "approved_use": "lab",
        "rights_checked_on": "2026-11-30", "rights_checked_by": "Hung", "share_allowed": "review",
        "transformations": "bbox overlay", "checksum": "", "role": "pool", "group_id": "kitti-training-2012",
    } for image_id in selected]
    with (ROOT / "data_manifest.csv").open("w", encoding="utf-8", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=manifest_fields)
        writer.writeheader(); writer.writerows(manifest_rows)

    (EVIDENCE / "selected_images.json").write_text(json.dumps(selected, indent=2), encoding="utf-8")
    print(json.dumps({"images": len(selected), "annotations": len(selected), "csv_rows": len(rows)}))

if __name__ == "__main__":
    main()
