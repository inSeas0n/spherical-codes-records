<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/hero-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="assets/hero-light.svg">
    <img alt="Improved Spherical Codes (v1.2.0: 105 KKT-Optimal Records + 210 Lean 4.36.0 Kernel Certificates)" src="assets/hero-light.svg" width="100%">
  </picture>
</p>

<p align="center">
  <a href="https://github.com/inSeas0n/spherical-codes-records/releases/tag/v1.2.0"><img src="https://img.shields.io/github/v/release/inSeas0n/spherical-codes-records?style=flat-square&color=01ad57&label=Release" alt="Release v1.2.0"></a>
  <a href="https://doi.org/10.5281/zenodo.25193555"><img src="https://img.shields.io/badge/v1.2.0_DOI-10.5281%2Fzenodo.25193555-01ad57?style=flat-square" alt="v1.2.0 DOI"></a>
  <a href="https://github.com/inSeas0n/spherical-codes-records/actions/workflows/verify.yml"><img src="https://img.shields.io/github/actions/workflow/status/inSeas0n/spherical-codes-records/verify.yml?branch=main&style=flat-square&label=CI" alt="CI Status"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT_%2F_CC0--1.0-3085ff?style=flat-square" alt="License: MIT / CC0-1.0"></a>
  <a href="https://jordanendres.com/records#spherical-codes"><img src="https://img.shields.io/badge/Showcase-jordanendres.com-7472fe?style=flat-square" alt="Interactive Showcase"></a>
</p>

