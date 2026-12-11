#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""Standalone Init-only Lean 4.36.0 kernel certificate generator for spherical codes.

Generates Pure-Nat Shifted-Vector positive (`SphericalCert_d{D}_N{N}.lean`) and
1-ULP tight negative (`SphericalCert_d{D}_N{N}_Neg.lean`) certificates for every
KKT upload-ready spherical code in `data/catalog_v1.1.0.json`.

Architecture (ZERO Mathlib, ZERO sorryAx, ZERO native_decide, ZERO Classical.choice):
  - Fixed-arity unrolled `structure ShiftedVec` with `x0..x{D-1} : Nat`, `coordSum : Nat`,
    and `normSq : Nat` eliminates `List` cons-traversal inside the O(N^2) kernel reduction.
  - Pure-Nat shifted inner product identity (`u_k = w_k + S >= 0`):
        dotInt w_i w_j + S * (sum_i + sum_j) = dotNat u_i u_j + D * S^2.
  - Pairs with `dotInt w_i w_j <= 0` short-circuit immediately via `Nat.ble` (~50%+ of pairs).
  - Positive pairs verify `certQ^2 * dot^2 < certP^2 * normSq_i * normSq_j` in native GMP Nat,
    with `certQ = 10^12` and minimal `certP = floor(mu_witness * 10^12) + 1 <= baselineCeil12 - 1`.
  - Companion `_Neg.lean` tightens `certP` by `-1` (`10^-12`), causing a single exact kernel
    decision failure on `checkAllNatPairs witnessShifted = true`.
"""
from __future__ import annotations

import argparse
import json
import math
import time
from concurrent.futures import ProcessPoolExecutor
from fractions import Fraction
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CERT_Q = 10**12


def parse_code_fractions(path: Path, D: int, N: int) -> list[list[Fraction]]:
    raw_lines = [ln.strip() for ln in path.read_text(encoding="utf-8").splitlines() if ln.strip()]
    if len(raw_lines) != N:
        raise ValueError(f"{path.name}: expected {N} lines, got {len(raw_lines)}")
    vecs: list[list[Fraction]] = []
    for idx, ln in enumerate(raw_lines):
        toks = [t.strip() for t in ln.split(",")]
        if len(toks) != D:
            raise ValueError(f"{path.name}: line {idx + 1} expected {D} coords, got {len(toks)}")
        vecs.append([Fraction(t) for t in toks])
    return vecs


def select_scale_and_cert_p(
    vecs_q: list[list[Fraction]],
    baseline_ceil12: int,
) -> tuple[int, list[list[int]], list[int], int]:
    """Select smallest power-of-10 scale >= 10^9 such that rounded witness strictly beats baseline_ceil12."""
    N = len(vecs_q)
    for exp in (9, 10, 11, 12, 13, 14, 15):
        scale = 10**exp
        W = [[round(v * scale) for v in row] for row in vecs_q]
        norms = [sum(x * x for x in row) for row in W]
        if any(ns <= 0 for ns in norms):
            continue
        best_num, best_den = 0, 1
        for i in range(N):
            wi, ni = W[i], norms[i]
            for j in range(i + 1, N):
                d = sum(a * b for a, b in zip(wi, W[j], strict=True))
                if d > 0:
                    num = d * d
                    den = ni * norms[j]
                    if num * best_den > best_num * den:
                        best_num, best_den = num, den
        # Smallest integer certP such that best_num * CERT_Q^2 < certP^2 * best_den
        cert_p = math.isqrt((best_num * CERT_Q * CERT_Q) // best_den)
        while cert_p * cert_p * best_den <= best_num * CERT_Q * CERT_Q:
            cert_p += 1
        if cert_p <= baseline_ceil12 - 1:
            return scale, W, norms, cert_p
    raise RuntimeError(f"Could not find integer witness scale beating baseline_ceil12={baseline_ceil12}")


def render_spherical_lean(
    D: int,
    N: int,
    scale: int,
    W: list[list[int]],
    norms: list[int],
    cert_p: int,
    baseline_ceil12: int,
    neg: bool = False,
    baseline_date: str = "2026-12-09",
) -> str:
    p_use = cert_p - 1 if neg else cert_p
    shifted = [[x + scale for x in row] for row in W]
    if any(any(u < 0 for u in row) for row in shifted):
        raise ValueError(f"Negative shifted coordinate at D={D} N={N} scale={scale}")

    fields = "\n".join(f"  x{k} : Nat" for k in range(D))
    to_list_nat_expr = "[" + ", ".join(f"u.x{k}" for k in range(D)) + "]"

    # Right-associated unrolled sums match dotListNat / sumListNat by `rfl`
    dot_rhs = "0"
    sum_rhs = "0"
    for k in range(D - 1, -1, -1):
        dot_rhs = f"u.x{k} * v.x{k} + ({dot_rhs})" if dot_rhs != "0" else f"u.x{k} * v.x{k} + 0"
        sum_rhs = f"u.x{k} + ({sum_rhs})" if sum_rhs != "0" else f"u.x{k} + 0"

    w_defs = [f"def w{i} : List Int := [" + ", ".join(str(x) for x in W[i]) + "]" for i in range(N)]
    u_defs = [
        f"def u{i} : ShiftedVec := ⟨" + ", ".join(str(x) for x in shifted[i]) + f", {sum(shifted[i])}, {norms[i]}⟩"
        for i in range(N)
    ]
    w_list = "[" + ", ".join(f"w{i}" for i in range(N)) + "]"
    u_list = "[" + ", ".join(f"u{i}" for i in range(N)) + "]"

    mode_banner = (
        "1-ULP TIGHT NEGATIVE SOUNDNESS GATE (MUST FAIL)"
        if neg
        else "POSITIVE KERNEL-CHECKED PURE-NAT CERTIFICATE"
    )
    bound_str = f"{cert_p / CERT_Q:.12f}"

    return f"""/-
  Machine-Checked Pure-Nat Shifted Spherical Code Certificate for S^{D - 1} (D = {D}, N = {N})
  {mode_banner}
  Exact Integer-Coordinate Witness: w_i = round(v_i * {scale}), shifted u_i = w_i + {scale} >= 0.
  Certified Exact Cosine Bound: max_{{i<j}} <w_i, w_j> / (||w_i|| ||w_j||) < {cert_p} / {CERT_Q} = {bound_str}
  Pinned spherical-codes.org {baseline_date} Envelope: {baseline_ceil12} / {CERT_Q} = {baseline_ceil12 / CERT_Q:.12f}
  ZERO Mathlib, ZERO sorryAx, ZERO native_decide, ZERO Classical.choice!
