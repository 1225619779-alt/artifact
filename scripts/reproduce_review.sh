#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="$ROOT/artifact_review"
mkdir -p "$OUT"

python - <<'PY'
import json
from pathlib import Path

root = Path(".").resolve()
out = root / "artifact_review"
out.mkdir(exist_ok=True)

paths = {
    "transfer_frozen_dev": root / "metric/case39/postrun_audits/20260409_231456/summary.json",
    "source_fixed_replay": root / "metric/case39_source_fixed_replay/postrun_bundle/summary.json",
    "source_anchor": root / "metric/case39_source_anchor/postrun_bundle/summary.json",
    "local_protected": root / "metric/case39_localretune_protectedec/postrun_bundle/summary.json",
    "local_unconstrained": root / "metric/case39_localretune/postrun_bundle/summary.json",
}

stages = {}
for label, p in paths.items():
    with open(p, "r", encoding="utf-8") as f:
        obj = json.load(f)
    stages[label] = obj

bundle = {
    "method": "artifact_review_rebuild",
    "stages": stages,
    "recommended_main_result": "transfer_frozen_dev",
    "recommended_claim": (
        "Native local dev selection drifts toward over-conservative policies, "
        "while source-frozen transfer behaves like regularization and yields "
        "the most useful risk-cost trade-off."
    ),
}

with open(out / "rebuilt_stage_compare.json", "w", encoding="utf-8") as f:
    json.dump(bundle, f, indent=2)

final_bundle = {
    "main_result": "transfer_frozen_dev",
    "roles": {
        "transfer_frozen_dev": "main result",
        "source_fixed_replay": "mechanism/isolation",
        "source_anchor": "repair attempt",
        "local_protected": "protocol-compliant negative control",
        "local_unconstrained": "protocol-violating stress test",
    },
    "oracle_slot_metrics": {
        label: {
            "slot1": obj["merged_8_holdouts"]["1"]["phase3_oracle_upgrade"],
            "slot2": obj["merged_8_holdouts"]["2"]["phase3_oracle_upgrade"],
        }
        for label, obj in stages.items()
    },
}
with open(out / "rebuilt_final_bundle.json", "w", encoding="utf-8") as f:
    json.dump(final_bundle, f, indent=2)

lines = [
    "# Rebuilt final stage table",
    "",
    "| Stage | slot1 recall | slot1 unnecessary | slot1 cost | slot2 recall | slot2 unnecessary | slot2 cost |",
    "|---|---:|---:|---:|---:|---:|---:|",
]
for label, obj in stages.items():
    s1 = obj["merged_8_holdouts"]["1"]["phase3_oracle_upgrade"]
    s2 = obj["merged_8_holdouts"]["2"]["phase3_oracle_upgrade"]
    lines.append(
        f"| {label} | {s1['mean_recall']:.6f} | {s1['mean_unnecessary']:.6f} | {s1['mean_cost']:.6f} | {s2['mean_recall']:.6f} | {s2['mean_unnecessary']:.6f} | {s2['mean_cost']:.6f} |"
    )
(out / "rebuilt_final_stage_table.md").write_text("\n".join(lines) + "\n", encoding="utf-8")

claim = (
    "Primary result: transfer_frozen_dev\n\n"
    "Interpretation: native local dev selection drifts toward over-conservative policies, "
    "while source-frozen transfer acts like regularization and yields the most useful risk-cost trade-off.\n"
)
(out / "rebuilt_claim_recommendation.md").write_text(claim, encoding="utf-8")

print(json.dumps({
    "rebuilt_stage_compare": str(out / "rebuilt_stage_compare.json"),
    "rebuilt_final_bundle": str(out / "rebuilt_final_bundle.json"),
    "rebuilt_final_stage_table": str(out / "rebuilt_final_stage_table.md"),
    "rebuilt_claim": str(out / "rebuilt_claim_recommendation.md"),
}, indent=2))
PY
