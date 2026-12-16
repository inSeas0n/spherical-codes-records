# spherical-codes-records — Agent Build & Verification Invariants
<!-- governance: audience=agent authority=normative lifecycle=current mutation=human-approved -->

- **Primary Verification:** Run `python3 scripts/verify_codes.py --check-sha256` before committing changes.
- **Lean Kernel Gate (`leanprover/lean4:v4.36.0`):** Run `python3 scripts/verify_codes.py --all --jobs 8`; forbid `sorry`, `admit`, `native_decide`, and custom axioms.
- **Archival Checksums & Line Endings:** Keep tracked text files LF-only (`\n`) and regenerate `SHA256SUMS.txt` via `agy-verify.exe publish-audit --write-sha256sums --repo spherical-codes-records`.
- **Zenodo Archival Safety:** Commit README/docs/SVG polish to `main` only; never mint a new release tag unless shipping a versioned scientific or code release.
- **Machine Index:** See `llms.txt` for epistemic tiers, exact paths, and DOI metadata.
