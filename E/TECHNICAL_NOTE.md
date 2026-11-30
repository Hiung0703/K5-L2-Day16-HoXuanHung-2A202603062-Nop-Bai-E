# Technical note: why KITTI label mapping is appropriate

## Source

The team uses the official KITTI Object Detection training labels and the official development kit:

- https://www.cvlibs.net/datasets/kitti/eval_object.php
- https://www.cvlibs.net/datasets/kitti/

The KITTI labels provide object class names and 2D image boxes in pixel coordinates. The devkit documents the label format and evaluation conventions, including special handling for `DontCare` regions.

## Problem and hypothesis

The same physical concept can appear under several source labels. For the target guideline, `Car`, `Van` and `Truck` belong to one target concept, `vehicle`. `Pedestrian` maps to `person`, while `Cyclist` remains its own target class. `DontCare`, `Tram` and `Misc` should not be forced into a target class without an explicit rule.

Hypothesis: an explicit mapping table plus a separate review state for ambiguous classes will reduce semantic errors while preserving the original bounding box.

## Why this method fits the problem

This is a label-conversion task, not a detector-training task. The source already contains reviewed boxes, so the PoC should preserve `x1,y1,x2,y2` and change only semantic fields and review flags. The method is therefore deterministic, auditable and reproducible from the source label files.

## Verification design

The pipeline compares two methods on the same 60 annotations:

1. Baseline: keep the source class name and mark the annotation converted.
2. Proposed: apply the mapping table and retain `review` or `ignore` when the source class is ambiguous.

The pipeline also reads every selected PNG to verify image dimensions and checks that each expected box lies within the image bounds.

## Limitation

The resulting score measures mapping correctness against an expected guideline, not object-detection accuracy, mAP or leaderboard performance. The source and transformed data remain subject to the lab's sharing approval.
