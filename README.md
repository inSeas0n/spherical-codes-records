<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/hero-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="assets/hero-light.svg">
    <img alt="Improved Spherical Codes (v1.3.0: GEO-06 World Records, 105 KKT Codes & Pure-Init Lean 4.36.0 Fibered LP Duality)" src="assets/hero-light.svg" width="100%">
  </picture>
</p>

<p align="center">
  <a href="https://github.com/inSeas0n/spherical-codes-records/releases"><img src="https://img.shields.io/github/v/release/inSeas0n/spherical-codes-records?style=flat-square&color=01ad57&label=Release" alt="Release v1.3.0"></a>
  <a href="https://doi.org/10.5281/zenodo.25784361"><img src="https://img.shields.io/badge/DOI-10.5281%2Fzenodo.25784361-01ad57?style=flat-square" alt="v1.3.0 Archival DOI"></a>
  <a href="https://doi.org/10.5281/zenodo.25025971"><img src="https://img.shields.io/badge/Concept_DOI-10.5281%2Fzenodo.25025971-0d7a44?style=flat-square" alt="Concept DOI"></a>
  <a href="https://github.com/inSeas0n/spherical-codes-records/actions/workflows/verify.yml"><img src="https://img.shields.io/github/actions/workflow/status/inSeas0n/spherical-codes-records/verify.yml?branch=main&style=flat-square&label=CI" alt="CI Status"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT_%2F_CC0--1.0-3085ff?style=flat-square" alt="License: MIT / CC0-1.0"></a>
  <a href="https://jordanendres.com/records#spherical-codes"><img src="https://img.shields.io/badge/Showcase-jordanendres.com-7472fe?style=flat-square" alt="Interactive Showcase"></a>
</p>

