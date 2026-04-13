# Reproduce the TPWRS Artifact

## 1. Environment
Create a fresh Python environment and install the minimal review dependencies:

```bash
python -m venv .venv-review
source .venv-review/bin/activate
pip install -r requirements-review.txt
```

## 2. Quick reproduce (recommended for reviewers)
This path does **not** rerun measurement generation or training. It rebuilds the final comparison and final bundle from frozen stage summaries.

```bash
bash scripts/reproduce_review.sh
```

Expected outputs:
- `artifact_review/rebuilt_stage_compare.json`
- `artifact_review/rebuilt_final_bundle.json`
- `artifact_review/rebuilt_final_stage_table.md`
- `artifact_review/rebuilt_claim_recommendation.md`

## 3. Extended reproduce (main-result confirm rerun)
This path replays the paper’s main result using the frozen case39 banks and the frozen case14 development-time winner summary.

```bash
bash scripts/reproduce_main_confirm.sh
```

Expected outputs:
- `artifact_review/reproduced_transfer_v1/aggregate_summary.json`
- `artifact_review/reproduced_transfer_v2/aggregate_summary.json`
- `artifact_review/reproduced_transfer_merged.json`

Expected merged oracle metrics:
- slot1: recall `0.0916625`, unnecessary `13.5`, cost `0.388106625`
- slot2: recall `0.177225`, unnecessary `17.5`, cost `0.557481375`

## 4. What is intentionally not reproduced here
The default review artifact does **not** require reviewers to rerun:
- raw load/PV preprocessing,
- measurement generation from raw CSVs,
- full case39 detector retraining,
- exploratory / diagnostic / development-only scripts.

Those steps were used during research development and are documented in `DATA.md`, but they are not required to verify the paper’s frozen main results.