-/

set_option maxHeartbeats 32000000
set_option maxRecDepth 8192

def certScale : Nat := {scale}
def certDim : Nat := {D}
def dScaleSq : Nat := {D * scale * scale}
def certP : Nat := {p_use}
def certQ : Nat := {CERT_Q}
def certP2 : Nat := {p_use * p_use}
def certQ2 : Nat := {CERT_Q * CERT_Q}
def baselineCeil12 : Nat := {baseline_ceil12}

structure ShiftedVec where
{fields}
  coordSum : Nat
  normSq : Nat

{chr(10).join(w_defs)}

def witnessVecs : List (List Int) := {w_list}

{chr(10).join(u_defs)}

def witnessShifted : List ShiftedVec := {u_list}

def toListNat (u : ShiftedVec) : List Nat := {to_list_nat_expr}

def toListInt (u : ShiftedVec) : List Int :=
  (toListNat u).map (fun (x : Nat) => (x : Int) - (certScale : Int))

def dotListNat : List Nat → List Nat → Nat
  | a :: as, b :: bs => a * b + dotListNat as bs
  | _, _ => 0

def sumListNat : List Nat → Nat
  | [] => 0
  | a :: as => a + sumListNat as

def dotInt : List Int → List Int → Int
  | a :: as, b :: bs => a * b + dotInt as bs
  | _, _ => 0

@[inline] def dotNat (u v : ShiftedVec) : Nat :=
  {dot_rhs}

@[inline] def sumFields (u : ShiftedVec) : Nat :=
  {sum_rhs}

def checkVecValid (w : List Int) (u : ShiftedVec) : Bool :=
  decide (w = toListInt u) &&
  Nat.blt 0 u.normSq &&
  Nat.beq (sumFields u) u.coordSum &&
  decide (dotInt (toListInt u) (toListInt u) = (u.normSq : Int))

def checkAllValid : List (List Int) → List ShiftedVec → Bool
  | [], [] => true
  | w :: ws, u :: us => checkVecValid w u && checkAllValid ws us
  | _, _ => false

