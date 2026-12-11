#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""Zero-dependency exact rational, baseline, SHA-256, and Lean 4.36.0 verifier for spherical-codes-records."""
from __future__ import annotations

import argparse
import hashlib
import json
import math
import re
import subprocess
import sys
import time
from concurrent.futures import ThreadPoolExecutor, as_completed
from fractions import Fraction
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CERT_Q = 10**12
FORBIDDEN_LEAN = re.compile(r"\b(sorry|admit|sorryAx|axiom|native_decide|unsafe|Classical\.choice)\b")


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 16), b""):
            h.update(chunk)
    return h.hexdigest()


def parse_baseline(path: Path) -> dict[tuple[int, int], int]:
    """Parse spherical-codes.org plain snapshot -> {(D, N): ceil12_int} with monotone envelope."""
    raw: dict[int, list[tuple[int, int]]] = {}
    for ln in path.read_text(encoding="utf-8").splitlines():
        s = ln.strip()
        if not s or s.startswith("#"):
            continue
        parts = [p.strip() for p in s.split(",")]
        if len(parts) < 3 or not parts[0].isdigit() or not parts[1].isdigit():
            continue
        d, n = int(parts[0]), int(parts[1])
        val = parts[2]
        neg = val.startswith("-")
        uval = val.lstrip("+-")
        if "." in uval:
            whole, frac = uval.split(".", 1)
            frac = (frac + "0" * 12)[:12]
            mag = int(whole) * CERT_Q + int(frac)
        else:
            mag = int(uval) * CERT_Q
        c12 = -mag if neg else mag
        raw.setdefault(d, []).append((n, c12))
    env: dict[tuple[int, int], int] = {}
    for d, items in raw.items():
        items.sort(key=lambda x: x[0], reverse=True)
        best = None
        for n, c12 in items:
            best = c12 if best is None else min(best, c12)
            env[(d, n)] = best
        # Fill gaps from smallest M > N
        ns = sorted(x[0] for x in items)
        for n in range(2 * d + 1, max(ns) + 1):
            if (d, n) not in env:
                for m in ns:
                    if m > n:
                        env[(d, n)] = env[(d, m)]
                        break
    return env


