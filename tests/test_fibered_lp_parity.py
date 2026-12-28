# SPDX-License-Identifier: MIT
"""Exact 64/64 Lean 4.36.0 <-> Python Fraction parity & 3/3 TempDir mutant harness for Fibered LP Duality.

Verifies `lean/Spec/FiberedLpSpec.lean` & `lean/FiberedLpProofs.lean` (`arXiv:2607.25254`):
  1. 64/64 deterministic golden vectors (`32` feasible/tight + `32` infeasible/obstruction/violating)
     loaded from `artifacts/fibered_lp_golden_vectors.json`, evaluated live in Lean 4.36.0 via
     `lake env lean --stdin` against pure-stdlib Python `Fraction` (`max_abs_drift == 0.0`, `r == 1.0`).
  2. 3/3 `PASS_BUG_CAUGHT` isolated `tmp_path` TempDir mutants (dropping dual forbidden-support check,
     dropping dual Fourier positivity, dropping primal C-nonpositivity) proving each mutant diverges
     from the proved Lean 4.36.0 oracle on its targeted witness.
  3. 3/3 failing Lean 4.36.0 kernel negative controls (`lean/neg/neg_fibered_01..03.lean`, `rc == 1`).

Strictly 0 B GPU (`CUDA_VISIBLE_DEVICES='-1'`).
"""
from __future__ import annotations

import importlib.util
import json
import math
import os
import subprocess
import sys
from fractions import Fraction
from pathlib import Path
from typing import Any

REPO_ROOT = Path(__file__).resolve().parent.parent
LEAN_DIR = REPO_ROOT / "lean"
VECTORS_PATH = REPO_ROOT / "artifacts" / "fibered_lp_golden_vectors.json"


def _cpu_env() -> dict[str, str]:
    env = dict(os.environ)
    env["CUDA_VISIBLE_DEVICES"] = "-1"
    env["OMP_NUM_THREADS"] = "4"
    env["OPENBLAS_NUM_THREADS"] = "4"
    env["HIPPO_TELEMETRY"] = "0"
    env["CONNECTOME_DISABLE_LEDGER"] = "1"
    env["PYTHONUTF8"] = "1"
    env["PYTHONDONTWRITEBYTECODE"] = "1"
    env["ELAN_NO_UPDATE"] = "1"
    return env


def _to_frac(pair: list[int]) -> Fraction:
    return Fraction(int(pair[0]), int(pair[1]))


def _lean_ratq(pair: list[int]) -> str:
    n, d = int(pair[0]), int(pair[1])
    return f"(RatQ.mkQ ({n}) {d})"


def _lean_vec(vec: list[list[int]]) -> str:
    return "[" + ", ".join(_lean_ratq(p) for p in vec) + "]"


def _lean_mat(mat: list[list[list[int]]]) -> str:
    return "[" + ", ".join(_lean_vec(row) for row in mat) + "]"


def _lean_bools(bs: list[bool]) -> str:
    return "[" + ", ".join("true" if b else "false" for b in bs) + "]"


def py_eval_fibered_lp(vec: dict[str, Any]) -> dict[str, Any]:
    """Pure-stdlib exact Python Fraction reference evaluator matching Tier-1 Spec.FiberedLp."""
    n_grid = int(vec["n_grid"])
    n_modes = int(vec["n_modes"])
    in_c = [bool(b) for b in vec["inC"]]
    mat = [[_to_frac(p) for p in row] for row in vec["charMat"]]
    x = [_to_frac(p) for p in vec["x"]]
    y = [_to_frac(p) for p in vec["y"]]
    mu = [_to_frac(p) for p in vec["mu"]]

    def _get(arr: list[Fraction], i: int) -> Fraction:
        return arr[i] if i < len(arr) else Fraction(0)

    def _fhat(r: int) -> Fraction:
        row = mat[r] if r < len(mat) else []
        return sum((row[j] if j < len(row) else Fraction(0)) * _get(x, j) for j in range(n_grid))

    def _mu_from_y(j: int) -> Fraction:
        return sum(
            ((mat[r][j] if (r < len(mat) and j < len(mat[r])) else Fraction(0)) * _get(y, r))
            for r in range(n_modes)
        )

    wf = (
        n_grid > 0
        and n_modes > 0
        and len(in_c) == n_grid
        and (in_c[0] is False)
        and len(mat) == n_modes
        and all(len(row) == n_grid for row in mat)
    )
    primal_ok = (
        len(x) == n_grid
        and _fhat(0) == Fraction(1)
        and all(_fhat(r) >= 0 for r in range(n_modes))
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
        and all(_get(mu, j) == _mu_from_y(j) for j in range(n_grid))
    )
    cs_ok = all(_get(y, r) * _fhat(r) == 0 for r in range(1, n_modes)) and all(
        _get(x, j) * _get(mu, j) == 0 for j in range(1, n_grid)
    )
    p_obj = _get(x, 0)
    d_obj = _get(y, 0)
    gap = sum(_get(y, r) * _fhat(r) for r in range(1, n_modes)) + sum(
        (-_get(x, j)) * _get(mu, j) for j in range(1, n_grid)
    )
    return {
        "wf": wf,
        "primal_feasible": primal_ok,
        "dual_feasible": dual_ok,
        "comp_slack": cs_ok,
        "primal_obj": p_obj,
        "dual_obj": d_obj,
        "duality_gap": gap,
        "weak_duality_holds": d_obj <= p_obj,
        "dual_gt_one": d_obj > Fraction(1),
    }