<!-- fleet:constellation:start -->
> **[@inSeas0n Research Constellation](https://github.com/inSeas0n)** · [Pillar I · Geometry](https://jordanendres.com/records) · Related: [`grassmannian-records`](https://github.com/inSeas0n/grassmannian-records) · [`lattice-quantizer-records`](https://github.com/inSeas0n/lattice-quantizer-records) · [`relu-cone-packing`](https://github.com/inSeas0n/relu-cone-packing) · [Agent Index](llms.txt) · [All 16 Repos](https://github.com/inSeas0n/inSeas0n/blob/main/docs/CATALOG.md)
<!-- fleet:constellation:end -->

# Improved Spherical Codes (`v1.3.0`)

This public-domain archival dataset pairs **two `v1.3.0` `GEO-06` certified world records** — `(11, 302)` (`0.455292152500`) and $`K(14, 3/10) \ge 192`$ (`0.299477022614`) — and **Pure-`Init` Lean 4.36.0 Fibered LP duality** (`arXiv:2607.25254`, `20` theorems, `64` golden vectors) with **105 KKT-optimal spherical codes across 17 dimensions** (`+ 63` tier-2 codes). All **222 Lean 4.36.0 files** (`112` pos + `110` neg, `1,798` pos theorems, `38` Palomar 5-kernel theorems) use `0 sorryAx`, `0 native_decide`, and `0 Classical.choice`.

| Release Wave | Records / Proofs | Dimensions | Baseline | Guarantee | Highlight | Lean 4.36.0 |
| :--- | :---: | :--- | :--- | :---: | :--- | :---: |
| **`v1.3.0` GEO-06 + LP** | **2 GEO-06 + LP** | `11, 14` + `2607.25254` | Dec 28, 2026 | Exact `ℤ` + Arb100 + `≤{propext}` | $`K(14,3/10)\ge 192`$, `(11,302)`, `20` LP thms | **12** (7 pos / 5 neg) |
| **`v1.2.0` KKT** | **13** | `7, 8, 11..15` | Dec 14, 2026 | `kkt_res <= 1.03e-11` | `-0.004848` `(13, 424)`, 4 $`K(d,p/q)`$ leaps | **26** (13 pos / 13 neg) |
| **`v1.1.0` KKT** | **11** | `8, 10, 13, 20, 21, 26` | Dec 11, 2026 | `kkt_res <= 6.80e-13` | `-0.005463` `(8, 398)` live cliff beat | **22** (11 pos / 11 neg) |
| **`v1.0.1` KKT** | **81** | `8, 12, 16..18, 21, 24, 25, 31` | Dec 9, 2026 | `kkt_res <= 7.66e-08` | `-0.012016` `(12, 282)` (`0.400 → 0.388`) | **162** (81 pos / 81 neg) |
| **`v1.0.1` Tier-2** | **63** | Archival pool | Dec 9, 2026 | Non-KKT archival | `codes/tier2_nonredundant/` | — |
| **Total (`v1.3.0`)** | **2 GEO-06 + 105 KKT** | **17 dims** + LP (`+63` T2) | 4 SHA-256 | **5-Kernel Palomar** | **5 $`K(d,p/q)`$ leaps + `64` LP vectors** | **222** (`112` / `110`) |

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/dims-chart-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="assets/dims-chart-light.svg">
    <img alt="105 KKT spherical codes across 17 dimensions plus v1.3.0 GEO-06 world records" src="assets/dims-chart-light.svg" width="100%">
  </picture>
</p>

## Quickstart & Verification

```bash
# 1. Exact rational cosine, pinned baseline diff, non-redundancy & SHA-256 check
python3 scripts/verify_codes.py --check-sha256

# 2. Unit, GEO-06 exact integer witness & 64-vector Fibered LP parity tests
python3 -m unittest discover -s tests -v
pytest -q tests/test_v13_geo06_records.py tests/test_fibered_lp_parity.py

# 3. Lean 4.36.0 kernel replay (Palomar Lake suite + standalone certs)
(cd lean && lake build) && python3 scripts/verify_codes.py --check-sha256 --check-lean --jobs 8
```

## Deep-Dive Documentation

- **[`docs/RECORDS.md`](docs/RECORDS.md)** — `v1.3.0` `GEO-06` records (`(11, 302)` & $`K(14, 3/10) \ge 192`$), 3 HOLD cells, Fibered LP summary, and 105-record KKT catalog.
- **[`docs/PROOFS.md`](docs/PROOFS.md)** — Exact rational `ceil12`, KKT tolerances, standalone Pure-`Nat` positive + 1-ULP negative certificates, and sharded CI.
- **[7-Page `CC-BY-4.0` Preprint PDF](https://jordanendres.com/papers/spherical-codes-records.pdf)** ([`paper/main.tex`](paper/main.tex)) — Monograph covering the 105 KKT baseline records & 210 Lean proofs.
- **[`llms.txt`](llms.txt) & [`AGENTS.md`](AGENTS.md)** — Machine discovery card and agent verification invariants.
- **Data & Proofs:** [`packings/`](packings/) · [`data/catalog_v1.3.0.json`](data/catalog_v1.3.0.json) · [`codes/kkt_upload_ready/`](codes/kkt_upload_ready/) · [`lean/`](lean/) ([`FiberedLpProofs.lean`](lean/FiberedLpProofs.lean), [`VerifyAxioms.lean`](lean/VerifyAxioms.lean)) · [`SHA256SUMS.txt`](SHA256SUMS.txt).

## Citation

**Author:** Jordan D. Endres (Independent Researcher · [jordanendres.com](https://jordanendres.com) · ORCID [`0009-0007-1081-324X`](https://orcid.org/0009-0007-1081-324X) · `jdendres93@gmail.com`)<br>
**DOIs:** `v1.3.0` [`10.5281/zenodo.25784361`](https://doi.org/10.5281/zenodo.25784361) · Concept [`10.5281/zenodo.25025971`](https://doi.org/10.5281/zenodo.25025971) · Prior: `v1.2.0` [`25193555`](https://doi.org/10.5281/zenodo.25193555), `v1.1.0` [`25107970`](https://doi.org/10.5281/zenodo.25107970), `v1.0.1` [`25025972`](https://doi.org/10.5281/zenodo.25025972) · Target: [spherical-codes.org](https://spherical-codes.org/) ([DSpace@MIT](https://hdl.handle.net/1721.1/153543)) · Metadata: [`CITATION.cff`](CITATION.cff) · [`codemeta.json`](codemeta.json)

<details>
<summary><strong>BibTeX (v1.3.0)</strong></summary>

```bibtex
@dataset{endres2026sphericalcodes,
  author       = {Jordan D. Endres},
  title        = {Improved Spherical Codes Across 17 Dimensions: 105 KKT Records, GEO-06 World Records, and Pure-Init Lean 4.36.0 Fibered LP Duality},
  year         = {2026},
  month        = dec,
  version      = {1.3.0},
  publisher    = {Zenodo},
  doi          = {10.5281/zenodo.25784361},
  url          = {https://doi.org/10.5281/zenodo.25784361}
}
```

</details>

## Licensing & Disclosures

- **Data, Coordinates, Tables & Lean Certificates (`codes/`, `packings/`, `baseline/`, `data/`, `lean/`, `SHA256SUMS.txt`):** Public domain under [`CC0-1.0`](LICENSE-DATA-CC0).
- **Verification & Generation Scripts (`scripts/`, `tests/`):** Open-source under [`MIT`](LICENSE).

*AI Assistance Disclosure: Research tooling, optimization scripts, and Lean 4 formalization scripts are developed with AI assistance (**Gemini 4 Neon xHigh**); all spherical-code records, exact rational checks, Fibered LP golden vectors, and 222 Lean 4.36.0 kernel proofs are independently machine-verified and human-reviewed.*

*Affiliation Disclaimer: This work is independent research by Jordan D. Endres and is not affiliated with, endorsed by, sponsored by, or officially connected to Google LLC, Google DeepMind, Alphabet Inc., or Springer Nature / Nature Portfolio. Preprints are self-published independent technical reports; any references to Gemini or Google products denote third-party tools used or evaluated, and all trademarks belong to their respective owners.*
