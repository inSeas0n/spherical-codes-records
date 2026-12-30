# `spherical-codes-records` `v1.3.0` Release Packet

- **Release:** `v1.3.0` (`2026-12-30`)
- **Primary DOI (pre-mint):** Concept DOI `10.5281/zenodo.25025971` (prior `v1.2.0` archival DOI `10.5281/zenodo.25193555` retained under `CITATION.cff` `identifiers`)
- **Repository:** `https://github.com/inSeas0n/spherical-codes-records`
- **Sealed Pre-Packet `main` Commit:** `1ea4d521ed4eba6d72303308422a5150d0997377` (fast-forward merged from `archive/feat/v1.3-fibered-lp-geo06-w2` at `eaf48957138daae18b5248057bfdffc44af55db0`)
- **Locked `origin/main` Baseline (H1):** `0ddeb2d355d81369a7fc8a59a5e73c56064b0fb4` (`4` remote tags: `v1.0.0`, `v1.0.1`, `v1.1.0`, `v1.2.0`; no `v1.3.0` collision)
- **Archive Zip Size:** `17,852,015` bytes (`17.03 MiB`, `> 950 KiB` — route Zenodo archival via GitHub Release `v1.3.0` webhook rather than proxy-limited direct `PUT`)

---

## 1. Verified `v1.3.0` Metrics & Counts

| Surface | Measured Value | Provenance |
| :--- | :--- | :--- |
| **`v1.3.0` GEO-06 Record 1 (`geo06_d14_n192`)** | `K(14, 3/10) >= 192` (prior `191`); exact `ceil12 = 0.299477022614` (`-0.000581612036` vs Dec 28 live env `0.300058634650`; `-0.000522977386` vs `3/10`); `max_pos_cos_sq = 2870082392834405/32001280086662172`; `scale_m = 20000`; `18,336` pairs | `packings/geo06_d14_n192/record_certificate.json`, `lean/SphericalCert_geo06_d14_N192.lean` |
| **`v1.3.0` GEO-06 Record 2 (`geo06_d11_n302`)** | `(11, 302)` world record (`K(11, 5/11)` HOLD); exact `ceil12 = 0.455292152500` (`-0.000281512317` vs Dec 28 live env `(11, 307)` `0.455573664817`); `max_pos_cos_sq = 2961300916330171807/14285722556752940007`; `scale_m = 100000`; `45,451` pairs | `packings/geo06_d11_n302/record_certificate.json`, `lean/SphericalCert_geo06_d11_N302.lean` |
| **Wave-2 HOLD Cells** | `3` cells (`K(12, 4/11)` `(12, 211)`, `K(15, 1/3)` `(15, 321)`, `K(17, 2/11)` `(17, 113)`) | `data/catalog_v1.3.0.json` |
| **Fibered LP Duality (`arXiv:2607.25254`)** | `20` public Pure-`Init` Lean `4.36.0` theorems (`5/20` zero-axiom, `15/20` `[propext]`, `0 Quot.sound`, `0 Classical.choice`); `64` golden vectors (`32` feasible + `32` infeasible, `0.0` drift, `r = 1.0`); `3` isolated TempDir mutants; `3` failing Lean negative controls | `lean/Spec/FiberedLpSpec.lean`, `lean/FiberedLpProofs.lean`, `artifacts/fibered_lp_golden_vectors.json`, `tests/test_fibered_lp_parity.py` |
| **Prior Archival Spherical Codes (`v1.0.1`–`v1.2.0`)** | `105` KKT upload-ready codes across `17` dimensions (`D = 7, 8, 10..18, 20, 21, 24..26, 31`) + `63` non-redundant Tier-2 archival codes (`168` total) | `data/catalog_v1.2.0.json`, `scripts/verify_codes.py` |
| **Lean `4.36.0` Proof Inventory** | `222` Lean files (`112` positive + `110` negative), `1,798` positive theorems, `38` Palomar 5-kernel theorems (`18` `K(12, 3/8) >= 218` + `20` Fibered LP), Trust Profile `C3/A`, `0 sorryAx`, `0 native_decide`, `0 Classical.choice` | `artifacts/paranoid_audit_receipt.json`, `lean/VerifyAxioms.lean` |
| **5-Kernel Paranoid Replay** | `PASS` (`con-leche`, `con-ron`, `lean-kernel-challenge`, `leanchecker-paranoid`, `nanoda_bin`; skipped: `lean4lean:incompatible_olean_header_v4.36.0`), `comparator_hash = 0e4b26de8b76e3cf34adcff542bd9b24e4b08686ab2f1bc60951689fa7fa6c05` | `artifacts/paranoid_audit_receipt.json`, `comparator.json` |

