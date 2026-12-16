# Certification Architecture & Lean 4.36.0 Proof Inventory

Extended verification and formal certificate details offloaded from [`../README.md`](../README.md).

## Three-Stage Verification Guarantee

Every one of the **105 KKT upload-ready codes** in [`../codes/kkt_upload_ready/`](../codes/kkt_upload_ready/) is backed by three independent mechanical gates:

1. **Exact Rational Python Verification ([`../scripts/verify_codes.py`](../scripts/verify_codes.py)):**
   - Parses exact IEEE-754 float64 unit-norm coordinates formatted directly for `spherical-codes.org` ingestion.
   - Computes exact rational pairwise inner products (`ceil12` ceiling to 12 decimal places), verifies strict improvement over pinned [`../baseline/`](../baseline/) snapshots, enforces 4-way `ceil12` rounding preservation, and checks strict same-dimension and cross-dimension non-redundancy across all `168` (`105` KKT + `63` tier-2) codes.
   - Verifies full-repository LF-normalized [`../SHA256SUMS.txt`](../SHA256SUMS.txt).
2. **Standalone Pure-`Nat` Lean 4.36.0 Positive Witnesses (`105` files):**
   - Each `lean/SphericalCert_d{D}_N{N}.lean` compiles under `leanprover/lean4:v4.36.0` using **pure `Init` only** (`0` Mathlib imports, `0 sorryAx`, `0 native_decide`, `0 Classical.choice`).
   - Certifies exact cardinality $`N`$, ambient dimension $`D`$, strictly positive integer squared norms, and strict cosine upper bound improvement over the pinned `spherical-codes.org` baseline.
3. **1-ULP Tight Negative Soundness Gates (`105` files):**
   - Each companion `lean/SphericalCert_d{D}_N{N}_Neg.lean` tightens `certP` by `10⁻¹²` (1 ULP at `ceil12` precision) and must be rejected by the Lean 4.36.0 kernel (**210 Lean 4.36.0 proofs total**).

## KKT Optimality Tolerances

- **All 105 upload-ready codes:** `kkt_res <= 7.66e-8` (strictly non-redundant).
- **`v1.1.0` cliff beats (11 codes):** `kkt_res <= 6.80e-13`.
- **`v1.2.0` live beats (13 codes):** `kkt_res <= 1.03e-11`, `comp_slack <= 5.80e-15`, including exact `3/7` at `(14, 606)` with `25,588` stressed edges.

## Sharded & Local Verification Commands

```bash
# Exact rational cosine, pinned baseline diff, non-redundancy & SHA-256 check (stdlib Python 3)
python3 scripts/verify_codes.py --check-sha256

# Unit & negative-control test suite (stdlib Python 3)
python3 -m unittest discover -s tests -v

# Full Lean 4.36.0 kernel audit across all 210 certificates
python3 scripts/verify_codes.py --check-sha256 --check-lean --jobs 8

# Audit any 1/9 CI shard (0/9 .. 8/9)
python3 scripts/verify_codes.py --skip-codes --check-lean --shard 0/9 --jobs 2
```
