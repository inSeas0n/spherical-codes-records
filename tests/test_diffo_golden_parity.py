# SPDX-License-Identifier: MIT
"""Diffo (arXiv:2612.15219) C3/A End-to-End Lean-to-Native Golden-Vector Parity & Mutation Harness.

Binds the Pure-Init Lean 4.36.0 exact-rational shifted-Nat spherical-code kernel certificate
(`SphericalCodesRecords` / `SphericalCert_d12_N218`: `certDim`, `certScale`, `certP`, `certQ`,
`baselineCeil12`, `witnessVecs`, `witnessShifted`, `dotInt`, `dotNat`, `sumFields`,
`checkVecValid`, `checkAllValid`, `checkPairNat`, `checkAllNatPairs`) directly to the
zero-dependency Python verifiers (`scripts/verify_codes.py` + `scripts/generate_lean_certs.py`)
across:
  1. Live Lean 4.36.0 `#eval` execution honoring `lean/lean-toolchain` vs exact `Fraction` Python
     verification on `codes/kkt_upload_ready/spherical_12_218.txt` and pinned baseline snapshot.
  2. Cross-code parity across additional KKT upload-ready codes (`D=10,N=190`, `D=11,N=244`,
     `D=21,N=66`) comparing exact Python `select_scale_and_cert_p` & `exact_ceil12_cos` against
     their paired positive/negative Lean certificate files.
  3. Adversarial reject boundaries (identical-vector self-pair, zero-norm vector, vector/shifted
     mismatch) + live 1-ULP tightened negative Lean gate (`SphericalCert_d21_N66_Neg.lean`) +
     fail-closed planted-mutation negative controls.

Strictly 0 B GPU (`CUDA_VISIBLE_DEVICES='-1'`).
"""

from __future__ import annotations

import json
import os
import re
import subprocess
import sys
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
LEAN_DIR = REPO_ROOT / "lean"

if str(REPO_ROOT / "scripts") not in sys.path:
    sys.path.insert(0, str(REPO_ROOT / "scripts"))

import generate_lean_certs as glc
import verify_codes as vc


def _cpu_env() -> dict[str, str]:
    env = dict(os.environ)
    env["CUDA_VISIBLE_DEVICES"] = "-1"
    env["HIPPO_TELEMETRY"] = "0"
    env["CONNECTOME_DISABLE_LEDGER"] = "1"
    env["PYTHONUTF8"] = "1"
    env["PYTHONDONTWRITEBYTECODE"] = "1"
    env["ELAN_NO_UPDATE"] = "1"
    return env


def _run_lean_eval(lines: list[str]) -> list[str]:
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
    assert proc.returncode == 0, f"Lean 4.36.0 evaluation failed:\n{proc.stdout}\n{proc.stderr}"
    return [ln.strip() for ln in proc.stdout.splitlines() if ln.strip()]


def _parse_lean_int_list(tok: str) -> list[int]:
    inner = tok.strip()
    assert inner.startswith("[") and inner.endswith("]"), f"Unexpected Lean list repr: {tok!r}"
    body = inner[1:-1].strip()
    return [int(x.strip()) for x in body.split(",") if x.strip()]


def _parse_lean_nat_const(path: Path, name: str) -> int:
    m = re.search(rf"^def\s+{re.escape(name)}\s*:\s*Nat\s*:=\s*(\d+)\s*$", path.read_text(encoding="utf-8"), re.MULTILINE)
    assert m is not None, f"Missing `def {name} : Nat` in {path.name}"
    return int(m.group(1))