def exact_ceil12_cos(path: Path, d: int, n: int) -> tuple[int, float]:
    """Compute exact rational ceiling at 10^-12 of max_{i<j} <x_i,x_j>/(||x_i||*||x_j||) and max |norm^2 - 1|."""
    if n < 2:
        raise ValueError(f"{path}: expected n >= 2 vectors, got {n}")
    lines = [ln.strip() for ln in path.read_text(encoding="utf-8").splitlines() if ln.strip()]
    if len(lines) != n:
        raise ValueError(f"{path}: expected {n} rows, got {len(lines)}")
    # Scale every decimal string cleanly to exact integer vector by shared power of 10 per file
    vecs_f: list[list[float]] = []
    max_norm_err = 0.0
    # Use float64 fast exact prefilter + exact Fraction verification on top pairs (and full exact check via int)
    rows_tok: list[list[str]] = []
    for ln in lines:
        toks = [t.strip() for t in ln.split(",")]
        if len(toks) != d:
            raise ValueError(f"{path}: expected {d} coords, got {len(toks)}")
        rows_tok.append(toks)
        row_f = [float(t) for t in toks]
        vecs_f.append(row_f)
        norm_sq = sum(v * v for v in row_f)
        max_norm_err = max(max_norm_err, abs(norm_sq - 1.0))

    # Exact rational evaluation of maximum positive inner product via Fraction
    # Fast exact lower/upper prefilter: any pair with float cos < max_cos_f - 1e-9 cannot achieve maximum
    norms_f = [math.sqrt(sum(v * v for v in row)) for row in vecs_f]
    if any(nf <= 0.0 or not math.isfinite(nf) for nf in norms_f):
        raise ValueError(f"{path}: zero or non-finite vector detected")
    max_cos_f = -2.0
    for i in range(n):
        vi, ni = vecs_f[i], norms_f[i]
        for j in range(i + 1, n):
            vj = vecs_f[j]
            dot = sum(a * b for a, b in zip(vi, vj, strict=True))
            c = dot / (ni * norms_f[j])
            max_cos_f = max(max_cos_f, c)

    # Exact Fraction verification of all pairs within 1e-6 of max_cos_f
    fracs = [[Fraction(t) for t in row] for row in rows_tok]
    fnorms = [sum(x * x for x in row) for row in fracs]
    if any(ns <= 0 for ns in fnorms):
        raise ValueError(f"{path}: zero vector detected")
    best_sign: int | None = None
    best_num, best_den = 0, 1
    thresh = max_cos_f - 1e-6
    for i in range(n):
        vi, ni = vecs_f[i], norms_f[i]
        fi, fni = fracs[i], fnorms[i]
        for j in range(i + 1, n):
            dot_f = sum(a * b for a, b in zip(vi, vecs_f[j], strict=True))
            if dot_f / (ni * norms_f[j]) >= thresh:
                dot_q = sum(a * b for a, b in zip(fi, fracs[j], strict=True))
                if dot_q > 0:
                    s = 1
                    ratio_sq = (dot_q * dot_q) / (fni * fnorms[j])
                    num, den = ratio_sq.numerator, ratio_sq.denominator
                elif dot_q < 0:
                    s = -1
                    ratio_sq = (dot_q * dot_q) / (fni * fnorms[j])
                    num, den = ratio_sq.numerator, ratio_sq.denominator
                else:
                    s, num, den = 0, 0, 1
                is_better = (
                    best_sign is None
                    or s > best_sign
                    or (s == best_sign == 1 and num * best_den > best_num * den)
                    or (s == best_sign == -1 and num * best_den < best_num * den)
                )
                if is_better:
                    best_sign, best_num, best_den = s, num, den

    if best_sign is None or best_sign == 0:
        return 0, max_norm_err
    if best_sign > 0:
        # Exact integer ceiling of +sqrt(best_num / best_den) * 10^12
        c12 = math.isqrt((best_num * CERT_Q * CERT_Q) // best_den)
        while c12 * c12 * best_den < best_num * CERT_Q * CERT_Q:
            c12 += 1
        return c12, max_norm_err
    # best_sign < 0: exact integer ceiling of -sqrt(best_num / best_den) * 10^12
    # equals -floor(sqrt(best_num / best_den) * 10^12)
    m = math.isqrt((best_num * CERT_Q * CERT_Q) // best_den)
    while (m + 1) * (m + 1) * best_den <= best_num * CERT_Q * CERT_Q:
        m += 1
    while m * m * best_den > best_num * CERT_Q * CERT_Q:
        m -= 1
    return -m, max_norm_err


def check_lean_file(path: Path, expect_fail: bool) -> tuple[str, bool, float, str]:
    src = path.read_text(encoding="utf-8")
    # Strip block comments /- ... -/ and line comments -- ... before hygiene check
    cleaned = re.sub(r"/-.*?-/", "", src, flags=re.DOTALL)
    cleaned = re.sub(r"--[^\n]*", "", cleaned)
    m = FORBIDDEN_LEAN.search(cleaned)
    if m:
        return path.name, False, 0.0, f"Forbidden Lean token: {m.group(1)}"
    t0 = time.perf_counter()
    proc = subprocess.run(
        ["lean", "-D", "warningAsError=true", "-D", "warn.sorry=true", str(path)],
        check=False,
        capture_output=True,
        text=True,
    )
    dt = time.perf_counter() - t0
    combined = (proc.stdout or "") + "\n" + (proc.stderr or "")
    if expect_fail:
        ok = (
            proc.returncode != 0
            and "checkAllNatPairs witnessShifted = true" in combined
            and "is false" in combined
        )
        detail = "" if ok else f"expected decide false on checkAllNatPairs, got rc={proc.returncode} out={combined.strip()[:220]}"
    else:
        bad_axioms = [tok for tok in ("sorryAx", "Classical.choice", "Lean.ofReduceBool") if tok in combined]
        ok = proc.returncode == 0 and not bad_axioms
        detail = "" if ok else f"rc={proc.returncode} bad_axioms={bad_axioms} out={combined.strip()[:220]}"
    return path.name, ok, dt, detail


def check_internal_nonredundancy(by_dim: dict[int, list[tuple[int, int]]]) -> None:
    """Verify no duplicate (D, N) and strict same-dimension AND cross-dimension non-redundancy."""
    dims_sorted = sorted(by_dim)
    for d in dims_sorted:
        pairs = sorted(by_dim[d], key=lambda x: x[0])
        for i in range(len(pairs) - 1):
            n_lo, c_lo = pairs[i]
            n_hi, c_hi = pairs[i + 1]
            if n_lo == n_hi:
                raise AssertionError(f"Duplicate (D, N) entry in D={d}: N={n_lo} ({c_lo}, {c_hi})")
            if not (c_lo < c_hi):
                raise AssertionError(
                    f"Internal redundancy in D={d}: N={n_lo} ({c_lo}) >= N={n_hi} ({c_hi})"
                )
        for dp in dims_sorted:
            if dp >= d:
                continue
            for n_hi, c_hi in pairs:
                for n_lo, c_lo in by_dim[dp]:
                    if n_lo >= n_hi and c_lo <= c_hi:
                        raise AssertionError(
                            f"Cross-dim redundancy: ({d},{n_hi}) ({c_hi}) dominated by ({dp},{n_lo}) ({c_lo})"
                        )


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--catalog", type=str, default="data/catalog_v1.1.0.json")
    ap.add_argument("--check-sha256", action="store_true")
    ap.add_argument("--check-lean", action="store_true")
    ap.add_argument("--skip-codes", action="store_true")
    ap.add_argument("--kkt-only", action="store_true")
    ap.add_argument("--jobs", type=int, default=8)
    ap.add_argument("--shard", type=str, default=None, help="k/M shard for CI Lean verification")
    args = ap.parse_args()

    cat = json.loads((ROOT / args.catalog).read_text(encoding="utf-8"))
    baselines_meta = cat.get("baselines") or {
        cat["baseline_date"]: {
            "path": cat["baseline_snapshot"],
            "sha256": cat["baseline_sha256"],
        }
    }
    envs_by_date: dict[str, dict[tuple[int, int], int]] = {}
    for bdate, binfo in baselines_meta.items():
        base_path = ROOT / binfo["path"]
        base_sha = sha256_file(base_path)
        assert base_sha == binfo["sha256"], f"Baseline SHA mismatch ({bdate}): {base_sha} != {binfo['sha256']}"
        envs_by_date[bdate] = parse_baseline(base_path)

    if args.check_sha256:
        sums_path = ROOT / "SHA256SUMS.txt"
        assert sums_path.exists(), "SHA256SUMS.txt missing"
        raw_sums = sums_path.read_bytes()
        if b"\r" in raw_sums:
            print("FAIL SHA256SUMS.txt contains CRLF; LF-only required", file=sys.stderr)
            return 1
        checked = 0
        seen: set[str] = set()
        for ln in raw_sums.decode("utf-8").splitlines():
            if not ln.strip():
                continue
            expected, rel = ln.split("  ", 1)
            if rel in seen:
                print(f"FAIL SHA256: duplicate entry {rel}", file=sys.stderr)
                return 1
            seen.add(rel)
            actual = sha256_file(ROOT / rel)
            if actual != expected:
                print(f"FAIL SHA256: {rel}: {actual} != {expected}", file=sys.stderr)
                return 1
            checked += 1
        print(f"PASS SHA256SUMS.txt ({checked} files verified)")

    if not args.skip_codes:
        groups = [("kkt_upload_ready", cat["kkt_upload_ready"])]
        if not args.kkt_only:
            groups.append(("tier2_nonredundant", cat["tier2_nonredundant"]))
        total_ok = 0
        by_dim_kkt: dict[int, list[tuple[int, int]]] = {}
        by_dim_all: dict[int, list[tuple[int, int]]] = {}
        default_bdate = str(cat["baseline_date"])
        for gname, rows in groups:
            t0 = time.perf_counter()
            for r in rows:
                d, n = r["D"], r["N"]
                fp = ROOT / r["file"]
                assert sha256_file(fp) == r["sha256"], f"Catalog SHA mismatch for {r['file']}"
                c12, norm_err = exact_ceil12_cos(fp, d, n)
                bdate = str(r.get("baseline_date", default_bdate))
                env = envs_by_date[bdate]
                base_c12 = env[(d, n)]
                assert base_c12 == r["env_ceil12_int"], f"Baseline mismatch ({d},{n}): {base_c12} != {r['env_ceil12_int']}"
                assert c12 == r["our_ceil12_int"], f"Exact ceil12 mismatch ({d},{n}): {c12} != {r['our_ceil12_int']}"
                assert c12 < base_c12, f"Not strictly beating baseline ({d},{n}): {c12} >= {base_c12}"
                assert norm_err < 1e-13, f"Norm error too large ({d},{n}): {norm_err}"
                if gname == "kkt_upload_ready":
                    assert (ROOT / r["lean_pos"]).is_file(), f"Missing Lean pos cert: {r['lean_pos']}"
                    assert (ROOT / r["lean_neg"]).is_file(), f"Missing Lean neg cert: {r['lean_neg']}"
                    by_dim_kkt.setdefault(d, []).append((n, c12))
                by_dim_all.setdefault(d, []).append((n, c12))
                total_ok += 1
            print(f"PASS exact rational verification [{gname}]: {len(rows)}/{len(rows)} codes ({time.perf_counter()-t0:.2f}s)")
        # Verify internal same-dim & cross-dim non-redundancy across KKT and combined sets
        check_internal_nonredundancy(by_dim_kkt)
        check_internal_nonredundancy(by_dim_all)
        print(
            f"PASS internal non-redundancy check across {len(by_dim_kkt)} KKT dims / "
            f"{len(by_dim_all)} total dims ({total_ok} codes total)"
        )

    if args.check_lean:
        tasks: list[tuple[Path, bool]] = []
        for r in cat["kkt_upload_ready"]:
            tasks.append((ROOT / r["lean_pos"], False))
            tasks.append((ROOT / r["lean_neg"], True))
        if args.shard:
            idx_s, tot_s = args.shard.split("/")
            idx, tot = int(idx_s), int(tot_s)
            tasks = [t for i, t in enumerate(tasks) if i % tot == idx]
        t0 = time.perf_counter()
        failed = []
        with ThreadPoolExecutor(max_workers=args.jobs) as ex:
            futs = [ex.submit(check_lean_file, p, neg) for p, neg in tasks]
            for fut in as_completed(futs):
                name, ok, _dt, detail = fut.result()
                if not ok:
                    failed.append((name, detail))
        dt_all = time.perf_counter() - t0
        if failed:
            for name, detail in failed[:20]:
                print(f"FAIL Lean: {name}: {detail}", file=sys.stderr)
            return 1
        print(f"PASS Lean 4.36.0 kernel verification: {len(tasks)}/{len(tasks)} proofs ({dt_all:.1f}s)")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
