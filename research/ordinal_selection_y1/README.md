# Ordinal model selection study

This directory holds the code, protocols, freeze records and aggregate results for the manuscript

> M. Y. Batur and M. Göktürk. *Which metric should choose the model? Selection criteria, class weighting and endpoint recall in tabular ordinal classification.* Submitted to *Computational Statistics*.

The submitted version corresponds to tag `compstat-v2`.

## Where to start

- [`manuscript_compstat/reproducibility/README.md`](manuscript_compstat/reproducibility/README.md): how every table, figure and number of the paper is regenerated from the aggregate outputs, how the five stages were run, and the current limits of rerunning the model fits from the original data.
- [`manuscript_compstat/reproducibility/DATA_SOURCES.csv`](manuscript_compstat/reproducibility/DATA_SOURCES.csv): for every data source, the provider, DOI, terms of use, whether redistribution is allowed, and the SHA-256 hashes.
- [`manuscript_compstat/`](manuscript_compstat/): the manuscript sources (`main.tex`, `supplement.tex`), the analysis scripts (`analysis/`) and the aggregate outputs (`analysis/out/`).

## Stages

| Stage | Content | Files |
|---|---|---|
| 1 | Pilot on the first tasks | `Y1_PILOT_PROTOCOL.md`, `PROTOCOL_FREEZE.json`, runner scripts at this level |
| 2 | Gate-v2 real-data stage and the controlled simulation | `gate_v2/` |
| 3 | Real-data extension to the remaining primary tasks | `m1_extension/` |
| 4 | Pre-specified robustness stage | `robustness_m2/` |
| 5 | Pre-registered validation on new sources, an ordinal family and median decoding | `validation_m5/`; the protocol was pushed in commit [`66e426e`](https://github.com/baturyusuf/XAI-thesis-work-1/commit/66e426e) before any stage-5 fit |

## Data and code rights

Raw data, identifiers and row-level predictions are not in the repository; `DATA_SOURCES.csv` says where each data set can be obtained. The proportional-odds estimator, the shared preprocessor and the RPS function come from the authors' public repository [`employee-performance-with-XAI`](https://github.com/baturyusuf/employee-performance-with-XAI) at commit `c7f7729`; the reproducibility guide explains how they are fetched and checked against `SOURCE_MANIFEST.json`.

## Records

The protocol freezes (`PROTOCOL_FREEZE.json` and the `FREEZE*.json` files of each stage) and the gate-v2 checkpoint (`gate_v2/CHECKPOINT_SELECTION.json`) list SHA-256 hashes of the files they cover. These records have not been changed since they were written. Two files covered by the checkpoint, this README and the pilot-stage status note `CURRENT_PROGRESS.md`, were later rewritten, and the status note was then removed; their checkpointed versions are kept byte for byte in [`gate_v2/sealed_copies/`](gate_v2/sealed_copies/), where they match the recorded hashes, and in commit `e5380b5`.

The files with the prefix `Y1_` at this level and in `gate_v2/` are the pilot-stage notes, audits and decisions. The review reports in `agent_reports/` were produced with the AI assistants declared in Section 3.8 of the manuscript. All of them are kept unchanged as part of the checkpointed record.
