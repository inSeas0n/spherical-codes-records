# SPDX-License-Identifier: MIT
"""Verification tests for v1.3.0 GEO-06 world-record ingestions: K(14, 3/10) >= 192 & (11, 302)."""
from __future__ import annotations

import hashlib
import json
import math
from fractions import Fraction
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent


def _sha256_file(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def _exact_verify_int_witness(
    coords: list[list[int]], d: int, n: int, p_num: int, q_den: int
) -> tuple[bool, int, int]:
    assert len(coords) == n and all(len(row) == d for row in coords)
    n2 = [sum(c * c for c in row) for row in coords]
    assert all(v > 0 for v in n2)
    p2, q2 = p_num * p_num, q_den * q_den
    pairs = 0
    best_sq = Fraction(0, 1)
    for i in range(n):
        ri, ni = coords[i], n2[i]
        for j in range(i + 1, n):
            dot = sum(ri[k] * coords[j][k] for k in range(d))
            pairs += 1
            if dot > 0:
                dot2 = dot * dot
                ninj = ni * n2[j]
                assert dot2 < ninj, f"Duplicate/collinear pair ({i}, {j})"
                if q2 * dot2 >= p2 * ninj:
                    return False, pairs, 10**12
                if dot2 * best_sq.denominator > best_sq.numerator * ninj:
                    best_sq = Fraction(dot2, ninj)
    scale2 = 10**24
    a, b = best_sq.numerator, best_sq.denominator
    c = math.isqrt((a * scale2 + b - 1) // b)
    while c * c * b < a * scale2:
        c += 1
    assert c * c * b >= a * scale2 and (c - 1) * (c - 1) * b < a * scale2
    return True, pairs, c


def test_v130_catalog_and_exact_geo06_witnesses() -> None:
    """Verify catalog_v1.3.0.json schema, SHA-256 parity, and pure-stdlib exact integer inequalities."""
    cat13 = json.loads((REPO_ROOT / "data" / "catalog_v1.3.0.json").read_text(encoding="utf-8"))
    assert cat13["version"] == "1.3.0"
    assert cat13["parent_catalog_sha256"] == _sha256_file(REPO_ROOT / "data" / "catalog_v1.2.0.json")
    assert len(cat13["v1_3_0_certified_geo06_packings"]) == 2

    # 1. Wave 88 K(14, 3/10) >= 192
    rec14 = cat13["v1_3_0_certified_geo06_packings"][0]
    w14_path = REPO_ROOT / rec14["witness_int"]
    assert _sha256_file(w14_path) == rec14["witness_int_sha256"]
    w14 = json.loads(w14_path.read_text(encoding="utf-8"))
    ok14, pairs14, c12_14 = _exact_verify_int_witness(w14["coords_int"], 14, 192, 3, 10)
    assert ok14 is True
    assert pairs14 == 18336
    assert c12_14 == 299477022614 == rec14["exact_ceil12_int"]
    assert c12_14 * 10 < 3 * 10**12
    assert c12_14 < rec14["live_env_ceil12_int"]
    assert rec14["live_env_ceil12_int"] < rec14["catalog_v120_ceil12_int"]
    assert (REPO_ROOT / rec14["lean_pos"]).is_file()
    assert (REPO_ROOT / rec14["lean_neg"]).is_file()

    # 2. Wave 92 (D=11, N=302) spherical packing world record
    rec11 = cat13["v1_3_0_certified_geo06_packings"][1]
    w11_path = REPO_ROOT / rec11["witness_int"]
    assert _sha256_file(w11_path) == rec11["witness_int_sha256"]
    w11 = json.loads(w11_path.read_text(encoding="utf-8"))
    ok11, pairs11, c12_11 = _exact_verify_int_witness(w11["coords_int"], 11, 302, 455573664817, 10**12)
    assert ok11 is True
    assert pairs11 == 45451
    assert c12_11 == rec11["exact_ceil12_int"]
    assert c12_11 < rec11["live_env_ceil12_int"]
    assert rec11["live_env_ceil12_int"] < rec11["catalog_v120_ceil12_int"]
    assert (REPO_ROOT / rec11["lean_pos"]).is_file()
    assert (REPO_ROOT / rec11["lean_neg"]).is_file()
