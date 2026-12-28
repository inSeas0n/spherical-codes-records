#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""Deterministic 64-vector exact-Q golden fixture generator for Fibered Sphere Packing LP Duality."""
from __future__ import annotations

import json
from fractions import Fraction
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parent.parent
OUT_PATH = ROOT / "artifacts" / "fibered_lp_golden_vectors.json"


def _fpair(val: Fraction) -> list[int]:
    return [int(val.numerator), int(val.denominator)]


def _mat_pair(mat: list[list[Fraction]]) -> list[list[list[int]]]:
    return [[_fpair(v) for v in row] for row in mat]


def _vec_pair(vec: list[Fraction]) -> list[list[int]]:
    return [_fpair(v) for v in vec]


def walsh4(s: Fraction) -> list[list[Fraction]]:
    return [
        [s, s, s, s],
        [s, -s, s, -s],
        [s, s, -s, -s],
        [s, -s, -s, s],
    ]


def walsh2(s: Fraction) -> list[list[Fraction]]:
    return [[s, s], [s, -s]]


def py_fhat(mat: list[list[Fraction]], x: list[Fraction]) -> list[Fraction]:
    return [sum(mat[r][j] * x[j] for j in range(len(x))) for r in range(len(mat))]


def py_mu_from_y(mat: list[list[Fraction]], n_grid: int, y: list[Fraction]) -> list[Fraction]:
    return [sum(mat[r][j] * y[r] for r in range(len(mat))) for j in range(n_grid)]


def eval_vector(
    n_grid: int,
    n_modes: int,
    in_c: list[bool],
    mat: list[list[Fraction]],
    x: list[Fraction],
    y: list[Fraction],
    mu: list[Fraction],
) -> dict[str, Any]:
    wf = (
        n_grid > 0
        and n_modes > 0
        and len(in_c) == n_grid
        and (in_c[0] is False)
        and len(mat) == n_modes
        and all(len(row) == n_grid for row in mat)
    )

    def _get(vec: list[Fraction], i: int) -> Fraction:
        return vec[i] if i < len(vec) else Fraction(0)

    def _fhat_at(r: int) -> Fraction:
        row = mat[r] if r < len(mat) else []
        return sum((row[j] if j < len(row) else Fraction(0)) * _get(x, j) for j in range(n_grid))

    def _mu_from_y_at(j: int) -> Fraction:
        return sum(
            ((mat[r][j] if (r < len(mat) and j < len(mat[r])) else Fraction(0)) * _get(y, r))
            for r in range(n_modes)
        )

    primal_ok = (
        len(x) == n_grid
        and _fhat_at(0) == Fraction(1)
        and all(_fhat_at(r) >= 0 for r in range(n_modes))
        and all((not (in_c[j] if j < len(in_c) else False)) or _get(x, j) <= 0 for j in range(n_grid))
    )
    dual_ok = (
        len(y) == n_modes
        and len(mu) == n_grid
        and _get(mu, 0) == Fraction(1)
        and all(
            _get(mu, j) >= 0 and ((in_c[j] if j < len(in_c) else False) or _get(mu, j) == 0)
            for j in range(1, n_grid)
        )
        and all(_get(y, r) >= 0 for r in range(n_modes))
        and all(_get(mu, j) == _mu_from_y_at(j) for j in range(n_grid))
    )
    cs_ok = all(_get(y, r) * _fhat_at(r) == 0 for r in range(1, n_modes)) and all(
        _get(x, j) * _get(mu, j) == 0 for j in range(1, n_grid)
    )
    p_obj = _get(x, 0)
    d_obj = _get(y, 0)
    gap = sum(_get(y, r) * _fhat_at(r) for r in range(1, n_modes)) + sum(
        (-_get(x, j)) * _get(mu, j) for j in range(1, n_grid)
    )
    return {
        "wf": wf,
        "primal_feasible": primal_ok,
        "dual_feasible": dual_ok,
        "comp_slack": cs_ok,
        "primal_obj": _fpair(p_obj),
        "dual_obj": _fpair(d_obj),
        "duality_gap": _fpair(gap),
        "weak_duality_holds": bool(d_obj <= p_obj),
        "dual_gt_one": bool(d_obj > Fraction(1)),
    }