@[inline] def checkPairNat (u v : ShiftedVec) : Bool :=
  let lhs := dotNat u v + dScaleSq
  let rhs := certScale * (u.coordSum + v.coordSum)
  if Nat.ble lhs rhs then
    true
  else
    let d := lhs - rhs
    Nat.blt (certQ2 * (d * d)) (certP2 * (u.normSq * v.normSq))

def checkOneNatPair (u : ShiftedVec) : List ShiftedVec → Bool
  | [] => true
  | v :: vs => checkPairNat u v && checkOneNatPair u vs

def checkAllNatPairs : List ShiftedVec → Bool
  | [] => true
  | u :: us => checkOneNatPair u us && checkAllNatPairs us

theorem dotNat_eq_list (u v : ShiftedVec) :
    dotNat u v = dotListNat (toListNat u) (toListNat v) := rfl

theorem sumFields_eq_list (u : ShiftedVec) :
    sumFields u = sumListNat (toListNat u) := rfl

theorem toListNat_len (u : ShiftedVec) : (toListNat u).length = certDim := rfl

theorem int_add_add_add_comm (a b c d : Int) : (a + b) + (c + d) = (a + c) + (b + d) := by
  rw [Int.add_assoc, Int.add_left_comm b c d, ← Int.add_assoc]

theorem dotListInt_shift (s : Nat) : ∀ (xs ys : List Nat), xs.length = ys.length →
    dotInt (xs.map (fun (x : Nat) => (x : Int) - (s : Int))) (ys.map (fun (y : Nat) => (y : Int) - (s : Int)))
      + (s : Int) * ((sumListNat xs + sumListNat ys : Nat) : Int)
    = ((dotListNat xs ys + xs.length * (s * s) : Nat) : Int)
  | [], [], _ => by
      simp only [List.map_nil, dotInt, sumListNat, dotListNat, List.length_nil,
        Nat.zero_mul, Nat.add_zero, Int.natCast_zero, Int.mul_zero, Int.add_zero]
  | [], _ :: _, h => by cases h
  | _ :: _, [], h => by cases h
  | x :: xs, y :: ys, h => by
    have htl : xs.length = ys.length := Nat.succ.inj h
    have ih := dotListInt_shift s xs ys htl
    simp only [List.map_cons, dotInt, sumListNat, dotListNat, List.length_cons,
      Nat.add_mul, Nat.one_mul, Int.natCast_add, Int.natCast_mul] at ih ⊢
    have h1 : ((x : Int) - (s : Int)) * ((y : Int) - (s : Int))
        + (s : Int) * ((x : Int) + (y : Int))
        = (x : Int) * (y : Int) + (s : Int) * (s : Int) := by
      rw [Int.sub_mul, Int.mul_sub, Int.mul_sub, Int.mul_add, Int.mul_comm (x : Int) (s : Int)]
      simp only [Int.sub_eq_add_neg, Int.neg_add, Int.neg_neg]
      rw [Int.add_comm (-((s : Int) * (y : Int))) ((s : Int) * (s : Int))]
      rw [int_add_add_add_comm ((x : Int) * (y : Int)) (-((s : Int) * (x : Int))) ((s : Int) * (s : Int)) (-((s : Int) * (y : Int)))]
      rw [Int.add_assoc ((x : Int) * (y : Int) + (s : Int) * (s : Int))]
      rw [int_add_add_add_comm (-((s : Int) * (x : Int))) (-((s : Int) * (y : Int))) ((s : Int) * (x : Int)) ((s : Int) * (y : Int))]
      rw [Int.add_left_neg, Int.add_left_neg, Int.add_zero, Int.add_zero]
    have h2 : (s : Int) * ((x : Int) + (sumListNat xs : Int) + ((y : Int) + (sumListNat ys : Int)))
        = (s : Int) * ((x : Int) + (y : Int)) + (s : Int) * ((sumListNat xs : Int) + (sumListNat ys : Int)) := by
      rw [int_add_add_add_comm, Int.mul_add]
    rw [h2, int_add_add_add_comm, h1, ih, int_add_add_add_comm]
    rw [Int.add_comm ((s : Int) * (s : Int)) ((xs.length : Int) * ((s : Int) * (s : Int)))]

theorem checkVecValid_sound (w : List Int) (u : ShiftedVec) (h : checkVecValid w u = true) :
    w = toListInt u ∧ 0 < u.normSq ∧ sumFields u = u.coordSum ∧ dotInt (toListInt u) (toListInt u) = (u.normSq : Int) := by
  unfold checkVecValid at h
  simp only [Bool.and_eq_true] at h
  refine ⟨of_decide_eq_true h.1.1.1, ?_, Nat.eq_of_beq_eq_true h.1.2, of_decide_eq_true h.2⟩
  simpa [Nat.blt_eq] using h.1.1.2

