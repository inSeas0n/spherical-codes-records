<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/hero-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="assets/hero-light.svg">
    <img alt="Improved Spherical Codes (v1.0.1: 81 KKT-Optimal Records + 162 Lean 4.36.0 Kernel Certificates)" src="assets/hero-light.svg" width="100%">
  </picture>
</p>

<p align="center">
  <a href="https://github.com/inSeas0n/spherical-codes-records/releases/tag/v1.0.1"><img src="https://img.shields.io/github/v/release/inSeas0n/spherical-codes-records?style=flat-square&color=01ad57&label=Release" alt="Release v1.0.1"></a>
  <a href="https://doi.org/10.5281/zenodo.25025972"><img src="https://img.shields.io/badge/v1.0.1_DOI-10.5281%2Fzenodo.25025972-01ad57?style=flat-square" alt="v1.0.1 DOI"></a>
  <a href="https://doi.org/10.5281/zenodo.25025971"><img src="https://img.shields.io/badge/Concept_DOI-10.5281%2Fzenodo.25025971-5c6370?style=flat-square" alt="Concept DOI"></a>
  <a href="https://github.com/inSeas0n/spherical-codes-records/actions/workflows/verify.yml"><img src="https://img.shields.io/github/actions/workflow/status/inSeas0n/spherical-codes-records/verify.yml?branch=main&style=flat-square&label=CI" alt="Verify Spherical Codes & Lean 4.36.0 Proofs"></a>
  <a href="LICENSE-DATA-CC0"><img src="https://img.shields.io/badge/Data_%26_Proofs-CC0--1.0-30b89b?style=flat-square" alt="Data License: CC0-1.0"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/Code-MIT-3085ff?style=flat-square" alt="Code License: MIT"></a>
  <a href="https://orcid.org/0009-0007-1081-324X"><img src="https://img.shields.io/badge/ORCID-0009--0007--1081--324X-a6ce39?style=flat-square&logo=orcid&logoColor=white" alt="ORCID"></a>
  <a href="https://jordanendres.com/records#spherical-codes"><img src="https://img.shields.io/badge/Interactive_Showcase-jordanendres.com-7472fe?style=flat-square" alt="Interactive Showcase"></a>
</p>

# Improved Spherical Codes (`v1.0.1`: 81 KKT-Optimal Records + 162 Lean 4.36.0 Kernel Certificates)