def make_entry(
    vid: int,
    name: str,
    group: str,
    n_grid: int,
    n_modes: int,
    in_c: list[bool],
    mat: list[list[Fraction]],
    x: list[Fraction],
    y: list[Fraction],
    mu: list[Fraction],
) -> dict[str, Any]:
    return {
        "id": vid,
        "name": name,
        "group": group,
        "n_grid": n_grid,
        "n_modes": n_modes,
        "inC": in_c,
        "charMat": _mat_pair(mat),
        "x": _vec_pair(x),
        "y": _vec_pair(y),
        "mu": _vec_pair(mu),
        "expected": eval_vector(n_grid, n_modes, in_c, mat, x, y, mu),
    }


def build_64_vectors() -> list[dict[str, Any]]:
    vecs: list[dict[str, Any]] = []
    vid = 0

    # --- Group A: 32 Feasible / Tight / Valid-Duality Vectors (IDs 0..31) ---
    # 0: Flagship BW_16 / E_8 tight certificate (Theorem 8)
    s_bw = Fraction(1, 2)
    mat_bw = walsh4(s_bw)
    vecs.append(
        make_entry(
            vid, "bw16_e8_tight", "feasible_tight", 4, 4,
            [False, False, True, True], mat_bw,
            [Fraction(1), Fraction(1), Fraction(0), Fraction(0)],
            [Fraction(1), Fraction(1), Fraction(0), Fraction(0)],
            [Fraction(1), Fraction(0), Fraction(1), Fraction(0)],
        )
    )
    vid += 1

    # 1..15: 15 parametric tight Walsh-4 instances across diverse rational scales s = p/q
    scales_tight = [
        Fraction(1, 3), Fraction(1, 4), Fraction(2, 3), Fraction(2, 5), Fraction(3, 5),
        Fraction(3, 7), Fraction(4, 7), Fraction(5, 8), Fraction(7, 12), Fraction(5, 6),
        Fraction(7, 10), Fraction(9, 14), Fraction(11, 16), Fraction(13, 20), Fraction(17, 24),
    ]
    for idx, s in enumerate(scales_tight):
        m = walsh4(s)
        inv2s = Fraction(1, 2) / s
        # Primal x = [inv2s, inv2s, 0, 0] -> fhat = [1, 0, 1, 0] >= 0, P = inv2s
        # Dual y = [inv2s, inv2s*(1-t), 0, inv2s*t] for t in {0, 1/4, 1/2, 3/4}
        t = Fraction((idx % 4), 4)
        y = [inv2s, inv2s * (1 - t), Fraction(0), inv2s * t]
        mu = py_mu_from_y(m, 4, y)
        vecs.append(
            make_entry(
                vid, f"walsh4_tight_scale_{idx}", "feasible_tight", 4, 4,
                [False, False, True, True], m,
                [inv2s, inv2s, Fraction(0), Fraction(0)], y, mu,
            )
        )
        vid += 1

    # 16..23: 8 feasible strict-gap (non-tight) Walsh-4 pairs where P(x) > D(y, mu)
    # With s = 1/2, pick x = [1 + a, 1 - a, -b, b - 2a?]: easiest:
    # fhat = [1, f1, f2, f3] >= 0 -> x = (1/2) W_4 fhat:
    #   x_0 = (1 + f1 + f2 + f3)/2
    #   x_1 = (1 - f1 + f2 - f3)/2
    #   x_2 = (1 + f1 - f2 - f3)/2 <= 0  <=> f2 + f3 >= 1 + f1
    #   x_3 = (1 - f1 - f2 + f3)/2 <= 0  <=> f1 + f2 >= 1 + f3
    # Set f1 = a, f2 = 1 + a + b, f3 = b with a >= 0, b >= 0 -> x_2 = -b <= 0, x_3 = -a <= 0, x_0 = 1 + a + b!
    for idx in range(8):
        a = Fraction(idx + 1, 8)
        b = Fraction((idx % 3) + 1, 6)
        fhat_target = [Fraction(1), a, Fraction(1) + a + b, b]
        x = py_mu_from_y(mat_bw, 4, fhat_target)  # (1/2) W_4 is involutive!
        # Dual: y = [1 - c, 1 - c, c, c] with 0 <= c <= 1/2 -> mu = [1, 0, 1-2c, 0] >= 0, D = 1 - c
        c = Fraction(idx, 16)
        y = [Fraction(1) - c, Fraction(1) - c, c, c]
        mu = py_mu_from_y(mat_bw, 4, y)
        vecs.append(
            make_entry(
                vid, f"walsh4_feasible_gap_{idx}", "feasible_strict_gap", 4, 4,
                [False, False, True, True], mat_bw, x, y, mu,
            )
        )
        vid += 1

    # 24..31: 8 feasible tight & gap 2-point Walsh-2 instances (Z/2 fiber, inC = [false, true])
    for idx in range(8):
        s = Fraction(idx + 2, 5)
        m2 = walsh2(s)
        # x = [1/(2s) + d, 1/(2s) - d] with d >= 1/(2s) so x_1 <= 0; fhat = [1, 2s*d] >= 0
        base = Fraction(1, 2) / s
        d_extra = Fraction(0) if idx < 4 else Fraction(idx - 3, 4)
        x = [base + d_extra, -d_extra]
        # Wait: fhat_0 = s*(base + d_extra - d_extra) = s*base = 1/2? Fix: base = 1/s!
        inv_s = Fraction(1) / s
        x = [inv_s + d_extra, -d_extra]  # fhat_0 = s*(inv_s) = 1, fhat_1 = s*(inv_s + 2*d_extra) >= 0!
        # Dual: y = [y0, y1] >= 0, mu_0 = s*(y0+y1)=1 => y0+y1 = 1/s; mu_1 = s*(y0-y1) >= 0 => y0 >= y1
        # Tight when y1 = 0, y0 = 1/s (if d_extra=0 -> x_1=0, mu_1=1 -> CS holds!)
        y1 = Fraction(0) if idx < 4 else inv_s * Fraction(1, 4)
        y0 = inv_s - y1
        y = [y0, y1]
        mu = py_mu_from_y(m2, 2, y)
        grp = "feasible_tight" if idx < 4 else "feasible_strict_gap"
        vecs.append(
            make_entry(vid, f"walsh2_feasible_{idx}", grp, 2, 2, [False, True], m2, x, y, mu)
        )
        vid += 1

    assert vid == 32, f"Expected 32 feasible vectors, got {vid}"

    # --- Group B: 32 Infeasible / Obstruction / Violating Vectors (IDs 32..63) ---
    # 32: Flagship Cohn-Rajagopal D_5 / A_3 obstruction (dual valid > 1, attempted primal P=1 infeasible!)
    s_a3 = Fraction(144000, 289801)
    mat_a3 = walsh4(s_a3)
    y_a3 = [Fraction(289801, 288000), Fraction(200000, 288000), Fraction(0), Fraction(89801, 288000)]
    mu_a3 = [Fraction(1), Fraction(0), Fraction(200000, 289801), Fraction(89801, 289801)]
    vecs.append(
        make_entry(
            vid, "a3_obstruction_gt_one_primal_fails", "obstruction_gt_one", 4, 4,
            [False, False, True, True], mat_a3,
            [Fraction(1), Fraction(1), Fraction(0), Fraction(0)],  # fhat_0 = 288000/289801 != 1!
            y_a3, mu_a3,
        )
    )
    vid += 1

    # 33: Mutant 1 (dual forbidden support j=1 not in C has mu_1 = 1/2 > 0)
    vecs.append(
        make_entry(
            vid, "mutant_01_forbidden_support", "mutant_violation", 4, 4,
            [False, False, True, True], mat_bw,
            [Fraction(1), Fraction(1), Fraction(0), Fraction(0)],
            [Fraction(3, 2), Fraction(1, 2), Fraction(0), Fraction(0)],
            [Fraction(1), Fraction(1, 2), Fraction(1), Fraction(1, 2)],
        )
    )
    vid += 1

    # 34: Mutant 2 (dual negative Fourier spectrum y_2 = -1/2 < 0)
    vecs.append(
        make_entry(
            vid, "mutant_02_neg_spectrum", "mutant_violation", 4, 4,
            [False, False, True, True], mat_bw,
            [Fraction(1), Fraction(1), Fraction(0), Fraction(0)],
            [Fraction(3, 2), Fraction(1), Fraction(-1, 2), Fraction(0)],
            [Fraction(1), Fraction(0), Fraction(3, 2), Fraction(1, 2)],
        )
    )
    vid += 1

    # 35: Mutant 3 (primal positive value on C: x_2 = 1/2 > 0)
    vecs.append(
        make_entry(
            vid, "mutant_03_pos_on_C", "mutant_violation", 4, 4,
            [False, False, True, True], mat_bw,
            [Fraction(1, 2), Fraction(1, 2), Fraction(1, 2), Fraction(1, 2)],
            [Fraction(1), Fraction(1), Fraction(0), Fraction(0)],
            [Fraction(1), Fraction(0), Fraction(1), Fraction(0)],
        )
    )
    vid += 1

    # 36..41: 6 scaled Cohn-Rajagopal obstruction variants with exact D > 1 and infeasible primal P <= 1
    for idx in range(6):
        eps_num = 1801 + 317 * (idx + 1)
        bound = Fraction(288000 + eps_num, 288000)
        s_v = Fraction(1, 2) / bound
        m_v = walsh4(s_v)
        y_v = [bound, bound * Fraction(3, 4), Fraction(0), bound * Fraction(1, 4)]
        mu_v = py_mu_from_y(m_v, 4, y_v)
        vecs.append(
            make_entry(
                vid, f"a3_obstruction_variant_{idx}", "obstruction_gt_one", 4, 4,
                [False, False, True, True], m_v,
                [Fraction(1), Fraction(1), Fraction(0), Fraction(0)], y_v, mu_v,
            )
        )
        vid += 1

    # 42..46: 5 primal Bochner violations (fhat_r < 0)
    for idx in range(5):
        delta = Fraction(idx + 1, 5)
        fhat_bad = [Fraction(1), -delta, Fraction(1), Fraction(0)]
        x_bad = py_mu_from_y(mat_bw, 4, fhat_bad)
        vecs.append(
            make_entry(
                vid, f"primal_bochner_neg_{idx}", "primal_infeasible", 4, 4,
                [False, False, True, True], mat_bw, x_bad,
                [Fraction(1), Fraction(1), Fraction(0), Fraction(0)],
                [Fraction(1), Fraction(0), Fraction(1), Fraction(0)],
            )
        )
        vid += 1

    # 47..51: 5 primal normalization violations (fhat_0 != 1)
    for idx in range(5):
        scale_err = Fraction(idx + 2, idx + 3)
        x_bad = [scale_err, scale_err, Fraction(0), Fraction(0)]
        vecs.append(
            make_entry(
                vid, f"primal_norm_bad_{idx}", "primal_infeasible", 4, 4,
                [False, False, True, True], mat_bw, x_bad,
                [Fraction(1), Fraction(1), Fraction(0), Fraction(0)],
                [Fraction(1), Fraction(0), Fraction(1), Fraction(0)],
            )
        )
        vid += 1

    # 52..55: 4 dual origin-mass violations (mu_0 != 1)
    for idx in range(4):
        fac = Fraction(idx + 2, idx + 1)
        y_bad = [fac, fac, Fraction(0), Fraction(0)]
        mu_bad = py_mu_from_y(mat_bw, 4, y_bad)
        vecs.append(
            make_entry(
                vid, f"dual_origin_mass_bad_{idx}", "dual_infeasible", 4, 4,
                [False, False, True, True], mat_bw,
                [Fraction(1), Fraction(1), Fraction(0), Fraction(0)], y_bad, mu_bad,
            )
        )
        vid += 1

    # 56..59: 4 dual Parseval linkage violations (mu != K^T y)
    for idx in range(4):
        mu_bad = [Fraction(1), Fraction(0), Fraction(1) + Fraction(idx + 1, 7), Fraction(0)]
        vecs.append(
            make_entry(
                vid, f"dual_parseval_mismatch_{idx}", "dual_infeasible", 4, 4,
                [False, False, True, True], mat_bw,
                [Fraction(1), Fraction(1), Fraction(0), Fraction(0)],
                [Fraction(1), Fraction(1), Fraction(0), Fraction(0)],
                mu_bad,
            )
        )
        vid += 1

    # 60..61: 2 dual negative space measure violations (mu_2 < 0 on C)
    for idx in range(2):
        # y = [1/2, 0, 1, 1/2] -> mu = (1/2)[2, 0, -1, 0] = [1, 0, -1/2, 0]
        y_bad = [Fraction(1, 2) - Fraction(idx, 8), Fraction(0), Fraction(1) + Fraction(idx, 8), Fraction(1, 2)]
        mu_bad = py_mu_from_y(mat_bw, 4, y_bad)
        vecs.append(
            make_entry(
                vid, f"dual_neg_space_measure_{idx}", "dual_infeasible", 4, 4,
                [False, False, True, True], mat_bw,
                [Fraction(1), Fraction(1), Fraction(0), Fraction(0)], y_bad, mu_bad,
            )
        )
        vid += 1

    # 62: Well-formedness violation (0 in C: inC[0] = true)
    vecs.append(
        make_entry(
            vid, "wf_origin_in_C", "wf_violation", 4, 4,
            [True, False, True, True], mat_bw,
            [Fraction(1), Fraction(1), Fraction(0), Fraction(0)],
            [Fraction(1), Fraction(1), Fraction(0), Fraction(0)],
            [Fraction(1), Fraction(0), Fraction(1), Fraction(0)],
        )
    )
    vid += 1

    # 63: Length mismatch violation (x truncated to length 3)
    vecs.append(
        make_entry(
            vid, "length_mismatch_x", "shape_violation", 4, 4,
            [False, False, True, True], mat_bw,
            [Fraction(1), Fraction(1), Fraction(0)],
            [Fraction(1), Fraction(1), Fraction(0), Fraction(0)],
            [Fraction(1), Fraction(0), Fraction(1), Fraction(0)],
        )
    )
    vid += 1

    assert len(vecs) == 64, f"Expected 64 vectors, got {len(vecs)}"
    n_feas = sum(1 for v in vecs if v["expected"]["wf"] and v["expected"]["primal_feasible"] and v["expected"]["dual_feasible"])
    n_infeas = 64 - n_feas
    assert n_feas == 32 and n_infeas == 32, f"Expected 32/32 split, got {n_feas}/{n_infeas}"
    return vecs


def main() -> None:
    vecs = build_64_vectors()
    payload = {
        "schema": "fibered_lp_golden_vectors_v1",
        "paper": "arXiv:2607.25254",
        "lean_toolchain": "leanprover/lean4:v4.36.0",
        "total_vectors": len(vecs),
        "feasible_count": 32,
        "infeasible_or_obstruction_count": 32,
        "vectors": vecs,
    }
    OUT_PATH.parent.mkdir(parents=True, exist_ok=True)
    OUT_PATH.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8", newline="\n")
    print(f"Wrote {len(vecs)} golden vectors to {OUT_PATH}")


if __name__ == "__main__":
    main()
