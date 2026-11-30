import csv
import json
from pathlib import Path

from ultralytics import YOLO


ROOT = Path(__file__).resolve().parents[1]
IMAGE_DIR = ROOT / "kitti" / "images" / "training" / "image_2"
LABEL_DIR = ROOT / "kitti" / "labels" / "training" / "label_2"
OUT_DIR = ROOT / "evidence" / "yolo_smoke"
OUT_DIR.mkdir(parents=True, exist_ok=True)

COCO_TO_TARGET = {
    "car": "vehicle", "truck": "vehicle", "bus": "vehicle",
    "person": "person", "bicycle": "cyclist", "motorcycle": "cyclist",
}


def iou(a, b):
    x1, y1 = max(a[0], b[0]), max(a[1], b[1])
    x2, y2 = min(a[2], b[2]), min(a[3], b[3])
    inter = max(0, x2 - x1) * max(0, y2 - y1)
    area_a = max(0, a[2] - a[0]) * max(0, a[3] - a[1])
    area_b = max(0, b[2] - b[0]) * max(0, b[3] - b[1])
    union = area_a + area_b - inter
    return inter / union if union else 0.0


def read_gt(path):
    rows = []
    for line in path.read_text(encoding="utf-8").splitlines():
        parts = line.split()
        if len(parts) < 8 or parts[0] in {"DontCare", "Misc", "Tram"}:
            continue
        source = parts[0]
        target = "person" if source == "Pedestrian" else "cyclist" if source == "Cyclist" else "vehicle" if source in {"Car", "Van", "Truck"} else None
        if target:
            rows.append({"class": target, "box": list(map(float, parts[4:8]))})
    return rows


def main():
    ids = [p.stem for p in sorted(IMAGE_DIR.glob("*.png"))[:10]]
    model = YOLO("yolo11n.pt")
    all_results = []
    total_gt = total_matched = 0

    for image_id in ids:
        image_path = IMAGE_DIR / f"{image_id}.png"
        gt = read_gt(LABEL_DIR / f"{image_id}.txt")
        result = model.predict(source=str(image_path), conf=0.25, iou=0.45, verbose=False, save=False)[0]
        predictions = []
        for box, cls, conf in zip(result.boxes.xyxy.tolist(), result.boxes.cls.tolist(), result.boxes.conf.tolist()):
            name = model.names[int(cls)]
            target = COCO_TO_TARGET.get(name)
            if target:
                predictions.append({"class": target, "source_class": name, "confidence": round(float(conf), 4), "box": [round(float(x), 2) for x in box]})
        matched = 0
        used = set()
        for item in gt:
            candidates = [(iou(item["box"], p["box"]), j) for j, p in enumerate(predictions) if j not in used and p["class"] == item["class"]]
            if candidates:
                score, j = max(candidates)
                if score >= 0.5:
                    matched += 1
                    used.add(j)
        total_gt += len(gt)
        total_matched += matched
        annotated = result.plot()
        from PIL import Image
        Image.fromarray(annotated[:, :, ::-1]).save(OUT_DIR / f"{image_id}_yolo.png")
        all_results.append({"image_id": image_id, "ground_truth_objects": len(gt), "matched_iou50": matched, "predictions": predictions})

    summary = {
        "model": "YOLO11n pretrained (COCO)",
        "images": len(ids),
        "ground_truth_objects": total_gt,
        "matched_iou50": total_matched,
        "coverage_iou50": round(total_matched / total_gt, 4) if total_gt else 0,
        "note": "Smoke test only; not mAP. KITTI-to-COCO class mapping is approximate and model was not trained on KITTI.",
        "results": all_results,
    }
    (ROOT / "evidence" / "yolo_smoke_metrics.json").write_text(json.dumps(summary, indent=2), encoding="utf-8")
    print(json.dumps({k: summary[k] for k in ("model", "images", "ground_truth_objects", "matched_iou50", "coverage_iou50")}, ensure_ascii=False))


if __name__ == "__main__":
    main()