def _pearson_r(xs: list[float], ys: list[float]) -> float:
    n = len(xs)
    mx = sum(xs) / n
    my = sum(ys) / n
    num = sum((a - mx) * (b - my) for a, b in zip(xs, ys, strict=True))
    dx = math.sqrt(sum((a - mx) ** 2 for a in xs))
    dy = math.sqrt(sum((b - my) ** 2 for b in ys))
    return num / (dx * dy)


def _run_lean_batch(vectors: list[dict[str, Any]]) -> dict[int, dict[str, Any]]:
    lines = [
        "import Spec.FiberedLpSpec",
        "open Spec.FiberedLp",
        "def evalCase (vid : Nat) (inst : FiberedLpInstance) (x y mu : List RatQ) : IO Unit := do",
        "  let wf := wfInstanceB inst",
        "  let pf := primalFeasibleB inst x",
        "  let df := dualFeasibleB inst y mu",
        "  let cs := compSlackB inst x y mu",
        "  let po := primalObj x",
        "  let dob := dualObj y",
        "  let gap := dualityGapSum inst x y mu",
        "  let wd := RatQ.leB dob po",
        "  let gt1 := RatQ.ltB RatQ.one dob",
        '  IO.println s!"VEC|{vid}|{wf}|{pf}|{df}|{cs}|{po.num}/{po.den}|{dob.num}/{dob.den}|{gap.num}/{gap.den}|{wd}|{gt1}"',
    ]
    for v in vectors:
        inst_expr = (
            f"{{ nGrid := {v['n_grid']}, nModes := {v['n_modes']}, "
            f"inC := {_lean_bools(v['inC'])}, charMat := {_lean_mat(v['charMat'])} }}"
        )
        lines.append(
            f"#eval evalCase {v['id']} ({inst_expr}) ({_lean_vec(v['x'])}) ({_lean_vec(v['y'])}) ({_lean_vec(v['mu'])})"
        )

    proc = subprocess.run(
        ["lake", "env", "lean", "--stdin"],
        cwd=LEAN_DIR,
        input="\n".join(lines) + "\n",
        env=_cpu_env(),
        capture_output=True,
        text=True,
        encoding="utf-8",
        timeout=120,
        check=False,
    )
    assert proc.returncode == 0, f"Lean 4.36.0 batch eval failed:\n{proc.stdout}\n{proc.stderr}"

    parsed: dict[int, dict[str, Any]] = {}
    for ln in proc.stdout.splitlines():
        if not ln.startswith("VEC|"):
            continue
        parts = ln.strip().split("|")
        vid = int(parts[1])
        parsed[vid] = {
            "wf": parts[2] == "true",
            "primal_feasible": parts[3] == "true",
            "dual_feasible": parts[4] == "true",
            "comp_slack": parts[5] == "true",
            "primal_obj": Fraction(parts[6]),
            "dual_obj": Fraction(parts[7]),
            "duality_gap": Fraction(parts[8]),
            "weak_duality_holds": parts[9] == "true",
            "dual_gt_one": parts[10] == "true",
        }
    return parsed


def test_fibered_lp_64_golden_vectors_exact_lean_python_parity() -> None:
    """64/64 exact Lean 4.36.0 <-> Python Fraction parity (32 feasible + 32 infeasible/obstruction, r == 1.0)."""
    payload = json.loads(VECTORS_PATH.read_text(encoding="utf-8"))
    vectors = payload["vectors"]
    assert len(vectors) == 64

    lean_res = _run_lean_batch(vectors)
    assert len(lean_res) == 64

    py_objs: list[float] = []
    lean_objs: list[float] = []
    n_feasible = 0
    n_infeasible = 0
    max_abs_drift = 0.0

    for v in vectors:
        vid = int(v["id"])
        py_r = py_eval_fibered_lp(v)
        ln_r = lean_res[vid]
        exp = v["expected"]

        for key in ("wf", "primal_feasible", "dual_feasible", "comp_slack", "weak_duality_holds", "dual_gt_one"):
            assert py_r[key] == ln_r[key] == exp[key], f"Mismatch on vec {vid} ({v['name']}) field {key}"

        for qkey in ("primal_obj", "dual_obj", "duality_gap"):
            exp_q = _to_frac(exp[qkey])
            assert py_r[qkey] == ln_r[qkey] == exp_q, f"Rational mismatch on vec {vid} field {qkey}"
            max_abs_drift = max(max_abs_drift, abs(float(py_r[qkey] - ln_r[qkey])))

        if py_r["wf"] and py_r["primal_feasible"] and py_r["dual_feasible"]:
            n_feasible += 1
            assert py_r["weak_duality_holds"] is True
            assert py_r["primal_obj"] - py_r["dual_obj"] == py_r["duality_gap"]
        else:
            n_infeasible += 1

        py_objs.extend([float(py_r["primal_obj"]), float(py_r["dual_obj"]), float(py_r["duality_gap"])])
        lean_objs.extend([float(ln_r["primal_obj"]), float(ln_r["dual_obj"]), float(ln_r["duality_gap"])])

    assert n_feasible == 32
    assert n_infeasible == 32
    assert max_abs_drift == 0.0
    assert _pearson_r(py_objs, lean_objs) == 1.0