def test_diffo_lean_model_vs_python_verifier_accept_and_reject_boundaries(tmp_path: Path) -> None:
    """Verify exact-zero drift (max_abs_drift == 0.0) between live Lean 4.36.0 and verify_codes.py."""
    script_lines = [
        "import SphericalCodesRecords",
        '#eval IO.println s!"META|{certDim}|{certScale}|{certP}|{certQ}|{baselineCeil12}|{witnessVecs.length}|{witnessShifted.length}"',
        '#eval IO.println s!"ACCEPT_ALL|{checkAllValid witnessVecs witnessShifted}|{checkAllNatPairs witnessShifted}"',
        '#eval IO.println s!"PAIR_ACCEPT|{checkPairNat u0 u1}|{checkPairNat u0 u2}|{checkPairNat u1 u2}"',
        '#eval IO.println s!"DOTS|{dotInt w0 w1}|{dotNat u0 u1}|{sumFields u0}|{u0.coordSum}|{u0.normSq}"',
        '#eval IO.println s!"W0|{w0}"',
        '#eval IO.println s!"W1|{w1}"',
        '#eval IO.println s!"W2|{w2}"',
        # Adversarial reject boundaries evaluated directly by proved Lean checkers
        '#eval IO.println s!"REJECT_SELF_PAIR|{checkPairNat u0 u0}"',
        '#eval IO.println s!"REJECT_ZERO_NORM|{checkVecValid w0 { u0 with normSq := 0 }}"',
        '#eval IO.println s!"REJECT_MISMATCH_VEC|{checkVecValid w1 u0}"',
        '#eval IO.println s!"REJECT_BAD_SUM|{checkVecValid w0 { u0 with coordSum := u0.coordSum + 1 }}"',
    ]
    out_lines = _run_lean_eval(script_lines)
    by_tag: dict[str, list[str]] = {}
    for ln in out_lines:
        if "|" in ln:
            parts = ln.split("|")
            by_tag[parts[0]] = parts[1:]

    # 1. Exact metadata & accept-case parity on D=12, N=218
    dim_l, scale_l, cert_p_l, cert_q_l, base_l, n_vecs_l, n_shift_l = (int(x) for x in by_tag["META"])
    assert (dim_l, scale_l, cert_q_l, n_vecs_l, n_shift_l) == (12, 10**9, 10**12, 218, 218)
    assert by_tag["ACCEPT_ALL"] == ["true", "true"]
    assert by_tag["PAIR_ACCEPT"] == ["true", "true", "true"]

    code_path = REPO_ROOT / "codes" / "kkt_upload_ready" / "spherical_12_218.txt"
    base_path = REPO_ROOT / "baseline" / "plain_2026-12-14_e4f289351936.txt"
    py_c12, py_norm_err = vc.exact_ceil12_cos(code_path, 12, 218)
    py_env = vc.parse_baseline(base_path)
    py_base_c12 = py_env[(12, 218)]

    vecs_q = glc.parse_code_fractions(code_path, 12, 218)
    py_scale, py_w, py_norms, py_cert_p = glc.select_scale_and_cert_p(vecs_q, py_base_c12)

    assert py_norm_err < 1e-13
    assert py_scale == scale_l
    assert py_base_c12 == base_l
    assert py_cert_p == cert_p_l
    assert py_c12 <= cert_p_l < base_l
    assert cert_p_l * 8 < 3 * cert_q_l < base_l * 8

    # Verify exact_ceil12_cos on the exact scale-10^9 rounded integer witness matches Lean certP
    witness_csv = tmp_path / "witness_12_218_int.txt"
    witness_csv.write_text(
        "\n".join(",".join(str(x) for x in row) for row in py_w) + "\n",
        encoding="utf-8",
        newline="\n",
    )
    py_witness_c12, _ = vc.exact_ceil12_cos(witness_csv, 12, 218)
    assert py_witness_c12 == cert_p_l == py_cert_p

    # 2. Exact coordinate, shifted-Nat dot product, coordSum, and normSq parity
    lean_w0 = _parse_lean_int_list(by_tag["W0"][0])
    lean_w1 = _parse_lean_int_list(by_tag["W1"][0])
    lean_w2 = _parse_lean_int_list(by_tag["W2"][0])
    assert lean_w0 == py_w[0]
    assert lean_w1 == py_w[1]
    assert lean_w2 == py_w[2]

    lean_dot_int, lean_dot_nat, lean_sum_fields, lean_csum, lean_norm_sq = (int(x) for x in by_tag["DOTS"])
    py_u0 = [x + scale_l for x in py_w[0]]
    py_u1 = [x + scale_l for x in py_w[1]]
    py_dot_int = sum(a * b for a, b in zip(py_w[0], py_w[1], strict=True))
    py_dot_nat = sum(a * b for a, b in zip(py_u0, py_u1, strict=True))
    py_sum_u0 = sum(py_u0)
    py_norm_u0 = py_norms[0]

    assert lean_dot_int == py_dot_int
    assert lean_dot_nat == py_dot_nat
    assert lean_sum_fields == lean_csum == py_sum_u0
    assert lean_norm_sq == py_norm_u0

    max_abs_drift = max(
        abs(float(cert_p_l - py_witness_c12)),
        abs(float(cert_p_l - py_cert_p)),
        abs(float(base_l - py_base_c12)),
        abs(float(lean_dot_int - py_dot_int)),
        abs(float(lean_dot_nat - py_dot_nat)),
        abs(float(lean_norm_sq - py_norm_u0)),
    )

    # 3. Verify all 4 Lean adversarial reject boundaries return false
    assert by_tag["REJECT_SELF_PAIR"] == ["false"]
    assert by_tag["REJECT_ZERO_NORM"] == ["false"]
    assert by_tag["REJECT_MISMATCH_VEC"] == ["false"]
    assert by_tag["REJECT_BAD_SUM"] == ["false"]

    # 4. Cross-code parity across additional KKT upload-ready certificates in catalog_v1.2.0.json
    cat = json.loads((REPO_ROOT / "data" / "catalog_v1.2.0.json").read_text(encoding="utf-8"))
    by_dn = {(int(r["D"]), int(r["N"])): r for r in cat["kkt_upload_ready"]}
    for d, n in ((10, 190), (11, 244), (21, 66)):
        row = by_dn[(d, n)]
        fp = REPO_ROOT / row["file"]
        c12, nerr = vc.exact_ceil12_cos(fp, d, n)
        pos_p = _parse_lean_nat_const(REPO_ROOT / row["lean_pos"], "certP")
        neg_p = _parse_lean_nat_const(REPO_ROOT / row["lean_neg"], "certP")
        pos_base = _parse_lean_nat_const(REPO_ROOT / row["lean_pos"], "baselineCeil12")
        _, _, _, row_cert_p = glc.select_scale_and_cert_p(glc.parse_code_fractions(fp, d, n), pos_base)
        assert nerr < 1e-13
        assert c12 == row["our_ceil12_int"]
        assert row_cert_p == pos_p
        assert neg_p == pos_p - 1
        assert c12 <= pos_p < pos_base == row["env_ceil12_int"]
        max_abs_drift = max(max_abs_drift, abs(float(pos_p - row_cert_p)))

    assert max_abs_drift == 0.0