---

## 2. Independent Blind Verification Summary (`regression-verifier`)

| Oracle / Invariant | Command / Check | Verdict | Exact Result |
| :--- | :--- | :---: | :--- |
| **T1 — Exact Rational & Digests** | `python scripts/verify_codes.py --check-sha256` | **PASS** | `rc=0`; `105/105` KKT + `63/63` Tier-2 + non-redundancy + full `SHA256SUMS.txt` |
| **T2 — Unit & Parity Suites** | `python -m unittest discover -s tests -v`; `pytest -q tests/test_v13_geo06_records.py tests/test_fibered_lp_parity.py` | **PASS** | `rc=0` (`8/8` unittest `OK`, `3/3` pytest passed; `0` skipped) |
| **T3 — Lean `4.36.0` Positive Replay** | `lake env lean -D warningAsError=true -D warn.sorry=true` on `SphericalCert_geo06_d11_N302.lean`, `SphericalCert_geo06_d14_N192.lean`, `FiberedLpProofs.lean`, `VerifyAxioms.lean` | **PASS** | `rc=0` on `4/4` (`0 sorryAx`, `0 Classical.choice`, `0 native_decide`) |
| **T3 — Lean `4.36.0` Negative Replay** | `lake env lean -D warningAsError=true -D warn.sorry=true` on `SphericalCert_geo06_d11_N302_Neg.lean`, `SphericalCert_geo06_d14_N192_Neg.lean`, `neg/neg_fibered_01..03.lean` | **PASS** | `rc=1` on `5/5` (all rejected by kernel `decide`) |
| **T4 — `publish-audit` Gate** | `agy-verify.exe publish-audit --repo spherical-codes-records --site-root "" --check-staging-meta --check-git-hygiene --check-tracked-completeness --check-ux --pretty` | **PASS** | `rc=0` (`ok: true`, `0` violations; default site-root reports solely `3` pre-mint `jordanendres.com/src/data/registry.ts` `v1.2.0` lag entries until post-mint sync) |
| **T5 & H1 — Git & Remote Ref Lock** | `git status --porcelain`, `HEAD` on `main`, `git branch --no-merged main --list "feat/*"`, `origin/main` SHA, `git ls-remote --tags origin` | **PASS** | Clean tree, `0` unmerged `feat/*`, `origin/main == 0ddeb2d355d81369a7fc8a59a5e73c56064b0fb4`, exact `4` remote tags |
| **H2 — Lean Witness SHA-256 Lock** | SHA-256 across all `6` witness/proof `.lean` files | **PASS** | `6/6` byte-identical to Stage 0 |
| **H3 — DOI Provenance & LF Hygiene** | `CITATION.cff`, `.zenodo.json`, `codemeta.json`, `README.md`, `llms.txt`, `docs/RECORDS.md` | **PASS** | Primary `10.5281/zenodo.25025971`, prior `10.5281/zenodo.25193555` retained, `0` CR bytes |

### H2 Locked Lean Witness SHA-256 Digests

- `218cbaebbda824685731432ace5c440586721219dba059066bcb58906afabf21`  `lean/SphericalCert_geo06_d11_N302.lean`
- `ffad2e3847bf86f0039c303b41e37becd013ae82e618e827416fb8a42236eab2`  `lean/SphericalCert_geo06_d11_N302_Neg.lean`
- `182d8ae1ba4fe9c0a9448ee36d16e4bb6d2c5fd665d99d355e66803603d14b4e`  `lean/SphericalCert_geo06_d14_N192.lean`
- `39b7d119fb314fa3ef1ad743ec9eb6227e3074331d245eaf29288d8cca5a0b7c`  `lean/SphericalCert_geo06_d14_N192_Neg.lean`
- `8311ce02e308b31a7e3d30d6611508dcca14f6e587eba18e34f75c8a4fe8ca53`  `lean/FiberedLpProofs.lean`
- `a2b8a639845a8f169e7d1f5b8dd3df4da0174fa358c99574ee72d6633610e365`  `lean/VerifyAxioms.lean`

---

## 3. Manual Tier-A Release Block (`pwsh`, Human-Gated)

Run from the root of `spherical-codes-records` in a Windows PowerShell 7 (`pwsh`) session. Uses native `'C:\Program Files\GitHub CLI\gh.exe'` (Windows Credential Manager keyring for `inSeas0n`), enforces Two-Phase Green-CI (`headSha` exact match before tagging/releasing), routes Zenodo archival via the GitHub–Zenodo webhook (archive is `17.03 MiB`), and prints the post-mint DOI stamp and `jordanendres.com` sync commands.