**Author:** Jordan D. Endres (Independent Researcher — [jordanendres.com](https://jordanendres.com), [@inSeas0n](https://github.com/inSeas0n), [ORCID `0009-0007-1081-324X`](https://orcid.org/0009-0007-1081-324X), `jdendres93@gmail.com`)<br>
**Release:** `v1.0.1` (December 9, 2026) · **Version `v1.0.1` DOI:** [`10.5281/zenodo.25025972`](https://doi.org/10.5281/zenodo.25025972) *(Concept: [`10.5281/zenodo.25025971`](https://doi.org/10.5281/zenodo.25025971))* · **Target Table:** [spherical-codes.org](https://spherical-codes.org/) ([DSpace@MIT 1721.1/153543](https://hdl.handle.net/1721.1/153543))

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/dims-chart-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="assets/dims-chart-light.svg">
    <img alt="81 KKT upload-ready spherical codes across 9 dimensions and peak pairwise cosine gains" src="assets/dims-chart-light.svg" width="100%">
  </picture>
</p>

---

## Overview

This public-domain archival dataset provides **81 KKT-optimal (`kkt_res <= 7.66e-8`), strictly non-redundant spherical codes** across **9 dimensions** (`D = 8, 12, 16, 17, 18, 21, 24, 25, 31`) strictly improving the maximal pairwise inner product (`ceil12`) over the pinned December 9, 2026 [`spherical-codes.org`](https://spherical-codes.org/plain) table (`SHA-256: 03550a3bc54fe29bd1074b53f2453d67f3bb9cdbaeaea30a617a57d22abd431b`), together with **63 additional non-redundant tier-2 archival codes** (`144` non-redundant codes total).

Every single one of the **81 KKT upload-ready codes** is backed by:
- Exact unit-norm IEEE-754 float64 coordinates formatted directly for `spherical-codes.org` ingestion (`codes/kkt_upload_ready/`).
- A **standalone `Init`-only Pure-`Nat` Lean 4.36.0 positive witness certificate** (`lean/SphericalCert_d{D}_N{N}.lean`) certifying exact cardinality, coordinate dimension, nonzero integer norms, and strict cosine improvement over the `spherical-codes.org` baseline (`0 sorryAx`, `0 native_decide`, `0 Classical.choice`).
- A **companion 1-ULP tight negative soundness gate** (`lean/SphericalCert_d{D}_N{N}_Neg.lean`) where tightening `certP` by `10⁻¹²` is rejected by Lean 4.36.0's kernel (**162 Lean 4.36.0 proofs total**).

> **Why `tier2_nonredundant/` (63 codes) is separated from `kkt_upload_ready/` (81 codes):** `spherical-codes.org` warns that references for codes not optimized to 12 digits may be replaced. Only the **81 KKT-locked codes** (`kkt_res <= 7.66e-8`) are designated for table upload; the 63 non-KKT codes are preserved separately as open archival baselines for further polishing.

---

## Summary by Dimension (81 KKT Upload-Ready Codes)

| Dimension `D` | KKT Records | `N` Range | Peak `Δcos` Improvement | Standout Record |
| :---: | :---: | :---: | :---: | :--- |
| **`8`** | **26** | `N = 256..547` | **`-0.004732`** | `(8, 547)`: `0.659304045385 → 0.654572326962` |
| **`12`** | **8** | `N = 282..289` | **`-0.012016`** | `(12, 282)`: `0.400000000000 → 0.387983647016` |
| **`16`** | **1** | `N = 118..118` | **`-1.22e-07`** | `(16, 118)`: `0.192449782089 → 0.192449659898` |
| **`17`** | **2** | `N = 321..322` | **`-0.000336`** | `(17, 322)`: `0.286261358959 → 0.285925449186` |
| **`18`** | **15** | `N = 117..213` | **`-0.000114`** | `(18, 134)`: `0.190522957295 → 0.190408776552` |
| **`21`** | **1** | `N = 124..124` | **`-1.94e-09`** | `(21, 124)`: `0.140274068822 → 0.140274066883` |
| **`24`** | **22** | `N = 111..145` | **`-0.001153`** | `(24, 111)`: `0.108793243096 → 0.107639869741` |
| **`25`** | **3** | `N = 197..199` | **`-0.001635`** | `(25, 197)`: `0.151215950898 → 0.149581078550` |
| **`31`** | **3** | `N = 91..93` | **`-0.000181`** | `(31, 91)`: `0.069800653206 → 0.069619206264` |
| **Total** | **81** | **9 dims** | — | **162 Lean 4.36.0 proofs (81 pos + 81 1-ULP neg)** |

---

## Independent Verification

```bash
# 1. Exact rational cosine, pinned baseline diff, non-redundancy & SHA-256 check (stdlib Python 3)
python3 scripts/verify_codes.py --check-sha256

# 2. Full Lean 4.36.0 kernel verification across all 162 certificates
python3 scripts/verify_codes.py --check-sha256 --check-lean --jobs 8
```

---

## Complete Catalog of 81 KKT Upload-Ready Records

<details>
<summary><strong>Expand Complete 81-Record KKT Upload-Ready Catalog (All 9 Dimensions &amp; 162 Lean 4.36.0 Proofs)</strong></summary>

| `(D, N)` | File | Baseline `ceil12` | **New `ceil12` (Exact)** | **Improvement** | KKT Res | Lean 4.36.0 |
| :---: | :--- | :---: | :---: | :---: | :---: | :---: |
| `(8, 256)` | [`spherical_8_256.txt`](codes/kkt_upload_ready/spherical_8_256.txt) | `0.561451319189` | **`0.561443264766`** | **`-0.000008054`** | `5.11e-12` | [`Pos`](lean/SphericalCert_d8_N256.lean) / [`Neg`](lean/SphericalCert_d8_N256_Neg.lean) |
| `(8, 509)` | [`spherical_8_509.txt`](codes/kkt_upload_ready/spherical_8_509.txt) | `0.645671264268` | **`0.645670226700`** | **`-0.000001038`** | `9.57e-11` | [`Pos`](lean/SphericalCert_d8_N509.lean) / [`Neg`](lean/SphericalCert_d8_N509_Neg.lean) |
| `(8, 514)` | [`spherical_8_514.txt`](codes/kkt_upload_ready/spherical_8_514.txt) | `0.648311468509` | **`0.647587970179`** | **`-0.000723498`** | `1.88e-13` | [`Pos`](lean/SphericalCert_d8_N514.lean) / [`Neg`](lean/SphericalCert_d8_N514_Neg.lean) |
| `(8, 515)` | [`spherical_8_515.txt`](codes/kkt_upload_ready/spherical_8_515.txt) | `0.648311468509` | **`0.647587971039`** | **`-0.000723497`** | `1.25e-11` | [`Pos`](lean/SphericalCert_d8_N515.lean) / [`Neg`](lean/SphericalCert_d8_N515_Neg.lean) |
| `(8, 516)` | [`spherical_8_516.txt`](codes/kkt_upload_ready/spherical_8_516.txt) | `0.648311468509` | **`0.647624390171`** | **`-0.000687078`** | `5.56e-11` | [`Pos`](lean/SphericalCert_d8_N516.lean) / [`Neg`](lean/SphericalCert_d8_N516_Neg.lean) |
| `(8, 517)` | [`spherical_8_517.txt`](codes/kkt_upload_ready/spherical_8_517.txt) | `0.648311468509` | **`0.647959140079`** | **`-0.000352328`** | `2.13e-09` | [`Pos`](lean/SphericalCert_d8_N517.lean) / [`Neg`](lean/SphericalCert_d8_N517_Neg.lean) |
| `(8, 518)` | [`spherical_8_518.txt`](codes/kkt_upload_ready/spherical_8_518.txt) | `0.648311468509` | **`0.648142693470`** | **`-0.000168775`** | `9.36e-12` | [`Pos`](lean/SphericalCert_d8_N518.lean) / [`Neg`](lean/SphericalCert_d8_N518_Neg.lean) |
| `(8, 519)` | [`spherical_8_519.txt`](codes/kkt_upload_ready/spherical_8_519.txt) | `0.648643660245` | **`0.648340009883`** | **`-0.000303650`** | `1.86e-13` | [`Pos`](lean/SphericalCert_d8_N519.lean) / [`Neg`](lean/SphericalCert_d8_N519_Neg.lean) |
| `(8, 520)` | [`spherical_8_520.txt`](codes/kkt_upload_ready/spherical_8_520.txt) | `0.648643660245` | **`0.648643660244`** | **`-1.00e-12`** | `9.99e-13` | [`Pos`](lean/SphericalCert_d8_N520.lean) / [`Neg`](lean/SphericalCert_d8_N520_Neg.lean) |
| `(8, 521)` | [`spherical_8_521.txt`](codes/kkt_upload_ready/spherical_8_521.txt) | `0.650503509711` | **`0.650495864424`** | **`-0.000007645`** | `3.64e-09` | [`Pos`](lean/SphericalCert_d8_N521.lean) / [`Neg`](lean/SphericalCert_d8_N521_Neg.lean) |
| `(8, 524)` | [`spherical_8_524.txt`](codes/kkt_upload_ready/spherical_8_524.txt) | `0.652138238197` | **`0.650900715056`** | **`-0.001237523`** | `5.60e-08` | [`Pos`](lean/SphericalCert_d8_N524.lean) / [`Neg`](lean/SphericalCert_d8_N524_Neg.lean) |
| `(8, 528)` | [`spherical_8_528.txt`](codes/kkt_upload_ready/spherical_8_528.txt) | `0.652152511442` | **`0.651231608354`** | **`-0.000920903`** | `1.71e-11` | [`Pos`](lean/SphericalCert_d8_N528.lean) / [`Neg`](lean/SphericalCert_d8_N528_Neg.lean) |
| `(8, 530)` | [`spherical_8_530.txt`](codes/kkt_upload_ready/spherical_8_530.txt) | `0.652152511442` | **`0.651394519022`** | **`-0.000757992`** | `2.41e-11` | [`Pos`](lean/SphericalCert_d8_N530.lean) / [`Neg`](lean/SphericalCert_d8_N530_Neg.lean) |
| `(8, 531)` | [`spherical_8_531.txt`](codes/kkt_upload_ready/spherical_8_531.txt) | `0.652152511442` | **`0.651410626271`** | **`-0.000741885`** | `9.04e-11` | [`Pos`](lean/SphericalCert_d8_N531.lean) / [`Neg`](lean/SphericalCert_d8_N531_Neg.lean) |
| `(8, 532)` | [`spherical_8_532.txt`](codes/kkt_upload_ready/spherical_8_532.txt) | `0.652152511442` | **`0.651422010497`** | **`-0.000730501`** | `1.41e-10` | [`Pos`](lean/SphericalCert_d8_N532.lean) / [`Neg`](lean/SphericalCert_d8_N532_Neg.lean) |
| `(8, 533)` | [`spherical_8_533.txt`](codes/kkt_upload_ready/spherical_8_533.txt) | `0.652245445708` | **`0.651432572816`** | **`-0.000812873`** | `1.06e-09` | [`Pos`](lean/SphericalCert_d8_N533.lean) / [`Neg`](lean/SphericalCert_d8_N533_Neg.lean) |
| `(8, 534)` | [`spherical_8_534.txt`](codes/kkt_upload_ready/spherical_8_534.txt) | `0.652262162108` | **`0.651475146153`** | **`-0.000787016`** | `7.65e-10` | [`Pos`](lean/SphericalCert_d8_N534.lean) / [`Neg`](lean/SphericalCert_d8_N534_Neg.lean) |
| `(8, 535)` | [`spherical_8_535.txt`](codes/kkt_upload_ready/spherical_8_535.txt) | `0.652269118540` | **`0.651665100484`** | **`-0.000604018`** | `2.84e-12` | [`Pos`](lean/SphericalCert_d8_N535.lean) / [`Neg`](lean/SphericalCert_d8_N535_Neg.lean) |
| `(8, 536)` | [`spherical_8_536.txt`](codes/kkt_upload_ready/spherical_8_536.txt) | `0.653682053584` | **`0.651798065416`** | **`-0.001883988`** | `1.10e-10` | [`Pos`](lean/SphericalCert_d8_N536.lean) / [`Neg`](lean/SphericalCert_d8_N536_Neg.lean) |
| `(8, 537)` | [`spherical_8_537.txt`](codes/kkt_upload_ready/spherical_8_537.txt) | `0.653682053584` | **`0.652366815276`** | **`-0.001315238`** | `1.09e-09` | [`Pos`](lean/SphericalCert_d8_N537.lean) / [`Neg`](lean/SphericalCert_d8_N537_Neg.lean) |
| `(8, 542)` | [`spherical_8_542.txt`](codes/kkt_upload_ready/spherical_8_542.txt) | `0.653682053584` | **`0.653600994705`** | **`-0.000081059`** | `2.50e-11` | [`Pos`](lean/SphericalCert_d8_N542.lean) / [`Neg`](lean/SphericalCert_d8_N542_Neg.lean) |
| `(8, 543)` | [`spherical_8_543.txt`](codes/kkt_upload_ready/spherical_8_543.txt) | `0.653871811395` | **`0.653601513242`** | **`-0.000270298`** | `2.69e-08` | [`Pos`](lean/SphericalCert_d8_N543.lean) / [`Neg`](lean/SphericalCert_d8_N543_Neg.lean) |
| `(8, 544)` | [`spherical_8_544.txt`](codes/kkt_upload_ready/spherical_8_544.txt) | `0.653871811395` | **`0.653664134709`** | **`-0.000207677`** | `4.67e-10` | [`Pos`](lean/SphericalCert_d8_N544.lean) / [`Neg`](lean/SphericalCert_d8_N544_Neg.lean) |
| `(8, 545)` | [`spherical_8_545.txt`](codes/kkt_upload_ready/spherical_8_545.txt) | `0.653871811395` | **`0.653870099854`** | **`-0.000001712`** | `5.12e-13` | [`Pos`](lean/SphericalCert_d8_N545.lean) / [`Neg`](lean/SphericalCert_d8_N545_Neg.lean) |
| `(8, 546)` | [`spherical_8_546.txt`](codes/kkt_upload_ready/spherical_8_546.txt) | `0.654214632043` | **`0.654209371618`** | **`-0.000005260`** | `2.43e-13` | [`Pos`](lean/SphericalCert_d8_N546.lean) / [`Neg`](lean/SphericalCert_d8_N546_Neg.lean) |
| `(8, 547)` | [`spherical_8_547.txt`](codes/kkt_upload_ready/spherical_8_547.txt) | `0.659304045385` | **`0.654572326962`** | **`-0.004731718`** | `3.15e-09` | [`Pos`](lean/SphericalCert_d8_N547.lean) / [`Neg`](lean/SphericalCert_d8_N547_Neg.lean) |
| `(12, 282)` | [`spherical_12_282.txt`](codes/kkt_upload_ready/spherical_12_282.txt) | `0.400000000000` | **`0.387983647016`** | **`-0.012016353`** | `3.56e-12` | [`Pos`](lean/SphericalCert_d12_N282.lean) / [`Neg`](lean/SphericalCert_d12_N282_Neg.lean) |
| `(12, 283)` | [`spherical_12_283.txt`](codes/kkt_upload_ready/spherical_12_283.txt) | `0.400000000000` | **`0.394556233805`** | **`-0.005443766`** | `2.26e-11` | [`Pos`](lean/SphericalCert_d12_N283.lean) / [`Neg`](lean/SphericalCert_d12_N283_Neg.lean) |
| `(12, 284)` | [`spherical_12_284.txt`](codes/kkt_upload_ready/spherical_12_284.txt) | `0.400000000000` | **`0.394662393543`** | **`-0.005337606`** | `1.12e-12` | [`Pos`](lean/SphericalCert_d12_N284.lean) / [`Neg`](lean/SphericalCert_d12_N284_Neg.lean) |
| `(12, 285)` | [`spherical_12_285.txt`](codes/kkt_upload_ready/spherical_12_285.txt) | `0.400000000000` | **`0.394759364113`** | **`-0.005240636`** | `7.50e-11` | [`Pos`](lean/SphericalCert_d12_N285.lean) / [`Neg`](lean/SphericalCert_d12_N285_Neg.lean) |
| `(12, 286)` | [`spherical_12_286.txt`](codes/kkt_upload_ready/spherical_12_286.txt) | `0.400000000000` | **`0.395149367180`** | **`-0.004850633`** | `4.89e-09` | [`Pos`](lean/SphericalCert_d12_N286.lean) / [`Neg`](lean/SphericalCert_d12_N286_Neg.lean) |
| `(12, 287)` | [`spherical_12_287.txt`](codes/kkt_upload_ready/spherical_12_287.txt) | `0.400000000000` | **`0.396452369773`** | **`-0.003547630`** | `3.38e-10` | [`Pos`](lean/SphericalCert_d12_N287.lean) / [`Neg`](lean/SphericalCert_d12_N287_Neg.lean) |
| `(12, 288)` | [`spherical_12_288.txt`](codes/kkt_upload_ready/spherical_12_288.txt) | `0.400000000000` | **`0.396845644390`** | **`-0.003154356`** | `1.70e-10` | [`Pos`](lean/SphericalCert_d12_N288.lean) / [`Neg`](lean/SphericalCert_d12_N288_Neg.lean) |
| `(12, 289)` | [`spherical_12_289.txt`](codes/kkt_upload_ready/spherical_12_289.txt) | `0.400000000000` | **`0.399391638212`** | **`-0.000608362`** | `7.66e-08` | [`Pos`](lean/SphericalCert_d12_N289.lean) / [`Neg`](lean/SphericalCert_d12_N289_Neg.lean) |
| `(16, 118)` | [`spherical_16_118.txt`](codes/kkt_upload_ready/spherical_16_118.txt) | `0.192449782089` | **`0.192449659898`** | **`-0.000000122`** | `2.70e-09` | [`Pos`](lean/SphericalCert_d16_N118.lean) / [`Neg`](lean/SphericalCert_d16_N118_Neg.lean) |
| `(17, 321)` | [`spherical_17_321.txt`](codes/kkt_upload_ready/spherical_17_321.txt) | `0.281458624142` | **`0.281457321988`** | **`-0.000001302`** | `4.43e-09` | [`Pos`](lean/SphericalCert_d17_N321.lean) / [`Neg`](lean/SphericalCert_d17_N321_Neg.lean) |
| `(17, 322)` | [`spherical_17_322.txt`](codes/kkt_upload_ready/spherical_17_322.txt) | `0.286261358959` | **`0.285925449186`** | **`-0.000335910`** | `5.10e-10` | [`Pos`](lean/SphericalCert_d17_N322.lean) / [`Neg`](lean/SphericalCert_d17_N322_Neg.lean) |
| `(18, 117)` | [`spherical_18_117.txt`](codes/kkt_upload_ready/spherical_18_117.txt) | `0.176780849413` | **`0.176780450590`** | **`-0.000000399`** | `6.34e-12` | [`Pos`](lean/SphericalCert_d18_N117.lean) / [`Neg`](lean/SphericalCert_d18_N117_Neg.lean) |
| `(18, 120)` | [`spherical_18_120.txt`](codes/kkt_upload_ready/spherical_18_120.txt) | `0.178698191714` | **`0.178697269767`** | **`-0.000000922`** | `8.22e-11` | [`Pos`](lean/SphericalCert_d18_N120.lean) / [`Neg`](lean/SphericalCert_d18_N120_Neg.lean) |
| `(18, 121)` | [`spherical_18_121.txt`](codes/kkt_upload_ready/spherical_18_121.txt) | `0.179476972748` | **`0.179476527747`** | **`-0.000000445`** | `1.03e-11` | [`Pos`](lean/SphericalCert_d18_N121.lean) / [`Neg`](lean/SphericalCert_d18_N121_Neg.lean) |
| `(18, 122)` | [`spherical_18_122.txt`](codes/kkt_upload_ready/spherical_18_122.txt) | `0.180446783616` | **`0.180442965300`** | **`-0.000003818`** | `4.60e-11` | [`Pos`](lean/SphericalCert_d18_N122.lean) / [`Neg`](lean/SphericalCert_d18_N122_Neg.lean) |
| `(18, 123)` | [`spherical_18_123.txt`](codes/kkt_upload_ready/spherical_18_123.txt) | `0.181256979869` | **`0.181253100031`** | **`-0.000003880`** | `7.80e-12` | [`Pos`](lean/SphericalCert_d18_N123.lean) / [`Neg`](lean/SphericalCert_d18_N123_Neg.lean) |
| `(18, 124)` | [`spherical_18_124.txt`](codes/kkt_upload_ready/spherical_18_124.txt) | `0.182107006819` | **`0.182105275076`** | **`-0.000001732`** | `8.23e-12` | [`Pos`](lean/SphericalCert_d18_N124.lean) / [`Neg`](lean/SphericalCert_d18_N124_Neg.lean) |
| `(18, 125)` | [`spherical_18_125.txt`](codes/kkt_upload_ready/spherical_18_125.txt) | `0.182366845852` | **`0.182366791200`** | **`-0.000000055`** | `3.30e-12` | [`Pos`](lean/SphericalCert_d18_N125.lean) / [`Neg`](lean/SphericalCert_d18_N125_Neg.lean) |
| `(18, 129)` | [`spherical_18_129.txt`](codes/kkt_upload_ready/spherical_18_129.txt) | `0.187383575141` | **`0.187380784030`** | **`-0.000002791`** | `6.39e-12` | [`Pos`](lean/SphericalCert_d18_N129.lean) / [`Neg`](lean/SphericalCert_d18_N129_Neg.lean) |
| `(18, 131)` | [`spherical_18_131.txt`](codes/kkt_upload_ready/spherical_18_131.txt) | `0.188163537804` | **`0.188163262562`** | **`-0.000000275`** | `1.22e-08` | [`Pos`](lean/SphericalCert_d18_N131.lean) / [`Neg`](lean/SphericalCert_d18_N131_Neg.lean) |
| `(18, 132)` | [`spherical_18_132.txt`](codes/kkt_upload_ready/spherical_18_132.txt) | `0.188283337066` | **`0.188283203298`** | **`-0.000000134`** | `3.90e-11` | [`Pos`](lean/SphericalCert_d18_N132.lean) / [`Neg`](lean/SphericalCert_d18_N132_Neg.lean) |
| `(18, 133)` | [`spherical_18_133.txt`](codes/kkt_upload_ready/spherical_18_133.txt) | `0.190084363481` | **`0.190084363427`** | **`-5.40e-11`** | `1.19e-11` | [`Pos`](lean/SphericalCert_d18_N133.lean) / [`Neg`](lean/SphericalCert_d18_N133_Neg.lean) |
| `(18, 134)` | [`spherical_18_134.txt`](codes/kkt_upload_ready/spherical_18_134.txt) | `0.190522957295` | **`0.190408776552`** | **`-0.000114181`** | `4.48e-09` | [`Pos`](lean/SphericalCert_d18_N134.lean) / [`Neg`](lean/SphericalCert_d18_N134_Neg.lean) |
| `(18, 135)` | [`spherical_18_135.txt`](codes/kkt_upload_ready/spherical_18_135.txt) | `0.190522957295` | **`0.190419662186`** | **`-0.000103295`** | `8.65e-10` | [`Pos`](lean/SphericalCert_d18_N135.lean) / [`Neg`](lean/SphericalCert_d18_N135_Neg.lean) |
| `(18, 136)` | [`spherical_18_136.txt`](codes/kkt_upload_ready/spherical_18_136.txt) | `0.190522957295` | **`0.190490187478`** | **`-0.000032770`** | `1.74e-09` | [`Pos`](lean/SphericalCert_d18_N136.lean) / [`Neg`](lean/SphericalCert_d18_N136_Neg.lean) |
| `(18, 213)` | [`spherical_18_213.txt`](codes/kkt_upload_ready/spherical_18_213.txt) | `0.228657176928` | **`0.228656115307`** | **`-0.000001062`** | `4.56e-10` | [`Pos`](lean/SphericalCert_d18_N213.lean) / [`Neg`](lean/SphericalCert_d18_N213_Neg.lean) |
| `(21, 124)` | [`spherical_21_124.txt`](codes/kkt_upload_ready/spherical_21_124.txt) | `0.140274068822` | **`0.140274066883`** | **`-0.000000002`** | `1.06e-11` | [`Pos`](lean/SphericalCert_d21_N124.lean) / [`Neg`](lean/SphericalCert_d21_N124_Neg.lean) |
| `(24, 111)` | [`spherical_24_111.txt`](codes/kkt_upload_ready/spherical_24_111.txt) | `0.108793243096` | **`0.107639869741`** | **`-0.001153373`** | `5.35e-13` | [`Pos`](lean/SphericalCert_d24_N111.lean) / [`Neg`](lean/SphericalCert_d24_N111_Neg.lean) |
| `(24, 112)` | [`spherical_24_112.txt`](codes/kkt_upload_ready/spherical_24_112.txt) | `0.108793243096` | **`0.108764294300`** | **`-0.000028949`** | `2.18e-12` | [`Pos`](lean/SphericalCert_d24_N112.lean) / [`Neg`](lean/SphericalCert_d24_N112_Neg.lean) |
| `(24, 115)` | [`spherical_24_115.txt`](codes/kkt_upload_ready/spherical_24_115.txt) | `0.109175481333` | **`0.109175424678`** | **`-0.000000057`** | `1.49e-14` | [`Pos`](lean/SphericalCert_d24_N115.lean) / [`Neg`](lean/SphericalCert_d24_N115_Neg.lean) |
| `(24, 116)` | [`spherical_24_116.txt`](codes/kkt_upload_ready/spherical_24_116.txt) | `0.109638257380` | **`0.109634593873`** | **`-0.000003664`** | `2.17e-12` | [`Pos`](lean/SphericalCert_d24_N116.lean) / [`Neg`](lean/SphericalCert_d24_N116_Neg.lean) |
| `(24, 117)` | [`spherical_24_117.txt`](codes/kkt_upload_ready/spherical_24_117.txt) | `0.110112515978` | **`0.110097218419`** | **`-0.000015298`** | `1.10e-12` | [`Pos`](lean/SphericalCert_d24_N117.lean) / [`Neg`](lean/SphericalCert_d24_N117_Neg.lean) |
| `(24, 118)` | [`spherical_24_118.txt`](codes/kkt_upload_ready/spherical_24_118.txt) | `0.110436830995` | **`0.110436602428`** | **`-0.000000229`** | `4.50e-12` | [`Pos`](lean/SphericalCert_d24_N118.lean) / [`Neg`](lean/SphericalCert_d24_N118_Neg.lean) |
| `(24, 119)` | [`spherical_24_119.txt`](codes/kkt_upload_ready/spherical_24_119.txt) | `0.110696950813` | **`0.110693742401`** | **`-0.000003208`** | `3.31e-10` | [`Pos`](lean/SphericalCert_d24_N119.lean) / [`Neg`](lean/SphericalCert_d24_N119_Neg.lean) |
| `(24, 120)` | [`spherical_24_120.txt`](codes/kkt_upload_ready/spherical_24_120.txt) | `0.110696950813` | **`0.110696207483`** | **`-0.000000743`** | `7.57e-15` | [`Pos`](lean/SphericalCert_d24_N120.lean) / [`Neg`](lean/SphericalCert_d24_N120_Neg.lean) |
| `(24, 127)` | [`spherical_24_127.txt`](codes/kkt_upload_ready/spherical_24_127.txt) | `0.122901748038` | **`0.122897669945`** | **`-0.000004078`** | `2.83e-11` | [`Pos`](lean/SphericalCert_d24_N127.lean) / [`Neg`](lean/SphericalCert_d24_N127_Neg.lean) |
| `(24, 128)` | [`spherical_24_128.txt`](codes/kkt_upload_ready/spherical_24_128.txt) | `0.125671270672` | **`0.125669523709`** | **`-0.000001747`** | `5.09e-11` | [`Pos`](lean/SphericalCert_d24_N128.lean) / [`Neg`](lean/SphericalCert_d24_N128_Neg.lean) |
| `(24, 130)` | [`spherical_24_130.txt`](codes/kkt_upload_ready/spherical_24_130.txt) | `0.126607579281` | **`0.126606067785`** | **`-0.000001511`** | `1.94e-12` | [`Pos`](lean/SphericalCert_d24_N130.lean) / [`Neg`](lean/SphericalCert_d24_N130_Neg.lean) |
| `(24, 131)` | [`spherical_24_131.txt`](codes/kkt_upload_ready/spherical_24_131.txt) | `0.126940845088` | **`0.126940781442`** | **`-0.000000064`** | `4.98e-10` | [`Pos`](lean/SphericalCert_d24_N131.lean) / [`Neg`](lean/SphericalCert_d24_N131_Neg.lean) |
| `(24, 133)` | [`spherical_24_133.txt`](codes/kkt_upload_ready/spherical_24_133.txt) | `0.127852295629` | **`0.127792769180`** | **`-0.000059526`** | `6.06e-13` | [`Pos`](lean/SphericalCert_d24_N133.lean) / [`Neg`](lean/SphericalCert_d24_N133_Neg.lean) |
| `(24, 136)` | [`spherical_24_136.txt`](codes/kkt_upload_ready/spherical_24_136.txt) | `0.131142255762` | **`0.131104584810`** | **`-0.000037671`** | `2.86e-12` | [`Pos`](lean/SphericalCert_d24_N136.lean) / [`Neg`](lean/SphericalCert_d24_N136_Neg.lean) |
| `(24, 137)` | [`spherical_24_137.txt`](codes/kkt_upload_ready/spherical_24_137.txt) | `0.131142255762` | **`0.131120567558`** | **`-0.000021688`** | `5.27e-11` | [`Pos`](lean/SphericalCert_d24_N137.lean) / [`Neg`](lean/SphericalCert_d24_N137_Neg.lean) |
| `(24, 138)` | [`spherical_24_138.txt`](codes/kkt_upload_ready/spherical_24_138.txt) | `0.131142255762` | **`0.131133428874`** | **`-0.000008827`** | `1.15e-12` | [`Pos`](lean/SphericalCert_d24_N138.lean) / [`Neg`](lean/SphericalCert_d24_N138_Neg.lean) |
| `(24, 140)` | [`spherical_24_140.txt`](codes/kkt_upload_ready/spherical_24_140.txt) | `0.132977275571` | **`0.132969560748`** | **`-0.000007715`** | `9.81e-11` | [`Pos`](lean/SphericalCert_d24_N140.lean) / [`Neg`](lean/SphericalCert_d24_N140_Neg.lean) |
| `(24, 141)` | [`spherical_24_141.txt`](codes/kkt_upload_ready/spherical_24_141.txt) | `0.134406638417` | **`0.134094376494`** | **`-0.000312262`** | `2.84e-11` | [`Pos`](lean/SphericalCert_d24_N141.lean) / [`Neg`](lean/SphericalCert_d24_N141_Neg.lean) |
| `(24, 142)` | [`spherical_24_142.txt`](codes/kkt_upload_ready/spherical_24_142.txt) | `0.134509330622` | **`0.134458853713`** | **`-0.000050477`** | `1.23e-11` | [`Pos`](lean/SphericalCert_d24_N142.lean) / [`Neg`](lean/SphericalCert_d24_N142_Neg.lean) |
| `(24, 143)` | [`spherical_24_143.txt`](codes/kkt_upload_ready/spherical_24_143.txt) | `0.134790034685` | **`0.134625970066`** | **`-0.000164065`** | `6.98e-13` | [`Pos`](lean/SphericalCert_d24_N143.lean) / [`Neg`](lean/SphericalCert_d24_N143_Neg.lean) |
| `(24, 144)` | [`spherical_24_144.txt`](codes/kkt_upload_ready/spherical_24_144.txt) | `0.134922087546` | **`0.134740554058`** | **`-0.000181533`** | `3.38e-12` | [`Pos`](lean/SphericalCert_d24_N144.lean) / [`Neg`](lean/SphericalCert_d24_N144_Neg.lean) |
| `(24, 145)` | [`spherical_24_145.txt`](codes/kkt_upload_ready/spherical_24_145.txt) | `0.134956749954` | **`0.134925496760`** | **`-0.000031253`** | `3.04e-11` | [`Pos`](lean/SphericalCert_d24_N145.lean) / [`Neg`](lean/SphericalCert_d24_N145_Neg.lean) |
| `(25, 197)` | [`spherical_25_197.txt`](codes/kkt_upload_ready/spherical_25_197.txt) | `0.151215950898` | **`0.149581078550`** | **`-0.001634872`** | `3.77e-12` | [`Pos`](lean/SphericalCert_d25_N197.lean) / [`Neg`](lean/SphericalCert_d25_N197_Neg.lean) |
| `(25, 198)` | [`spherical_25_198.txt`](codes/kkt_upload_ready/spherical_25_198.txt) | `0.151215950898` | **`0.149739175902`** | **`-0.001476775`** | `1.93e-13` | [`Pos`](lean/SphericalCert_d25_N198.lean) / [`Neg`](lean/SphericalCert_d25_N198_Neg.lean) |
| `(25, 199)` | [`spherical_25_199.txt`](codes/kkt_upload_ready/spherical_25_199.txt) | `0.151215950898` | **`0.151039803931`** | **`-0.000176147`** | `3.29e-13` | [`Pos`](lean/SphericalCert_d25_N199.lean) / [`Neg`](lean/SphericalCert_d25_N199_Neg.lean) |
| `(31, 91)` | [`spherical_31_91.txt`](codes/kkt_upload_ready/spherical_31_91.txt) | `0.069800653206` | **`0.069619206264`** | **`-0.000181447`** | `2.94e-12` | [`Pos`](lean/SphericalCert_d31_N91.lean) / [`Neg`](lean/SphericalCert_d31_N91_Neg.lean) |
| `(31, 92)` | [`spherical_31_92.txt`](codes/kkt_upload_ready/spherical_31_92.txt) | `0.069800653206` | **`0.069701322279`** | **`-0.000099331`** | `2.06e-12` | [`Pos`](lean/SphericalCert_d31_N92.lean) / [`Neg`](lean/SphericalCert_d31_N92_Neg.lean) |
| `(31, 93)` | [`spherical_31_93.txt`](codes/kkt_upload_ready/spherical_31_93.txt) | `0.069800653206` | **`0.069769494475`** | **`-0.000031159`** | `8.93e-10` | [`Pos`](lean/SphericalCert_d31_N93.lean) / [`Neg`](lean/SphericalCert_d31_N93_Neg.lean) |

</details>

---

## Author, AI Disclosure & Licensing

**Jordan D. Endres** (Independent Researcher — [jdendres93@gmail.com](mailto:jdendres93@gmail.com), [jordanendres.com](https://jordanendres.com)).

This work made use of **Gemini 4 Neon xHigh** AI assistance for optimization tooling, Lean 4 certificate generation scripting, and verification automation. All mathematical statements, exact rational checks, Lean 4.36.0 kernel proofs, and baseline comparisons were independently verified by the author.

- **Data, Coordinates, Tables & Lean 4 Certificates (`codes/`, `baseline/`, `data/`, `lean/`):** Dedicated to the Public Domain under **CC0 1.0 Universal** — see [LICENSE-DATA-CC0](LICENSE-DATA-CC0).
- **Verification & Generation Scripts (`scripts/`):** Open-source under the **MIT License** — see [LICENSE](LICENSE).