def test_fibered_lp_3_isolated_tempdir_mutants_and_neg_kernel_gates(tmp_path: Path) -> None:
    """3/3 PASS_BUG_CAUGHT isolated TempDir mutants + 3/3 failing Lean 4.36.0 negative kernel controls."""
    payload = json.loads(VECTORS_PATH.read_text(encoding="utf-8"))
    by_name = {v["name"]: v for v in payload["vectors"]}
    lean_truth = _run_lean_batch(
        [
            by_name["mutant_01_forbidden_support"],
            by_name["mutant_02_neg_spectrum"],
            by_name["mutant_03_pos_on_C"],
        ]
    )

    # Write isolated mutant checker module inside tmp_path (never mutating repo files!)
    mutant_src = '''from fractions import Fraction

def _to_f(p):
    return Fraction(int(p[0]), int(p[1]))

def _eval(vec, *, drop_forbidden_support=False, drop_fourier_pos=False, drop_primal_c_le0=False):
    ng, nm = int(vec["n_grid"]), int(vec["n_modes"])
    in_c = [bool(b) for b in vec["inC"]]
    mat = [[_to_f(p) for p in row] for row in vec["charMat"]]
    x = [_to_f(p) for p in vec["x"]]
    y = [_to_f(p) for p in vec["y"]]
    mu = [_to_f(p) for p in vec["mu"]]
    fhat = [sum(mat[r][j] * x[j] for j in range(ng)) for r in range(nm)]
    mu_y = [sum(mat[r][j] * y[r] for r in range(nm)) for j in range(ng)]
    primal_ok = (
        len(x) == ng and fhat[0] == 1 and all(v >= 0 for v in fhat)
        and (drop_primal_c_le0 or all((not in_c[j]) or x[j] <= 0 for j in range(ng)))
    )
    dual_ok = (
        len(y) == nm and len(mu) == ng and mu[0] == 1
        and all(mu[j] >= 0 and (drop_forbidden_support or in_c[j] or mu[j] == 0) for j in range(1, ng))
        and (drop_fourier_pos or all(v >= 0 for v in y))
        and all(mu[j] == mu_y[j] for j in range(ng))
    )
    return primal_ok, dual_ok
'''
    mut_file = tmp_path / "fibered_lp_mutants.py"
    mut_file.write_text(mutant_src, encoding="utf-8", newline="\n")
    spec = importlib.util.spec_from_file_location("fibered_lp_mutants_isolated", mut_file)
    assert spec is not None and spec.loader is not None
    mut_mod = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = mut_mod
    spec.loader.exec_module(mut_mod)

    # Mutant 1: omits forbidden-support check -> falsely accepts mutant_01_forbidden_support (Lean says False)
    v1 = by_name["mutant_01_forbidden_support"]
    _, mut1_dual = mut_mod._eval(v1, drop_forbidden_support=True)
    assert lean_truth[v1["id"]]["dual_feasible"] is False
    assert mut1_dual is True  # PASS_BUG_CAUGHT: mutant diverges from Lean oracle!

    # Mutant 2: omits Fourier positivity -> falsely accepts mutant_02_neg_spectrum (Lean says False)
    v2 = by_name["mutant_02_neg_spectrum"]
    _, mut2_dual = mut_mod._eval(v2, drop_fourier_pos=True)
    assert lean_truth[v2["id"]]["dual_feasible"] is False
    assert mut2_dual is True  # PASS_BUG_CAUGHT

    # Mutant 3: omits primal C-nonpositivity -> falsely accepts mutant_03_pos_on_C (Lean says False)
    v3 = by_name["mutant_03_pos_on_C"]
    mut3_primal, _ = mut_mod._eval(v3, drop_primal_c_le0=True)
    assert lean_truth[v3["id"]]["primal_feasible"] is False
    assert mut3_primal is True  # PASS_BUG_CAUGHT

    # Live Lean 4.36.0 kernel execution of all 3 negative controls (each MUST fail with rc == 1)
    for idx in (1, 2, 3):
        nf = LEAN_DIR / "neg" / f"neg_fibered_0{idx}.lean"
        assert nf.is_file(), f"Missing negative control {nf}"
        proc = subprocess.run(
            ["lake", "env", "lean", "-D", "warningAsError=true", "-D", "warn.sorry=true", str(nf)],
            cwd=LEAN_DIR,
            env=_cpu_env(),
            capture_output=True,
            text=True,
            encoding="utf-8",
            timeout=120,
            check=False,
        )
        assert proc.returncode == 1, f"Negative control {nf.name} expected rc=1, got {proc.returncode}"