theorem checkAllValid_sound : ∀ (ws : List (List Int)) (us : List ShiftedVec),
    checkAllValid ws us = true →
    ws.length = us.length ∧
    ∀ (i : Nat) (hi : i < ws.length) (hui : i < us.length), checkVecValid ws[i] us[i] = true
  | [], [], _ => ⟨rfl, fun _ hi _ => by simp at hi⟩
  | [], _ :: _, h => by simp [checkAllValid] at h
  | _ :: _, [], h => by simp [checkAllValid] at h
  | w :: ws, u :: us, h => by
    simp only [checkAllValid, Bool.and_eq_true] at h
    have ⟨hlen, hrest⟩ := checkAllValid_sound ws us h.2
    refine ⟨by simp [hlen], ?_⟩
    intro i hi hui
    cases i with
    | zero => exact h.1
    | succ k => exact hrest k (Nat.lt_of_succ_lt_succ hi) (Nat.lt_of_succ_lt_succ hui)

theorem checkOneNatPair_sound (u : ShiftedVec) : ∀ (us : List ShiftedVec),
    checkOneNatPair u us = true →
    ∀ (j : Nat) (hj : j < us.length), checkPairNat u us[j] = true
  | [], _, _, hj => by simp at hj
  | v :: rest, h, 0, _ => by
    simp only [checkOneNatPair, Bool.and_eq_true] at h
    exact h.1
  | v :: rest, h, j + 1, hj => by
    simp only [checkOneNatPair, Bool.and_eq_true] at h
    exact checkOneNatPair_sound u rest h.2 j (Nat.lt_of_succ_lt_succ hj)

theorem checkAllNatPairs_sound : ∀ (us : List ShiftedVec),
    checkAllNatPairs us = true →
    ∀ (i j : Nat) (hij : i < j) (hj : j < us.length), checkPairNat us[i] us[j] = true
  | [], _, _, _, _, hj => by simp at hj
  | u :: rest, h, 0, j + 1, _, hj => by
    simp only [checkAllNatPairs, Bool.and_eq_true] at h
    exact checkOneNatPair_sound u rest h.1 j (Nat.lt_of_succ_lt_succ hj)
  | u :: rest, h, i + 1, j + 1, hij, hj => by
    simp only [checkAllNatPairs, Bool.and_eq_true] at h
    exact checkAllNatPairs_sound rest h.2 i j (Nat.lt_of_succ_lt_succ hij) (Nat.lt_of_succ_lt_succ hj)