```powershell
$ErrorActionPreference = 'Stop'
$env:CUDA_VISIBLE_DEVICES = '-1'
$env:CONNECTOME_DISABLE_LEDGER = '1'
$env:HIPPO_TELEMETRY = '0'
$env:PYTHONUTF8 = '1'

if (-not (Test-Path 'CITATION.cff') -or -not (Test-Path 'data\catalog_v1.3.0.json')) {
  throw 'Run this block from the spherical-codes-records repository root.'
}

$gh = 'C:\Program Files\GitHub CLI\gh.exe'
$agy = "$env:USERPROFILE\.gemini\antigravity\bin\agy-verify.exe"
if (-not (Test-Path $gh)) { throw "Native gh.exe not found at $gh" }

# 0. Preflight: auth, clean tree, branch, no existing v1.3.0 release/tag, local publish-audit
& $gh auth status
if ($LASTEXITCODE -ne 0) { throw 'gh.exe auth check failed' }
$dirty = git status --porcelain
if ($dirty) { throw "Working tree is dirty:`n$dirty" }
$branch = (git branch --show-current).Trim()
if ($branch -ne 'main') { throw "Expected branch main, got $branch" }
& $gh release view v1.3.0 --repo inSeas0n/spherical-codes-records *> $null
if ($LASTEXITCODE -eq 0) { throw 'Release v1.3.0 already exists on GitHub; never re-tag a Zenodo-webhooked release.' }
& $agy publish-audit --repo spherical-codes-records --site-root "" --check-staging-meta --check-git-hygiene --check-tracked-completeness --check-ux --pretty
if ($LASTEXITCODE -ne 0) { throw 'Pre-push publish-audit failed' }

# 1. Phase 1: push main without tags and wait for exact-headSha green CI
$headSha = (git rev-parse HEAD).Trim()
git -c http.sslBackend=openssl push origin main
if ($LASTEXITCODE -ne 0) { throw 'git push origin main failed' }

$runId = $null
for ($i = 1; $i -le 24; $i++) {
  $runs = (& $gh run list -R inSeas0n/spherical-codes-records --limit 5 --json databaseId,headSha,status,conclusion | ConvertFrom-Json)
  $match = @($runs | Where-Object { $_.headSha.StartsWith($headSha.Substring(0, 10)) })[0]
  if ($null -ne $match) {
    $runId = $match.databaseId
    Write-Output "Matched CI run $runId for headSha $($match.headSha) (status=$($match.status), conclusion=$($match.conclusion))"
    break
  }
  Start-Sleep -Seconds 5
}
if ($null -eq $runId) { throw "No GitHub Actions run matched $headSha" }
& $gh run watch $runId -R inSeas0n/spherical-codes-records --exit-status
if ($LASTEXITCODE -ne 0) { throw "CI run $runId failed; aborting release creation." }

# 2. Phase 2: fail-closed re-check, then create GitHub Release v1.3.0 (triggers Zenodo webhook)
if (git status --porcelain) { throw 'Working tree became dirty during CI wait; aborting tag/release.' }
$remoteMain = (git -c http.sslBackend=openssl ls-remote origin refs/heads/main).Split("`t")[0].Trim()
if ($remoteMain -ne $headSha) { throw "HEAD ($headSha) != origin/main ($remoteMain)" }

$releaseNotes = @'
## Highlights (`v1.3.0`)

- **Two `GEO-06` Certified World Records** (exact integer witnesses + Arb 100-digit balls + standalone Pure-`Init` Lean `4.36.0` positive & 1-ULP negative certificates vs. pinned Dec 28, 2026 `spherical-codes.org` envelope):
  - **`K(14, 3/10) >= 192`** (`packings/geo06_d14_n192/`, prior `191`): exact `ceil12 = 0.299477022614` (`-0.000581612` vs. live monotone envelope `0.300058634650`, `-0.000522977` vs. `3/10`, `18,336` pairs).
  - **`(11, 302)` Spherical Packing World Record** (`packings/geo06_d11_n302/`): exact `ceil12 = 0.455292152500` (`-0.000281512` vs. live monotone envelope `(11, 307)` `0.455573664817`, `45,451` pairs; `K(11, 5/11)` remains HOLD).