<!-- fleet:constellation:start -->
> **[@inSeas0n Research Constellation](https://github.com/inSeas0n)** · [Pillar I · Geometry](https://jordanendres.com/records) · Related: [`grassmannian-records`](https://github.com/inSeas0n/grassmannian-records) · [`lattice-quantizer-records`](https://github.com/inSeas0n/lattice-quantizer-records) · [`relu-cone-packing`](https://github.com/inSeas0n/relu-cone-packing) · [Agent Index](llms.txt) · [All 16 Repos](https://github.com/inSeas0n/inSeas0n/blob/main/docs/CATALOG.md)
<!-- fleet:constellation:end -->

# Improved Spherical Codes (`v1.2.0`)

This public-domain archival dataset provides **105 KKT-optimal, strictly non-redundant spherical codes across 17 dimensions** (`D = 7..31`) beating pinned [`spherical-codes.org`](https://spherical-codes.org/) baselines — including four generalized kissing number $`K(d, p/q)`$ breakthroughs and exact `3/7` at `(14, 606)` — plus `63` separate tier-2 archival codes. Every upload-ready record is backed by exact rational Python verification and a paired standalone `Init`-only Pure-`Nat` Lean 4.36.0 positive witness and 1-ULP negative control (**210 Lean proofs**, `0 sorryAx`, `0 native_decide`).

| Release Wave | Codes | Dimensions | Pinned Baseline | KKT Residual | Peak `Δcos` / Highlight | Lean 4.36.0 |
| :--- | :---: | :--- | :--- | :---: | :--- | :---: |
| **`v1.2.0` KKT** | **13** | `7, 8, 11, 12, 13, 14, 15` | Dec 14, 2026 | `<= 1.03e-11` | `-0.004848` (`(13, 424)`, 4 $`K(d,p/q)`$ leaps, exact `3/7`) | **26** (13 pos + 13 neg) |
| **`v1.1.0` KKT** | **11** | `8, 10, 13, 20, 21, 26` | Dec 11, 2026 | `<= 6.80e-13` | `-0.005463` (`(8, 398)` live cliff beat) | **22** (11 pos + 11 neg) |
| **`v1.0.1` KKT** | **81** | `8, 12, 16..18, 21, 24, 25, 31` | Dec 9, 2026 | `<= 7.66e-08` | `-0.012016` (`(12, 282)`: `0.400000 → 0.387984`) | **162** (81 pos + 81 neg) |
| **`v1.0.1` Tier-2** | **63** | Non-redundant archival pool | Dec 9, 2026 | Archival (non-KKT) | Separated in `codes/tier2_nonredundant/` | — (not for table upload) |
| **Total (`v1.2.0`)** | **105 KKT** (+63 T2) | **17 dims** (`168` total) | 3 SHA-256 snapshots | **105/105 KKT** | **4 $`K(d, p/q)`$ breakthroughs** | **210** (`0` axioms/sorries) |

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/dims-chart-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="assets/dims-chart-light.svg">
    <img alt="105 KKT upload-ready spherical codes across 17 dimensions and peak pairwise cosine gains" src="assets/dims-chart-light.svg" width="100%">
  </picture>
</p>

## Quickstart & Independent Verification

```bash
# 1. Exact rational cosine, pinned baseline diff, non-redundancy & SHA-256 check (stdlib Python 3)
python3 scripts/verify_codes.py --check-sha256

# 2. Unit & negative-control test suite (stdlib Python 3)
python3 -m unittest discover -s tests -v

# 3. Full Lean 4.36.0 kernel verification across all 210 certificates (requires leanprover/lean4:v4.36.0)
python3 scripts/verify_codes.py --check-sha256 --check-lean --jobs 8
```

## Deep-Dive Documentation

- **[7-Page `CC-BY-4.0` Preprint PDF](https://jordanendres.com/papers/spherical-codes-records.pdf)** ([`paper/main.tex`](paper/main.tex)) — Full v1.2.0 monograph covering all 105 KKT records, 4 $`K(d,p/q)`$ breakthroughs & 210 Lean proofs.
- **[`docs/RECORDS.md`](docs/RECORDS.md)** — Complete 105-record KKT catalog, all 13 `v1.2.0` live breakthroughs, 17-dimension summary table, pinned baseline SHA-256 provenance, and `tier2_nonredundant/` separation policy.
- **[`docs/PROOFS.md`](docs/PROOFS.md)** — Exact rational `ceil12` & non-redundancy audit architecture, KKT tolerances, standalone Pure-`Nat` Lean 4.36.0 positive + 1-ULP negative certificates, and sharded CI commands.
- **[`llms.txt`](llms.txt) & [`AGENTS.md`](AGENTS.md)** — Machine discovery card (epistemic tiers, DOIs, key paths) and agent verification invariants.
- **Data & Proofs:** [`codes/kkt_upload_ready/`](codes/kkt_upload_ready/) (`105` codes) · [`codes/tier2_nonredundant/`](codes/tier2_nonredundant/) (`63` codes) · [`baseline/`](baseline/) · [`lean/`](lean/) (`210` Lean 4.36.0 files) · [`SHA256SUMS.txt`](SHA256SUMS.txt).

## Citation

**Author:** Jordan D. Endres (Independent Researcher · [jordanendres.com](https://jordanendres.com) · ORCID [`0009-0007-1081-324X`](https://orcid.org/0009-0007-1081-324X) · `jdendres93@gmail.com`)<br>
**DOIs:** `v1.2.0` [`10.5281/zenodo.25193555`](https://doi.org/10.5281/zenodo.25193555) · Concept [`10.5281/zenodo.25025971`](https://doi.org/10.5281/zenodo.25025971) *(prior: `v1.1.0` [`25107970`](https://doi.org/10.5281/zenodo.25107970), `v1.0.1` [`25025972`](https://doi.org/10.5281/zenodo.25025972))* · Target: [spherical-codes.org](https://spherical-codes.org/) ([DSpace@MIT](https://hdl.handle.net/1721.1/153543)) · Metadata: [`CITATION.cff`](CITATION.cff) · [`codemeta.json`](codemeta.json)

<details>
<summary><strong>BibTeX (v1.2.0)</strong></summary>

```bibtex
@dataset{endres2026sphericalcodes,
  author       = {Jordan D. Endres},
  title        = {One Hundred Five KKT-Optimal Improved Spherical Codes Across 17 Dimensions with 210 Lean 4.36.0 Kernel Certificates},
  year         = {2026},
  month        = dec,
  version      = {1.2.0},
  publisher    = {Zenodo},
  doi          = {10.5281/zenodo.25193555},
  url          = {https://doi.org/10.5281/zenodo.25193555}
}
```

</details>

## Licensing & Disclosures

- **Data, Coordinates, Tables & Lean Certificates (`codes/`, `baseline/`, `data/`, `lean/`, `SHA256SUMS.txt`):** Public domain under [`CC0-1.0`](LICENSE-DATA-CC0).
- **Verification & Generation Scripts (`scripts/`, `tests/`):** Open-source under [`MIT`](LICENSE).

*AI Assistance Disclosure: Research tooling, optimization scripts, and Lean 4 certificate generation scripts are developed with AI assistance (**Gemini 4 Neon xHigh**); all 105 KKT records, exact rational checks, baseline comparisons, and 210 Lean 4.36.0 kernel proofs are independently machine-verified and human-reviewed.*

*Affiliation Disclaimer: This work is independent research by Jordan D. Endres and is not affiliated with, endorsed by, sponsored by, or officially connected to Google LLC, Google DeepMind, Alphabet Inc., or Springer Nature / Nature Portfolio. Preprints are self-published independent technical reports; any references to Gemini or Google products denote third-party tools used or evaluated, and all trademarks belong to their respective owners.*
