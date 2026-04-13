# Data and Artifact Policy

## Bundled in this artifact
This artifact bundles the **derived artifacts** needed to reproduce the paper’s reported results:

- frozen case39 banks (`metric/case39/...`)
- frozen stage summaries and comparison bundles
- the frozen case39 checkpoint (`saved_model/case39/checkpoint_rnn.pt`)
- the frozen case14 development-time winner summary used by the main result replay

These are sufficient for the default review-time reproducibility path.

## Not bundled by default
The original raw load and PV CSV files are **not** redistributed in this review artifact.

## Raw-data provenance
During research development, raw load/PV inputs were obtained from external public sources and processed into derived artifacts.
In the original development repository, the readme states that the raw load data was cleaned from the UCI ElectricityLoadDiagrams20112014 dataset and the PV data was cleaned from Elia/Open Data, and that the repository expects raw files such as `load.csv` and `pv.csv` under `gen_data/raw_data/`.

For the review artifact, derived artifacts are provided so that reviewers do not need to rebuild the full raw-data pipeline.

## Why this choice
The paper’s main claims depend on the frozen confirm-stage artifacts and stage summaries, not on re-deriving raw measurements from scratch. The bundled derived artifacts therefore provide a lower-friction and more reliable review path.