theorem nat_pair_sound (u v : ShiftedVec)
    (hSumU : sumFields u = u.coordSum) (hSumV : sumFields v = v.coordSum)
    (hPair : checkPairNat u v = true) :
    dotInt (toListInt u) (toListInt v) ≤ 0 ∨
      (certQ : Int) * (certQ : Int) * (dotInt (toListInt u) (toListInt v) * dotInt (toListInt u) (toListInt v))
      < (certP : Int) * (certP : Int) * ((u.normSq : Int) * (v.normSq : Int)) := by
  have hshift := dotListInt_shift certScale (toListNat u) (toListNat v) (by rw [toListNat_len, toListNat_len])
  rw [toListNat_len, ← dotNat_eq_list, ← sumFields_eq_list, ← sumFields_eq_list, hSumU, hSumV] at hshift
  have hd_eq : certDim * (certScale * certScale) = dScaleSq := rfl
  rw [hd_eq] at hshift
  have hdot : dotInt (toListInt u) (toListInt v)
      = ((dotNat u v + dScaleSq : Nat) : Int) - ((certScale * (u.coordSum + v.coordSum) : Nat) : Int) := by
    have hmul : ((certScale * (u.coordSum + v.coordSum) : Nat) : Int)
        = (certScale : Int) * ((u.coordSum + v.coordSum : Nat) : Int) := Int.natCast_mul _ _
    unfold toListInt
    rw [hmul, ← hshift, Int.add_sub_cancel]
  unfold checkPairNat at hPair
  cases hle : Nat.ble (dotNat u v + dScaleSq) (certScale * (u.coordSum + v.coordSum)) with
  | true =>
    left
    have hle_n : dotNat u v + dScaleSq ≤ certScale * (u.coordSum + v.coordSum) := Nat.le_of_ble_eq_true hle
    have hle_i : ((dotNat u v + dScaleSq : Nat) : Int) ≤ ((certScale * (u.coordSum + v.coordSum) : Nat) : Int) :=
      Int.ofNat_le.mpr hle_n
    rw [hdot, Int.sub_eq_add_neg, ← Int.add_right_neg ((certScale * (u.coordSum + v.coordSum) : Nat) : Int)]
    exact Int.add_le_add_right hle_i _
  | false =>
    right
    simp only [hle, Bool.false_eq_true, ↓reduceIte] at hPair
    have hlt_n : certQ2 * ((dotNat u v + dScaleSq - certScale * (u.coordSum + v.coordSum)) * (dotNat u v + dScaleSq - certScale * (u.coordSum + v.coordSum)))
        < certP2 * (u.normSq * v.normSq) := by
      simpa [Nat.blt_eq] using hPair
    have hgt_n : certScale * (u.coordSum + v.coordSum) < dotNat u v + dScaleSq :=
      Nat.lt_of_not_le (fun hle' => Bool.noConfusion (hle.symm.trans (Nat.ble_eq.mpr hle')))
    have hsub_i : (((dotNat u v + dScaleSq - certScale * (u.coordSum + v.coordSum)) : Nat) : Int)
        = dotInt (toListInt u) (toListInt v) := by
      rw [hdot, Int.ofNat_sub (Nat.le_of_lt hgt_n)]
    have hlt_i : ((certQ2 * ((dotNat u v + dScaleSq - certScale * (u.coordSum + v.coordSum)) * (dotNat u v + dScaleSq - certScale * (u.coordSum + v.coordSum))) : Nat) : Int)
        < ((certP2 * (u.normSq * v.normSq) : Nat) : Int) := Int.ofNat_lt.mpr hlt_n
    have hq2 : (certQ2 : Int) = (certQ : Int) * (certQ : Int) := rfl
    have hp2 : (certP2 : Int) = (certP : Int) * (certP : Int) := rfl
    simp only [Int.natCast_mul, hsub_i, hq2, hp2] at hlt_i
    exact hlt_i

theorem witness_count : witnessVecs.length = {N} := by decide

theorem witness_valid_all : checkAllValid witnessVecs witnessShifted = true := by decide

/-- Every witness vector matches its shifted Nat representation, has exact dimension {D},
    and has strictly positive squared norm. -/