- **Pure-`Init` Lean `4.36.0` Fibered LP Duality (`arXiv:2607.25254`):** Tier-1 `lean/Spec/FiberedLpSpec.lean` + `lean/FiberedLpProofs.lean` (`20` public theorems strictly `<= {propext}`, `5/20` zero-axiom), `64/64` exact Lean-to-Python golden vectors (`0.0` drift, `r = 1.0`), `3/3` isolated TempDir mutants, and `3/3` failing Lean negative controls (`lean/neg/neg_fibered_01..03.lean`).
- **Full Verified Corpus & 5-Kernel Palomar Replay:** `222` Lean `4.36.0` files (`112` positive + `110` negative, `1,798` positive theorems, `38` Palomar 5-kernel theorems passing `con-leche`, `con-ron`, `lean-kernel-challenge`, `leanchecker-paranoid`, `nanoda_bin`, Trust Profile `C3/A`, `0 sorryAx`, `0 native_decide`, `0 Classical.choice`), built atop `105` KKT upload-ready codes across `17` dimensions + `63` archival Tier-2 codes.

Concept DOI: `10.5281/zenodo.25025971` (prior `v1.2.0` DOI: `10.5281/zenodo.25193555`).
'@

& $gh release create v1.3.0 `
  --repo inSeas0n/spherical-codes-records `
  --target main `
  --title 'v1.3.0: GEO-06 World Records ((11, 302) & K(14, 3/10) >= 192) + Pure-Init Lean 4.36.0 Fibered LP Duality' `
  --notes $releaseNotes
if ($LASTEXITCODE -ne 0) { throw 'gh release create v1.3.0 failed' }

# 3. Poll Zenodo for webhook-minted v1.3.0 DOI under Concept ID 25025971
# Note: repo archive is 17.03 MiB (> 950 KiB TLS proxy PUT limit); prefer GitHub-Zenodo webhook.
# If webhook is disabled and running outside the TLS proxy, use:
#   python "$env:USERPROFILE\.gemini\config\tools\zenodo-publish\zenodo_publish.py" --repo-dir (Get-Location).Path --tag v1.3.0 --concept-id 25025971 --publish
@'
import json
import os
import ssl
import time
import urllib.request

cafile = os.environ.get("SSL_CERT_FILE")
ctx = ssl.create_default_context(cafile=cafile) if cafile else ssl.create_default_context()
url = "https://zenodo.org/api/records?q=conceptrecid:25025971&allversions=true&size=10&sort=mostrecent"
headers = {"User-Agent": "spherical-codes-records-release/1.3.0 (mailto:jdendres93@gmail.com)"}
token = os.environ.get("ZENODO_TOKEN")
if token:
    headers["Authorization"] = f"Bearer {token}"

minted_doi = None
for attempt in range(1, 13):
    req = urllib.request.Request(url, headers=headers)
    with urllib.request.urlopen(req, timeout=60, context=ctx) as resp:
        data = json.loads(resp.read().decode("utf-8"))
    for hit in data.get("hits", {}).get("hits", []):
        meta = hit.get("metadata", {})
        if str(meta.get("version", "")).lstrip("v") == "1.3.0":
            minted_doi = hit.get("doi") or meta.get("doi")
            print(f"MINTED_V130_DOI={minted_doi} record_id={hit.get('id')}")
            break
    if minted_doi:
        break
    print(f"Waiting for Zenodo GitHub webhook v1.3.0 ({attempt}/12)...")
    time.sleep(15)

if not minted_doi:
    raise SystemExit("Zenodo v1.3.0 not yet visible via webhook; verify https://zenodo.org/account/settings/github/ before manual upload.")
'@ | python -

# 4. Post-mint follow-up pointer (run once MINTED_V130_DOI is captured):
#   $v130Doi = '10.5281/zenodo.<MINTED_ID>'
#   & $agy publish-audit --repo spherical-codes-records --set-doi $v130Doi --set-concept-doi 10.5281/zenodo.25025971 --sync-meta --write-meta --write-sha256sums --check-staging-meta --site-root ""
#   # Stamp $v130Doi in README.md & llms.txt (<= 2,560 B), refresh SHA256SUMS.txt, commit & push main (never re-tag v1.3.0).
#   # Then sync jordanendres.com/src/data/registry.ts (`v1.3.0 live`, $v130Doi, releaseUrl, metrics) ->
#   #   tsgo --noEmit --noUncheckedSideEffectImports false && npm run build && npm run verify:parity &&
#   #   pytest ..\Design\scripts\test_sync_github_fleet.py && Archive Deploy REST to Firebase App Hosting `studio`.
```
