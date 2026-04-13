# Safeguarded Scheduling of Resource-Constrained Defense Actions with a Consequence Surrogate: A Grid Scale-Up Case Study

This repository is the **review artifact** for the TPWRS submission.

## What this artifact supports
This artifact supports two reproducibility modes:

1. **Quick reproduce**: rebuild the final stage comparison, final summary bundle, and the compact paper table from frozen JSON results.
2. **Extended reproduce**: rerun the **main result** (`transfer_frozen_dev`) confirm pipeline on the frozen case39 banks and the frozen case14 development-time winner summary.

The main paper result is:

- **`native_clean_attack_test_with_frozen_case14_dev`**

The stage roles are:

- Main result: `transfer_frozen_dev`
- Mechanism/isolation: `source_fixed_replay`
- Repair attempt: `source_anchor`
- Protocol-compliant negative control: `local_protected`
- Protocol-violating stress test: `local_unconstrained`

## Directory layout
- `configs/`, `models/`, `utils/`: minimal runtime code needed for confirm reruns.
- `metric/case39/`: frozen case39 artifact set including main-result manifests, banks, and summaries.
- `metric/case39_compare/`: stage comparison bundle.
- `metric/case39_final_bundle/`: final stage bundle used for paper packaging.
- `metric/case39_source_fixed_replay/`, `metric/case39_source_anchor/`, `metric/case39_localretune/`, `metric/case39_localretune_protectedec/`: supporting mechanism / repair / control stages.
- `saved_model/case39/checkpoint_rnn.pt`: frozen case39 detector checkpoint.
- `scripts/reproduce_review.sh`: quick reproduce.
- `scripts/reproduce_main_confirm.sh`: extended reproduce of the main result.

## Quick start
Create a clean environment and install review dependencies:

```bash
python -m venv .venv-review
source .venv-review/bin/activate
pip install -r requirements-review.txt
```

### Quick reproduce
```bash
bash scripts/reproduce_review.sh
```

### Extended reproduce
```bash
bash scripts/reproduce_main_confirm.sh
```

## Expected main-result numbers
For the main result (`transfer_frozen_dev`), the merged 8-holdout oracle metrics are:

- slot1: recall `0.0916625`, unnecessary `13.5`, cost `0.388106625`
- slot2: recall `0.177225`, unnecessary `17.5`, cost `0.557481375`

## Notes
- This artifact is intentionally frozen to support review-time reproducibility.
- Raw load/PV CSVs are **not required** for the default review path; see `DATA.md`.
- GPUs are **not required** for the default review path.
