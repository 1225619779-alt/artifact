#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="$ROOT/artifact_review"
mkdir -p "$OUT"

export PYTHONUNBUFFERED=1
export DDET_CASE_NAME=case39

MANIFEST_V1="$ROOT/metric/case39/phase3_confirm_blind_v1/manifest.json"
MANIFEST_V2="$ROOT/metric/case39/phase3_confirm_blind_v2/manifest.json"
DEV_SUMMARY="$ROOT/metric/case14/phase3_oracle_family/screen_train_val_summary.json"

[[ -f "$MANIFEST_V1" ]] || { echo "Missing $MANIFEST_V1" >&2; exit 1; }
[[ -f "$MANIFEST_V2" ]] || { echo "Missing $MANIFEST_V2" >&2; exit 1; }
[[ -f "$DEV_SUMMARY" ]] || { echo "Missing $DEV_SUMMARY" >&2; exit 1; }

python "$ROOT/run_phase3_oracle_confirm.py" \
  --manifest "$MANIFEST_V1" \
  --dev_screen_summary "$DEV_SUMMARY" \
  --output "$OUT/reproduced_transfer_v1"

python "$ROOT/run_phase3_oracle_confirm.py" \
  --manifest "$MANIFEST_V2" \
  --dev_screen_summary "$DEV_SUMMARY" \
  --output "$OUT/reproduced_transfer_v2"

python - <<'PY'
import json
from pathlib import Path

root = Path("artifact_review")
v1 = json.load(open(root / "reproduced_transfer_v1" / "aggregate_summary.json", "r", encoding="utf-8"))
v2 = json.load(open(root / "reproduced_transfer_v2" / "aggregate_summary.json", "r", encoding="utf-8"))

def mean_of_two(a, b):
    return (a + b) / 2.0

merged = {"stage": "native_clean_attack_test_with_frozen_case14_dev"}
for slot in ["1", "2"]:
    merged.setdefault("merged_8_holdouts", {})[slot] = {}
    for key in ["phase3_oracle_upgrade", "phase3_proposed", "topk_expected_consequence"]:
        a = v1["merged_4_holdouts"][slot][key]
        b = v2["merged_4_holdouts"][slot][key]
        merged["merged_8_holdouts"][slot][key] = {
            "mean_recall": mean_of_two(a["mean_recall"], b["mean_recall"]),
            "mean_unnecessary": mean_of_two(a["mean_unnecessary"], b["mean_unnecessary"]),
            "mean_cost": mean_of_two(a["mean_cost"], b["mean_cost"]),
            "mean_served_ratio": mean_of_two(a["mean_served_ratio"], b["mean_served_ratio"]),
        }

out = root / "reproduced_transfer_merged.json"
json.dump(merged, open(out, "w", encoding="utf-8"), indent=2)
print(json.dumps(merged, indent=2))
PY