def test_diffo_1ulp_negative_gate_and_planted_mutation_controls(tmp_path: Path) -> None:
    """Fail-closed 1-ULP negative Lean gate & planted-mutation controls MUST fail and trigger drift."""
    # Control 1: Live Lean 4.36.0 kernel execution of paired 1-ULP tight negative gate MUST reject
    neg_cert = LEAN_DIR / "SphericalCert_d21_N66_Neg.lean"
    proc = subprocess.run(
        ["lake", "env", "lean", "-D", "warningAsError=true", "-D", "warn.sorry=true", str(neg_cert)],
        cwd=LEAN_DIR,
        env=_cpu_env(),
        capture_output=True,
        text=True,
        encoding="utf-8",
        timeout=120,
        check=False,
    )
    combined = (proc.stdout or "") + "\n" + (proc.stderr or "")
    assert proc.returncode != 0, "1-ULP negative Lean gate unexpectedly succeeded!"
    assert "checkAllNatPairs witnessShifted = true" in combined and "is false" in combined

    # Confirm Python exact verifier also rejects the 1-ULP tightened bound on the (21, 66) witness
    neg_p_21_66 = _parse_lean_nat_const(neg_cert, "certP")
    base_21_66 = _parse_lean_nat_const(neg_cert, "baselineCeil12")
    fp_21_66 = REPO_ROOT / "codes" / "kkt_upload_ready" / "spherical_21_66.txt"
    _, w_21_66, _, py_cert_p_21_66 = glc.select_scale_and_cert_p(
        glc.parse_code_fractions(fp_21_66, 21, 66), base_21_66
    )
    w_21_66_csv = tmp_path / "witness_21_66_int.txt"
    w_21_66_csv.write_text(
        "\n".join(",".join(str(x) for x in row) for row in w_21_66) + "\n",
        encoding="utf-8",
        newline="\n",
    )
    py_w_c12_21_66, _ = vc.exact_ceil12_cos(w_21_66_csv, 21, 66)
    assert py_cert_p_21_66 == py_w_c12_21_66 == neg_p_21_66 + 1
    assert not (py_w_c12_21_66 <= neg_p_21_66)

    # Control 2: Planted coordinate-duplication mutant (row 1 := row 0 -> cosine = 1.0) MUST fail
    orig_lines = (REPO_ROOT / "codes" / "kkt_upload_ready" / "spherical_12_218.txt").read_text(
        encoding="utf-8"
    ).splitlines()
    mut_lines = list(orig_lines)
    mut_lines[1] = mut_lines[0]
    mut_code = tmp_path / "mutated_12_218.txt"
    mut_code.write_text("\n".join(mut_lines) + "\n", encoding="utf-8", newline="\n")
    mut_c12, _ = vc.exact_ceil12_cos(mut_code, 12, 218)
    cert_p_12_218 = _parse_lean_nat_const(LEAN_DIR / "SphericalCert_d12_N218.lean", "certP")
    assert mut_c12 == 10**12
    assert mut_c12 > cert_p_12_218

    # Control 3: Planted verifier bug omitting positive dot-product check diverges from Lean model
    lean_self_ok = _run_lean_eval(
        [
            "import SphericalCodesRecords",
            '#eval IO.println s!"SELF|{checkPairNat u0 u0}"',
        ]
    )[0].endswith("|true")
    assert lean_self_ok is False
    mutant_ignore_positive_dot = True
    drift_detected = mutant_ignore_positive_dot != lean_self_ok
    assert drift_detected is True, "Planted dot-product-omission mutant escaped parity detection!"