theorem witness_all_nonzero :
    ∀ (i : Nat) (hi : i < witnessVecs.length),
      witnessVecs[i].length = certDim ∧ 0 < dotInt witnessVecs[i] witnessVecs[i] := by
  intro i hi
  have ⟨hlen, hall⟩ := checkAllValid_sound witnessVecs witnessShifted witness_valid_all
  have hui : i < witnessShifted.length := by rw [← hlen]; exact hi
  have ⟨hw, hpos, _, hnorm⟩ := checkVecValid_sound _ _ (hall i hi hui)
  have hw' : ∀ (h : i < witnessVecs.length), witnessVecs[i]'h = toListInt (witnessShifted[i]'hui) := fun _ => hw
  simp only [hw']
  rw [hnorm]
  refine ⟨?_, Int.ofNat_lt.mpr hpos⟩
  unfold toListInt
  rw [List.length_map, toListNat_len]

theorem witness_pairs_nat_ok : checkAllNatPairs witnessShifted = true := by decide

/-- Every distinct pair (i < j) of witness vectors satisfies either <w_i, w_j> <= 0 or
    certQ^2 * <w_i, w_j>^2 < certP^2 * ||w_i||^2 * ||w_j||^2. -/
theorem witness_pairwise_dot_bound :
    ∀ (i j : Nat) (hij : i < j) (hj : j < witnessVecs.length),
      dotInt witnessVecs[i] witnessVecs[j] ≤ 0 ∨
        (certQ : Int) * (certQ : Int) * (dotInt witnessVecs[i] witnessVecs[j] * dotInt witnessVecs[i] witnessVecs[j])
        < (certP : Int) * (certP : Int) * (dotInt witnessVecs[i] witnessVecs[i] * dotInt witnessVecs[j] witnessVecs[j]) := by
  intro i j hij hj
  have ⟨hlen, hall⟩ := checkAllValid_sound witnessVecs witnessShifted witness_valid_all
  have hi : i < witnessVecs.length := Nat.lt_trans hij hj
  have hui : i < witnessShifted.length := by rw [← hlen]; exact hi
  have huj : j < witnessShifted.length := by rw [← hlen]; exact hj
  have ⟨hwi, _, hsumi, hnormi⟩ := checkVecValid_sound _ _ (hall i hi hui)
  have ⟨hwj, _, hsumj, hnormj⟩ := checkVecValid_sound _ _ (hall j hj huj)
  have hp := checkAllNatPairs_sound witnessShifted witness_pairs_nat_ok i j hij huj
  have hres := nat_pair_sound (witnessShifted[i]'hui) (witnessShifted[j]'huj) hsumi hsumj hp
  have hwi' : ∀ (h : i < witnessVecs.length), witnessVecs[i]'h = toListInt (witnessShifted[i]'hui) := fun _ => hwi
  have hwj' : ∀ (h : j < witnessVecs.length), witnessVecs[j]'h = toListInt (witnessShifted[j]'huj) := fun _ => hwj
  simp only [hwi', hwj']
  rw [hnormi, hnormj]
  exact hres

/-- Strict 12-digit ceiling improvement over the pinned {baseline_date} spherical-codes.org envelope. -/
theorem bound_beats_baseline : certP < baselineCeil12 := by decide

#print axioms witness_count
#print axioms witness_all_nonzero
#print axioms witness_pairwise_dot_bound
#print axioms bound_beats_baseline
"""


def _generate_one(entry: dict) -> dict:
    D, N = int(entry["D"]), int(entry["N"])
    baseline_ceil12 = int(entry["env_ceil12_int"])
    baseline_date = str(entry.get("baseline_date", "2026-12-09"))
    code_p = ROOT / entry["file"]
    vecs_q = parse_code_fractions(code_p, D, N)
    scale, W, norms, cert_p = select_scale_and_cert_p(vecs_q, baseline_ceil12)

    lean_dir = ROOT / "lean"
    lean_dir.mkdir(parents=True, exist_ok=True)
    pos_p = lean_dir / f"SphericalCert_d{D}_N{N}.lean"
    neg_p = lean_dir / f"SphericalCert_d{D}_N{N}_Neg.lean"

    pos_src = render_spherical_lean(
        D, N, scale, W, norms, cert_p, baseline_ceil12, neg=False, baseline_date=baseline_date
    )
    neg_src = render_spherical_lean(
        D, N, scale, W, norms, cert_p, baseline_ceil12, neg=True, baseline_date=baseline_date
    )
    pos_p.write_text(pos_src, encoding="utf-8", newline="\n")
    neg_p.write_text(neg_src, encoding="utf-8", newline="\n")
    return {
        "D": D,
        "N": N,
        "scale": scale,
        "cert_p": cert_p,
        "cert_q": CERT_Q,
        "baseline_ceil12": baseline_ceil12,
        "pos": pos_p.name,
        "neg": neg_p.name,
    }


def main() -> int:
    ap = argparse.ArgumentParser(description="Generate standalone Init-only Lean 4.36.0 spherical code certificates.")
    ap.add_argument("--catalog", type=str, default="data/catalog_v1.1.0.json", help="Catalog JSON relative to repo root.")
    ap.add_argument("--filter", type=str, default=None, help="Optional comma-separated D-N pairs (e.g. 31-91,8-520).")
    ap.add_argument("--jobs", type=int, default=8, help="Parallel worker processes.")
    args = ap.parse_args()

    catalog = json.loads((ROOT / args.catalog).read_text(encoding="utf-8"))
    entries = catalog["kkt_upload_ready"]
    if args.filter:
        wanted = {tuple(int(x) for x in tok.split("-")) for tok in args.filter.split(",") if tok.strip()}
        entries = [e for e in entries if (int(e["D"]), int(e["N"])) in wanted]

    t0 = time.perf_counter()
    with ProcessPoolExecutor(max_workers=max(1, min(args.jobs, len(entries)))) as pool:
        results = list(pool.map(_generate_one, entries))
    for r in sorted(results, key=lambda x: (x["D"], x["N"])):
        print(
            f"[GEN] D={r['D']:2d} N={r['N']:3d} | scale=10^{len(str(r['scale'])) - 1:2d} | "
            f"certP={r['cert_p']} < env={r['baseline_ceil12']} | {r['pos']}"
        )
    print(f"Generated {len(results)} positive + {len(results)} negative Lean 4.36.0 certificates in {time.perf_counter() - t0:.2f}s.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
