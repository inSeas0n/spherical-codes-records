import Spec.FiberedLpSpec

/-!
# Machine-Checked Pure-`Init` Proofs: Exact-ℚ Fibered Sphere Packing LP Duality (`arXiv:2607.25254`)

Zero Mathlib, zero `Classical.choice`, zero `Quot.sound`, zero `sorryAx`, zero `native_decide`.
All public theorem statements depend exclusively on Tier-1 definitions in `Spec.FiberedLpSpec`
and Lean `Init` primitives (Palomar Kernel #6 `PASS_TRUSTED_CLOSURE`).

Flagship theorems (20 public theorems, all strictly `≤ {propext}`):
1.  `ratQ_le_refl` — Reflexivity of exact rational order.
2.  `ratQ_le_trans` — Transitivity of exact rational order.
3.  `ratQ_add_le_add` — Additive monotonicity of exact rational order.
4.  `ratQ_mul_nonneg` — Nonnegativity of products of nonnegative rationals.
5.  `ratQ_dot_eqv_transpose` — Exact algebraic Parseval/adjoint identity `⟨y, K x⟩ = ⟨Kᵀ y, x⟩`.
6.  `fibered_lp_duality_gap_identity` — Exact decomposition `P(x) - D(y, μ) = ∑_{r≥1} y_r f̂_r + ∑_{j≥1} (-x_j) μ_j`.
7.  `fibered_lp_weak_duality` — Weak duality `D(y, μ) ≤ P(x)` for arbitrary finite-grid `C`-constrained LPs.
8.  `fibered_lp_strong_duality_of_cs` — Complementary slackness implies strong duality `P(x) = D(y, μ)`.
9.  `fibered_lp_optimality_of_cs` — Complementary slackness implies simultaneous primal & dual optimality.
10. `fibered_lp_cs_of_zero_gap` — Zero duality gap implies pointwise complementary slackness (Prop. 2).
11. `fibered_lp_dual_monotone_C` — Inclusion functoriality `C₁ ⊆ C₂` preserves dual feasibility & bounds (Prop. 1).
12. `fibered_lp_dual_obj_nonneg` — Dual feasibility positivity monotonicity (`0 ≤ D(y, μ)` and `0 ≤ P(x)`).
13. `fibered_bw16_e8_dual_tight` — `BW_16 / E_8` exact fiber LP tightness `P = D = 1` (Theorem 8).
14. `fibered_bw16_e8_primal_lower_bound` — Every primal-feasible `BW_16 / E_8` kernel satisfies `1 ≤ P(x)` and every dual satisfies `D(y) ≤ 1`.
15. `fibered_a3_obstruction_gt_one` — Cohn-Rajagopal `D_5 / A_3` dual witness `D = 289801/288000 > 1` (Theorem 11).
16. `fibered_a3_no_primal_le_one` — No two-point primal LP witness on `a3ObstructionInst` achieves `P(x) ≤ 1`.
17. `fibered_nonvacuity_witness` — Zero-axiom (`[]`) constructive non-vacuity inhabitant for both tight & obstruction regimes.
18. `fibered_mutant_01_forbidden_support_disproved` — Mutant 1 disproof (dual support on `j ∉ C` breaks dual feasibility).
19. `fibered_mutant_02_neg_spectrum_disproved` — Mutant 2 disproof (negative Fourier mode breaks dual feasibility).
20. `fibered_mutant_03_pos_on_C_disproved` — Mutant 3 disproof (positive value on `C` breaks primal feasibility).
-/

namespace FiberedLpProofs

open Spec.FiberedLp

-- ============================================================================
-- Private Helpers (Quotient-Free Int/Nat/RatQ Algebra, strictly ≤ {propext})
-- ============================================================================

private theorem mulDenPred_succ (p q : Nat) : mulDenPred p q + 1 = (p + 1) * (q + 1) := by
  unfold mulDenPred
  rw [Nat.add_mul, Nat.mul_add, Nat.mul_one, Nat.one_mul, Nat.add_assoc]

private theorem denInt_pos (a : RatQ) : 0 < a.denInt :=
  Int.ofNat_lt.mpr (Nat.succ_pos a.denPred)

private theorem denInt_ne_zero (a : RatQ) : a.denInt ≠ 0 :=
  Int.ne_of_gt (denInt_pos a)

private theorem denInt_add (a b : RatQ) : (RatQ.add a b).denInt = a.denInt * b.denInt := by
  unfold RatQ.denInt RatQ.den RatQ.add
  rw [mulDenPred_succ, Int.natCast_mul]

private theorem denInt_mul (a b : RatQ) : (RatQ.mul a b).denInt = a.denInt * b.denInt := by
  unfold RatQ.denInt RatQ.den RatQ.mul
  rw [mulDenPred_succ, Int.natCast_mul]

private theorem denInt_neg (a : RatQ) : (RatQ.neg a).denInt = a.denInt := rfl

private theorem denInt_zero : RatQ.zero.denInt = 1 := rfl

private theorem denInt_one : RatQ.one.denInt = 1 := rfl

private theorem int_mul_le_mul_right_pos {x y c : Int} (h : x ≤ y) (hc : 0 < c) :
    x * c ≤ y * c :=
  Int.mul_le_mul_of_nonneg_right h (Int.le_of_lt hc)

private theorem int_le_of_mul_le_mul_right_pos {x y c : Int} (hc : 0 < c) (h : x * c ≤ y * c) :
    x ≤ y := by
  if hle : x ≤ y then
    exact hle
  else
    have hgt : y < x := Int.not_le.mp hle
    have hlt : y * c < x * c := Int.mul_lt_mul_of_pos_right hgt hc
    exact False.elim (Int.not_lt.mpr h hlt)

private theorem int_lt_of_mul_lt_mul_right_pos {x y c : Int} (hc : 0 < c) (h : x * c < y * c) :
    x < y := by
  if hlt : x < y then
    exact hlt
  else
    have hge : y ≤ x := Int.not_lt.mp hlt
    have hle : y * c ≤ x * c := int_mul_le_mul_right_pos hge hc
    exact False.elim (Int.not_lt.mpr hle h)

private theorem ratQ_eqv_refl (a : RatQ) : RatQ.eqv a a := rfl

private theorem ratQ_eqv_symm {a b : RatQ} (h : RatQ.eqv a b) : RatQ.eqv b a := h.symm

private theorem ratQ_eqv_trans {a b c : RatQ} (hab : RatQ.eqv a b) (hbc : RatQ.eqv b c) :
    RatQ.eqv a c := by
  unfold RatQ.eqv at hab hbc ⊢
  have h1 : a.num * c.denInt * b.denInt = c.num * a.denInt * b.denInt := by
    calc a.num * c.denInt * b.denInt
        = (a.num * b.denInt) * c.denInt := by
            rw [Int.mul_assoc, Int.mul_comm c.denInt b.denInt, ← Int.mul_assoc]
      _ = (b.num * a.denInt) * c.denInt := by rw [hab]
      _ = (b.num * c.denInt) * a.denInt := by
            rw [Int.mul_assoc, Int.mul_comm a.denInt c.denInt, ← Int.mul_assoc]
      _ = (c.num * b.denInt) * a.denInt := by rw [hbc]
      _ = c.num * a.denInt * b.denInt := by
            rw [Int.mul_assoc, Int.mul_comm b.denInt a.denInt, ← Int.mul_assoc]
  exact Int.eq_of_mul_eq_mul_right (denInt_ne_zero b) h1

private theorem ratQ_le_of_eqv {a b : RatQ} (h : RatQ.eqv a b) : RatQ.le a b := by
  unfold RatQ.le
  rw [h]
  exact Int.le_refl _

private theorem ratQ_eqv_of_le_antisymm {a b : RatQ} (h1 : RatQ.le a b) (h2 : RatQ.le b a) :
    RatQ.eqv a b :=
  Int.le_antisymm h1 h2

private theorem ratQ_le_of_lt {a b : RatQ} (h : RatQ.lt a b) : RatQ.le a b :=
  Int.le_of_lt h

private theorem ratQ_not_le_of_lt {a b : RatQ} (h : RatQ.lt a b) : ¬ RatQ.le b a :=
  Int.not_le.mpr h

private theorem ratQ_lt_of_lt_of_le {a b c : RatQ} (hab : RatQ.lt a b) (hbc : RatQ.le b c) :
    RatQ.lt a c := by
  unfold RatQ.lt at hab ⊢
  unfold RatQ.le at hbc
  have h1 : a.num * b.denInt * c.denInt < b.num * a.denInt * c.denInt :=
    Int.mul_lt_mul_of_pos_right hab (denInt_pos c)
  have h2 : b.num * c.denInt * a.denInt ≤ c.num * b.denInt * a.denInt :=
    int_mul_le_mul_right_pos hbc (denInt_pos a)
  have hmid : b.num * a.denInt * c.denInt = b.num * c.denInt * a.denInt := by
    rw [Int.mul_assoc, Int.mul_comm a.denInt c.denInt, ← Int.mul_assoc]
  have hcomb : a.num * b.denInt * c.denInt < c.num * b.denInt * a.denInt :=
    Int.lt_of_lt_of_le (hmid ▸ h1) h2
  have hlhs : a.num * b.denInt * c.denInt = a.num * c.denInt * b.denInt := by
    rw [Int.mul_assoc, Int.mul_comm b.denInt c.denInt, ← Int.mul_assoc]
  have hrhs : c.num * b.denInt * a.denInt = c.num * a.denInt * b.denInt := by
    rw [Int.mul_assoc, Int.mul_comm b.denInt a.denInt, ← Int.mul_assoc]
  rw [hlhs, hrhs] at hcomb
  exact int_lt_of_mul_lt_mul_right_pos (denInt_pos b) hcomb

private theorem ratQ_add_comm (a b : RatQ) : RatQ.eqv (RatQ.add a b) (RatQ.add b a) := by
  unfold RatQ.eqv
  rw [denInt_add, denInt_add]
  unfold RatQ.add
  dsimp only
  rw [Int.add_comm (a.num * b.denInt) (b.num * a.denInt), Int.mul_comm b.denInt a.denInt]

private theorem ratQ_add_assoc (a b c : RatQ) :
    RatQ.eqv (RatQ.add (RatQ.add a b) c) (RatQ.add a (RatQ.add b c)) := by
  unfold RatQ.eqv
  rw [denInt_add, denInt_add, denInt_add, denInt_add]
  have hden : a.denInt * b.denInt * c.denInt = a.denInt * (b.denInt * c.denInt) :=
    Int.mul_assoc _ _ _
  unfold RatQ.add
  dsimp only
  have h1 : (a.num * b.denInt + b.num * a.denInt) * c.denInt + c.num * (a.denInt * b.denInt)
      = a.num * (b.denInt * c.denInt) + (b.num * c.denInt + c.num * b.denInt) * a.denInt := by
    rw [Int.add_mul, Int.add_mul]
    have t1 : a.num * b.denInt * c.denInt = a.num * (b.denInt * c.denInt) := Int.mul_assoc _ _ _
    have t2 : b.num * a.denInt * c.denInt = b.num * c.denInt * a.denInt := by
      rw [Int.mul_assoc, Int.mul_comm a.denInt c.denInt, ← Int.mul_assoc]
    have t3 : c.num * (a.denInt * b.denInt) = c.num * b.denInt * a.denInt := by
      rw [Int.mul_comm a.denInt b.denInt, ← Int.mul_assoc]
    rw [t1, t2, t3, Int.add_assoc]
  -- Wait: inside RatQ.add (RatQ.add a b) c, (RatQ.add a b).denInt appears!
  have hda : (RatQ.add a b).denInt = a.denInt * b.denInt := denInt_add a b
  have hdb : (RatQ.add b c).denInt = b.denInt * c.denInt := denInt_add b c
  change ((a.num * b.denInt + b.num * a.denInt) * c.denInt + c.num * (RatQ.add a b).denInt) *
      (a.denInt * (b.denInt * c.denInt)) =
    (a.num * (RatQ.add b c).denInt + (b.num * c.denInt + c.num * b.denInt) * a.denInt) *
      (a.denInt * b.denInt * c.denInt)
  rw [hda, hdb, h1, hden]

private theorem ratQ_add_zero (a : RatQ) : RatQ.eqv (RatQ.add a RatQ.zero) a := by
  unfold RatQ.eqv
  rw [denInt_add]
  change (a.num * 1 + 0 * a.denInt) * a.denInt = a.num * (a.denInt * 1)
  rw [Int.mul_one, Int.zero_mul, Int.add_zero, Int.mul_one]

private theorem ratQ_zero_add (a : RatQ) : RatQ.eqv (RatQ.add RatQ.zero a) a :=
  ratQ_eqv_trans (ratQ_add_comm RatQ.zero a) (ratQ_add_zero a)

private theorem ratQ_add_neg (a : RatQ) : RatQ.eqv (RatQ.add a (RatQ.neg a)) RatQ.zero := by
  unfold RatQ.eqv
  rw [denInt_add, denInt_zero]
  change (a.num * a.denInt + (-a.num) * a.denInt) * 1 = 0 * (a.denInt * a.denInt)
  rw [Int.neg_mul, Int.add_right_neg, Int.zero_mul, Int.zero_mul]

private theorem ratQ_add_congr {a1 a2 b1 b2 : RatQ}
    (ha : RatQ.eqv a1 a2) (hb : RatQ.eqv b1 b2) :
    RatQ.eqv (RatQ.add a1 b1) (RatQ.add a2 b2) := by
  unfold RatQ.eqv at ha hb ⊢
  rw [denInt_add, denInt_add]
  unfold RatQ.add
  dsimp only
  rw [Int.add_mul, Int.add_mul]
  have t1 : a1.num * b1.denInt * (a2.denInt * b2.denInt)
      = a2.num * b2.denInt * (a1.denInt * b1.denInt) := by
    calc a1.num * b1.denInt * (a2.denInt * b2.denInt)
        = (a1.num * a2.denInt) * (b1.denInt * b2.denInt) := by
            rw [Int.mul_assoc, Int.mul_left_comm b1.denInt a2.denInt b2.denInt, ← Int.mul_assoc]
      _ = (a2.num * a1.denInt) * (b1.denInt * b2.denInt) := by rw [ha]
      _ = a2.num * b2.denInt * (a1.denInt * b1.denInt) := by
            rw [Int.mul_assoc, Int.mul_comm b1.denInt b2.denInt,
                Int.mul_left_comm a1.denInt b2.denInt b1.denInt, ← Int.mul_assoc]
  have t2 : b1.num * a1.denInt * (a2.denInt * b2.denInt)
      = b2.num * a2.denInt * (a1.denInt * b1.denInt) := by
    calc b1.num * a1.denInt * (a2.denInt * b2.denInt)
        = (b1.num * b2.denInt) * (a1.denInt * a2.denInt) := by
            rw [Int.mul_assoc, Int.mul_comm a2.denInt b2.denInt,
                Int.mul_left_comm a1.denInt b2.denInt a2.denInt, ← Int.mul_assoc]
      _ = (b2.num * b1.denInt) * (a1.denInt * a2.denInt) := by rw [hb]
      _ = b2.num * a2.denInt * (a1.denInt * b1.denInt) := by
            rw [Int.mul_assoc, Int.mul_comm a1.denInt a2.denInt,
                Int.mul_left_comm b1.denInt a2.denInt a1.denInt, ← Int.mul_assoc,
                Int.mul_comm b1.denInt a1.denInt]
  rw [t1, t2]

private theorem ratQ_neg_congr {a b : RatQ} (h : RatQ.eqv a b) :
    RatQ.eqv (RatQ.neg a) (RatQ.neg b) := by
  unfold RatQ.eqv at h ⊢
  change (-a.num) * b.denInt = (-b.num) * a.denInt
  rw [Int.neg_mul, Int.neg_mul, h]

private theorem ratQ_mul_comm (a b : RatQ) : RatQ.eqv (RatQ.mul a b) (RatQ.mul b a) := by
  unfold RatQ.eqv
  rw [denInt_mul, denInt_mul]
  change (a.num * b.num) * (b.denInt * a.denInt) = (b.num * a.num) * (a.denInt * b.denInt)
  rw [Int.mul_comm a.num b.num, Int.mul_comm b.denInt a.denInt]

private theorem ratQ_mul_one (a : RatQ) : RatQ.eqv (RatQ.mul a RatQ.one) a := by
  unfold RatQ.eqv
  rw [denInt_mul, denInt_one]
  change (a.num * 1) * a.denInt = a.num * (a.denInt * 1)
  rw [Int.mul_one, Int.mul_one]

private theorem ratQ_one_mul (a : RatQ) : RatQ.eqv (RatQ.mul RatQ.one a) a :=
  ratQ_eqv_trans (ratQ_mul_comm RatQ.one a) (ratQ_mul_one a)

private theorem ratQ_mul_zero (a : RatQ) : RatQ.eqv (RatQ.mul a RatQ.zero) RatQ.zero := by
  unfold RatQ.eqv
  rw [denInt_mul, denInt_zero]
  change (a.num * 0) * 1 = 0 * (a.denInt * 1)
  rw [Int.mul_zero, Int.zero_mul, Int.zero_mul]

private theorem ratQ_zero_mul (a : RatQ) : RatQ.eqv (RatQ.mul RatQ.zero a) RatQ.zero :=
  ratQ_eqv_trans (ratQ_mul_comm RatQ.zero a) (ratQ_mul_zero a)

private theorem ratQ_mul_congr {a1 a2 b1 b2 : RatQ}
    (ha : RatQ.eqv a1 a2) (hb : RatQ.eqv b1 b2) :
    RatQ.eqv (RatQ.mul a1 b1) (RatQ.mul a2 b2) := by
  unfold RatQ.eqv at ha hb ⊢
  rw [denInt_mul, denInt_mul]
  change (a1.num * b1.num) * (a2.denInt * b2.denInt)
      = (a2.num * b2.num) * (a1.denInt * b1.denInt)
  calc (a1.num * b1.num) * (a2.denInt * b2.denInt)
      = (a1.num * a2.denInt) * (b1.num * b2.denInt) := by
          rw [Int.mul_assoc, Int.mul_left_comm b1.num a2.denInt b2.denInt, ← Int.mul_assoc]
    _ = (a2.num * a1.denInt) * (b2.num * b1.denInt) := by rw [ha, hb]
    _ = (a2.num * b2.num) * (a1.denInt * b1.denInt) := by
          rw [Int.mul_assoc, Int.mul_left_comm a1.denInt b2.num b1.denInt, ← Int.mul_assoc]

private theorem ratQ_mul_assoc (a b c : RatQ) :
    RatQ.eqv (RatQ.mul (RatQ.mul a b) c) (RatQ.mul a (RatQ.mul b c)) := by
  unfold RatQ.eqv
  rw [denInt_mul, denInt_mul, denInt_mul, denInt_mul]
  change ((a.num * b.num) * c.num) * (a.denInt * (b.denInt * c.denInt))
      = (a.num * (b.num * c.num)) * ((a.denInt * b.denInt) * c.denInt)
  rw [Int.mul_assoc a.num b.num c.num, Int.mul_assoc a.denInt b.denInt c.denInt]

private theorem ratQ_mul_add (a b c : RatQ) :
    RatQ.eqv (RatQ.mul a (RatQ.add b c)) (RatQ.add (RatQ.mul a b) (RatQ.mul a c)) := by
  unfold RatQ.eqv
  rw [denInt_mul, denInt_add, denInt_add, denInt_mul, denInt_mul]
  have h1 : (RatQ.mul a b).denInt = a.denInt * b.denInt := denInt_mul a b
  have h2 : (RatQ.mul a c).denInt = a.denInt * c.denInt := denInt_mul a c
  change (a.num * (b.num * c.denInt + c.num * b.denInt)) * (a.denInt * b.denInt * (a.denInt * c.denInt))
      = (a.num * b.num * (RatQ.mul a c).denInt + a.num * c.num * (RatQ.mul a b).denInt) *
        (a.denInt * (b.denInt * c.denInt))
  rw [h1, h2, Int.mul_add, Int.add_mul, Int.add_mul]
  have p1 : a.num * (b.num * c.denInt) * (a.denInt * b.denInt * (a.denInt * c.denInt))
      = a.num * b.num * (a.denInt * c.denInt) * (a.denInt * (b.denInt * c.denInt)) := by
    simp only [Int.mul_assoc]
    rw [Int.mul_left_comm c.denInt a.denInt, Int.mul_left_comm a.denInt b.denInt]
  have p2 : a.num * (c.num * b.denInt) * (a.denInt * b.denInt * (a.denInt * c.denInt))
      = a.num * c.num * (a.denInt * b.denInt) * (a.denInt * (b.denInt * c.denInt)) := by
    simp only [Int.mul_assoc]
    rw [Int.mul_left_comm b.denInt a.denInt, Int.mul_left_comm b.denInt b.denInt,
        Int.mul_left_comm b.denInt a.denInt]
  rw [p1, p2]

private theorem ratQ_add_mul (a b c : RatQ) :
    RatQ.eqv (RatQ.mul (RatQ.add a b) c) (RatQ.add (RatQ.mul a c) (RatQ.mul b c)) := by
  apply ratQ_eqv_trans (ratQ_mul_comm (RatQ.add a b) c)
  apply ratQ_eqv_trans (ratQ_mul_add c a b)
  exact ratQ_add_congr (ratQ_mul_comm c a) (ratQ_mul_comm c b)

private theorem ratQ_neg_mul (a b : RatQ) :
    RatQ.eqv (RatQ.mul (RatQ.neg a) b) (RatQ.neg (RatQ.mul a b)) := by
  unfold RatQ.eqv
  rw [denInt_mul, denInt_neg, denInt_mul, denInt_neg]
  change ((-a.num) * b.num) * (a.denInt * b.denInt) = (-(a.num * b.num)) * (a.denInt * b.denInt)
  rw [Int.neg_mul]

private theorem ratQ_neg_add (a b : RatQ) :
    RatQ.eqv (RatQ.neg (RatQ.add a b)) (RatQ.add (RatQ.neg a) (RatQ.neg b)) := by
  unfold RatQ.eqv
  rw [denInt_neg, denInt_add, denInt_add, denInt_neg, denInt_neg]
  change (-(a.num * b.denInt + b.num * a.denInt)) * (a.denInt * b.denInt)
      = ((-a.num) * b.denInt + (-b.num) * a.denInt) * (a.denInt * b.denInt)
  rw [Int.neg_add, Int.neg_mul, Int.neg_mul]

private theorem ratQ_neg_zero : RatQ.eqv (RatQ.neg RatQ.zero) RatQ.zero := by
  decide

private theorem ratQ_eqv_zero_iff_num (a : RatQ) : RatQ.eqv a RatQ.zero ↔ a.num = 0 := by
  unfold RatQ.eqv
  rw [denInt_zero]
  change a.num * 1 = 0 * a.denInt ↔ a.num = 0
  rw [Int.mul_one, Int.zero_mul]

private theorem ratQ_zero_le_iff_num (a : RatQ) : RatQ.le RatQ.zero a ↔ 0 ≤ a.num := by
  unfold RatQ.le
  rw [denInt_zero]
  change 0 * a.denInt ≤ a.num * 1 ↔ 0 ≤ a.num
  rw [Int.zero_mul, Int.mul_one]

private theorem ratQ_le_zero_iff_num (a : RatQ) : RatQ.le a RatQ.zero ↔ a.num ≤ 0 := by
  unfold RatQ.le
  rw [denInt_zero]
  change a.num * 1 ≤ 0 * a.denInt ↔ a.num ≤ 0
  rw [Int.mul_one, Int.zero_mul]

private theorem ratQ_zero_le_neg {a : RatQ} (h : RatQ.le a RatQ.zero) :
    RatQ.le RatQ.zero (RatQ.neg a) := by
  rw [ratQ_zero_le_iff_num]
  rw [ratQ_le_zero_iff_num] at h
  change 0 ≤ -a.num
  have h1 := Int.add_le_add_right h (-a.num)
  rw [Int.add_right_neg, Int.zero_add] at h1
  exact h1

private theorem ratQ_eqv_zero_of_neg_eqv_zero {a : RatQ} (h : RatQ.eqv (RatQ.neg a) RatQ.zero) :
    RatQ.eqv a RatQ.zero := by
  rw [ratQ_eqv_zero_iff_num] at h ⊢
  change -a.num = 0 at h
  rw [← Int.neg_neg a.num, h]
  rfl

private theorem ratQ_le_iff_zero_le_sub (a b : RatQ) :
    RatQ.le a b ↔ RatQ.le RatQ.zero (RatQ.sub b a) := by
  rw [ratQ_zero_le_iff_num]
  unfold RatQ.le RatQ.sub RatQ.add RatQ.neg
  dsimp only
  change a.num * b.denInt ≤ b.num * a.denInt ↔ 0 ≤ b.num * a.denInt + (-a.num) * b.denInt
  rw [Int.neg_mul]
  constructor
  · intro h
    have h1 := Int.add_le_add_right h (-(a.num * b.denInt))
    rw [Int.add_right_neg] at h1
    exact h1
  · intro h
    have h1 := Int.add_le_add_right h (a.num * b.denInt)
    rw [Int.zero_add, Int.add_assoc, Int.add_left_neg, Int.add_zero] at h1
    exact h1

private theorem ratQ_eqv_iff_sub_eqv_zero (a b : RatQ) :
    RatQ.eqv a b ↔ RatQ.eqv (RatQ.sub b a) RatQ.zero := by
  rw [ratQ_eqv_zero_iff_num]
  unfold RatQ.eqv RatQ.sub RatQ.add RatQ.neg
  dsimp only
  change a.num * b.denInt = b.num * a.denInt ↔ b.num * a.denInt + (-a.num) * b.denInt = 0
  rw [Int.neg_mul]
  constructor
  · intro h
    rw [h, Int.add_right_neg]
  · intro h
    have h1 := congrArg (fun z => z + a.num * b.denInt) h
    rw [Int.add_assoc, Int.add_left_neg, Int.add_zero, Int.zero_add] at h1
    exact h1.symm

private theorem ratQ_eqv_add_cancel {a b c d : RatQ}
    (h : RatQ.eqv (RatQ.add a b) (RatQ.add c d)) :
    RatQ.eqv (RatQ.sub c a) (RatQ.add b (RatQ.neg d)) := by
  have h1 : RatQ.eqv (RatQ.add (RatQ.add a b) (RatQ.add (RatQ.neg a) (RatQ.neg d)))
                     (RatQ.add (RatQ.add c d) (RatQ.add (RatQ.neg a) (RatQ.neg d))) :=
    ratQ_add_congr h (ratQ_eqv_refl _)
  have hlhs : RatQ.eqv (RatQ.add (RatQ.add a b) (RatQ.add (RatQ.neg a) (RatQ.neg d)))
                       (RatQ.add b (RatQ.neg d)) := by
    apply ratQ_eqv_trans (ratQ_add_assoc a b _)
    apply ratQ_eqv_trans (ratQ_add_congr (ratQ_eqv_refl a) (ratQ_add_comm b _))
    apply ratQ_eqv_trans (ratQ_eqv_symm (ratQ_add_assoc a (RatQ.add (RatQ.neg a) (RatQ.neg d)) b))
    apply ratQ_eqv_trans (ratQ_add_congr (ratQ_eqv_symm (ratQ_add_assoc a (RatQ.neg a) (RatQ.neg d))) (ratQ_eqv_refl b))
    apply ratQ_eqv_trans (ratQ_add_congr (ratQ_add_congr (ratQ_add_neg a) (ratQ_eqv_refl _)) (ratQ_eqv_refl b))
    apply ratQ_eqv_trans (ratQ_add_congr (ratQ_zero_add _) (ratQ_eqv_refl b))
    exact ratQ_add_comm (RatQ.neg d) b
  have hrhs : RatQ.eqv (RatQ.add (RatQ.add c d) (RatQ.add (RatQ.neg a) (RatQ.neg d)))
                       (RatQ.sub c a) := by
    apply ratQ_eqv_trans (ratQ_add_assoc c d _)
    apply ratQ_eqv_trans (ratQ_add_congr (ratQ_eqv_refl c) (ratQ_add_congr (ratQ_eqv_refl d) (ratQ_add_comm (RatQ.neg a) (RatQ.neg d))))
    apply ratQ_eqv_trans (ratQ_add_congr (ratQ_eqv_refl c) (ratQ_eqv_symm (ratQ_add_assoc d (RatQ.neg d) (RatQ.neg a))))
    apply ratQ_eqv_trans (ratQ_add_congr (ratQ_eqv_refl c) (ratQ_add_congr (ratQ_add_neg d) (ratQ_eqv_refl _)))
    exact ratQ_add_congr (ratQ_eqv_refl c) (ratQ_zero_add _)
  exact ratQ_eqv_trans (ratQ_eqv_symm hrhs) (ratQ_eqv_trans (ratQ_eqv_symm h1) hlhs)

-- Finite sum algebra over `sumRangeQ` and `sumTailQ`

private theorem sumRangeQ_congr (n : Nat) (f g : Nat → RatQ)
    (h : ∀ k, k < n → RatQ.eqv (f k) (g k)) :
    RatQ.eqv (sumRangeQ n f) (sumRangeQ n g) := by
  induction n with
  | zero => exact ratQ_eqv_refl _
  | succ m ih =>
    unfold sumRangeQ
    exact ratQ_add_congr
      (ih (fun k hk => h k (Nat.lt_succ_of_lt hk)))
      (h m (Nat.lt_succ_self m))

private theorem sumRangeQ_zero (n : Nat) (f : Nat → RatQ)
    (h : ∀ k, k < n → RatQ.eqv (f k) RatQ.zero) :
    RatQ.eqv (sumRangeQ n f) RatQ.zero := by
  induction n with
  | zero => exact ratQ_eqv_refl _
  | succ m ih =>
    unfold sumRangeQ
    have h1 := ih (fun k hk => h k (Nat.lt_succ_of_lt hk))
    have h2 := h m (Nat.lt_succ_self m)
    exact ratQ_eqv_trans (ratQ_add_congr h1 h2) (ratQ_add_zero RatQ.zero)

private theorem sumRangeQ_add (n : Nat) (f g : Nat → RatQ) :
    RatQ.eqv (sumRangeQ n (fun k => RatQ.add (f k) (g k)))
             (RatQ.add (sumRangeQ n f) (sumRangeQ n g)) := by
  induction n with
  | zero => exact ratQ_eqv_symm (ratQ_add_zero RatQ.zero)
  | succ m ih =>
    unfold sumRangeQ
    apply ratQ_eqv_trans (ratQ_add_congr ih (ratQ_eqv_refl _))
    -- ((Sf + Sg) + (fm + gm)) = ((Sf + fm) + (Sg + gm))
    apply ratQ_eqv_trans (ratQ_add_assoc (sumRangeQ m f) (sumRangeQ m g) _)
    apply ratQ_eqv_trans (ratQ_add_congr (ratQ_eqv_refl _) (ratQ_eqv_symm (ratQ_add_assoc (sumRangeQ m g) (f m) (g m))))
    apply ratQ_eqv_trans (ratQ_add_congr (ratQ_eqv_refl _) (ratQ_add_congr (ratQ_add_comm (sumRangeQ m g) (f m)) (ratQ_eqv_refl _)))
    apply ratQ_eqv_trans (ratQ_add_congr (ratQ_eqv_refl _) (ratQ_add_assoc (f m) (sumRangeQ m g) (g m)))
    exact ratQ_eqv_symm (ratQ_add_assoc (sumRangeQ m f) (f m) _)

private theorem sumRangeQ_mul_left (n : Nat) (c : RatQ) (f : Nat → RatQ) :
    RatQ.eqv (RatQ.mul c (sumRangeQ n f)) (sumRangeQ n (fun k => RatQ.mul c (f k))) := by
  induction n with
  | zero => exact ratQ_mul_zero c
  | succ m ih =>
    unfold sumRangeQ
    apply ratQ_eqv_trans (ratQ_mul_add c (sumRangeQ m f) (f m))
    exact ratQ_add_congr ih (ratQ_eqv_refl _)

private theorem sumRangeQ_mul_right (n : Nat) (f : Nat → RatQ) (c : RatQ) :
    RatQ.eqv (RatQ.mul (sumRangeQ n f) c) (sumRangeQ n (fun k => RatQ.mul (f k) c)) := by
  apply ratQ_eqv_trans (ratQ_mul_comm _ c)
  apply ratQ_eqv_trans (sumRangeQ_mul_left n c f)
  exact sumRangeQ_congr n _ _ (fun k _ => ratQ_mul_comm c (f k))

private theorem sumRangeQ_neg (n : Nat) (f : Nat → RatQ) :
    RatQ.eqv (RatQ.neg (sumRangeQ n f)) (sumRangeQ n (fun k => RatQ.neg (f k))) := by
  induction n with
  | zero => exact ratQ_neg_zero
  | succ m ih =>
    unfold sumRangeQ
    apply ratQ_eqv_trans (ratQ_neg_add (sumRangeQ m f) (f m))
    exact ratQ_add_congr ih (ratQ_eqv_refl _)

private theorem sumRangeQ_swap (m n : Nat) (f : Nat → Nat → RatQ) :
    RatQ.eqv
      (sumRangeQ m (fun r => sumRangeQ n (fun j => f r j)))
      (sumRangeQ n (fun j => sumRangeQ m (fun r => f r j))) := by
  induction m with
  | zero =>
    change RatQ.eqv RatQ.zero (sumRangeQ n (fun _ => RatQ.zero))
    exact ratQ_eqv_symm (sumRangeQ_zero n (fun _ => RatQ.zero) (fun _ _ => ratQ_eqv_refl _))
  | succ k ih =>
    change RatQ.eqv
      (RatQ.add (sumRangeQ k (fun r => sumRangeQ n (fun j => f r j))) (sumRangeQ n (fun j => f k j)))
      (sumRangeQ n (fun j => RatQ.add (sumRangeQ k (fun r => f r j)) (f k j)))
    apply ratQ_eqv_trans (ratQ_add_congr ih (ratQ_eqv_refl _))
    exact ratQ_eqv_symm (sumRangeQ_add n (fun j => sumRangeQ k (fun r => f r j)) (fun j => f k j))

private theorem sumRangeQ_split_head (m : Nat) (f : Nat → RatQ) :
    RatQ.eqv (sumRangeQ (m + 1) f) (RatQ.add (f 0) (sumTailQ (m + 1) f)) := by
  induction m with
  | zero =>
    unfold sumRangeQ sumTailQ
    exact ratQ_eqv_trans (ratQ_zero_add (f 0)) (ratQ_eqv_symm (ratQ_add_zero (f 0)))
  | succ k ih =>
    unfold sumTailQ at ih ⊢
    change RatQ.eqv (RatQ.add (sumRangeQ (k + 1) f) (f (k + 1)))
                    (RatQ.add (f 0) (RatQ.add (sumRangeQ k (fun i => f (i + 1))) (f (k + 1))))
    apply ratQ_eqv_trans (ratQ_add_congr ih (ratQ_eqv_refl _))
    exact ratQ_add_assoc (f 0) _ _

private theorem sumRangeQ_nonneg (n : Nat) (f : Nat → RatQ)
    (h : ∀ k, k < n → RatQ.le RatQ.zero (f k)) :
    RatQ.le RatQ.zero (sumRangeQ n f) := by
  induction n with
  | zero => exact Int.le_refl _
  | succ m ih =>
    unfold sumRangeQ
    have h1 := ih (fun k hk => h k (Nat.lt_succ_of_lt hk))
    have h2 := h m (Nat.lt_succ_self m)
    rw [ratQ_zero_le_iff_num] at h1 h2 ⊢
    unfold RatQ.add
    dsimp only
    have hp1 : 0 ≤ (sumRangeQ m f).num * (f m).denInt :=
      Int.mul_nonneg h1 (Int.le_of_lt (denInt_pos (f m)))
    have hp2 : 0 ≤ (f m).num * (sumRangeQ m f).denInt :=
      Int.mul_nonneg h2 (Int.le_of_lt (denInt_pos (sumRangeQ m f)))
    exact Int.add_nonneg hp1 hp2

private theorem ratQ_add_eqv_zero_of_nonneg {a b : RatQ}
    (ha : RatQ.le RatQ.zero a) (hb : RatQ.le RatQ.zero b)
    (hsum : RatQ.eqv (RatQ.add a b) RatQ.zero) :
    RatQ.eqv a RatQ.zero ∧ RatQ.eqv b RatQ.zero := by
  rw [ratQ_zero_le_iff_num] at ha hb
  rw [ratQ_eqv_zero_iff_num] at hsum
  rw [ratQ_eqv_zero_iff_num, ratQ_eqv_zero_iff_num]
  unfold RatQ.add at hsum
  dsimp only at hsum
  have p1 : 0 ≤ a.num * b.denInt := Int.mul_nonneg ha (Int.le_of_lt (denInt_pos b))
  have p2 : 0 ≤ b.num * a.denInt := Int.mul_nonneg hb (Int.le_of_lt (denInt_pos a))
  have h1le : a.num * b.denInt ≤ 0 := by
    have t := Int.add_le_add_left p2 (a.num * b.denInt)
    rw [Int.add_zero, hsum] at t
    exact t
  have h2le : b.num * a.denInt ≤ 0 := by
    have t := Int.add_le_add_right p1 (b.num * a.denInt)
    rw [Int.zero_add, hsum] at t
    exact t
  have hz1 : a.num * b.denInt = 0 := Int.le_antisymm h1le p1
  have hz2 : b.num * a.denInt = 0 := Int.le_antisymm h2le p2
  have ha0 : a.num = 0 := by
    have hmul : a.num * b.denInt = 0 * b.denInt := by rw [hz1, Int.zero_mul]
    exact Int.eq_of_mul_eq_mul_right (denInt_ne_zero b) hmul
  have hb0 : b.num = 0 := by
    have hmul : b.num * a.denInt = 0 * a.denInt := by rw [hz2, Int.zero_mul]
    exact Int.eq_of_mul_eq_mul_right (denInt_ne_zero a) hmul
  exact ⟨ha0, hb0⟩

private theorem sumRangeQ_eqv_zero_terms (n : Nat) (f : Nat → RatQ)
    (hnn : ∀ k, k < n → RatQ.le RatQ.zero (f k))
    (hzero : RatQ.eqv (sumRangeQ n f) RatQ.zero) :
    ∀ k, k < n → RatQ.eqv (f k) RatQ.zero := by
  induction n with
  | zero => intro _ hk; exact False.elim (Nat.not_lt_zero _ hk)
  | succ m ih =>
    unfold sumRangeQ at hzero
    have hsm : RatQ.le RatQ.zero (sumRangeQ m f) :=
      sumRangeQ_nonneg m f (fun k hk => hnn k (Nat.lt_succ_of_lt hk))
    have hfm : RatQ.le RatQ.zero (f m) := hnn m (Nat.lt_succ_self m)
    have ⟨hsm0, hfm0⟩ := ratQ_add_eqv_zero_of_nonneg hsm hfm hzero
    intro k hk
    cases Nat.lt_or_eq_of_le (Nat.le_of_lt_succ hk) with
    | inl hlt => exact ih (fun j hj => hnn j (Nat.lt_succ_of_lt hj)) hsm0 k hlt
    | inr heq => exact heq ▸ hfm0

-- Boolean checker soundness helpers

private theorem allRangeB_sound (n : Nat) (p : Nat → Bool) (h : allRangeB n p = true) :
    ∀ k, k < n → p k = true := by
  induction n with
  | zero => intro _ hk; exact False.elim (Nat.not_lt_zero _ hk)
  | succ m ih =>
    unfold allRangeB at h
    simp only [Bool.and_eq_true] at h
    intro k hk
    cases Nat.lt_or_eq_of_le (Nat.le_of_lt_succ hk) with
    | inl hlt => exact ih h.1 k hlt
    | inr heq => exact heq ▸ h.2

private theorem wfInstanceB_sound (inst : FiberedLpInstance) (h : wfInstanceB inst = true) :
    wfInstance inst := by
  unfold wfInstanceB at h
  simp only [Bool.and_eq_true, Bool.not_eq_true'] at h
  refine ⟨?_, ?_, Nat.eq_of_beq_eq_true h.1.1.1.2, h.1.1.2,
          Nat.eq_of_beq_eq_true h.1.2, ?_⟩
  · exact Nat.blt_eq.mp h.1.1.1.1.1
  · exact Nat.blt_eq.mp h.1.1.1.1.2
  · intro r hr
    exact Nat.eq_of_beq_eq_true (allRangeB_sound inst.nModes _ h.2 r hr)

private theorem primalFeasibleB_sound (inst : FiberedLpInstance) (x : List RatQ)
    (h : primalFeasibleB inst x = true) : primalFeasible inst x := by
  unfold primalFeasibleB at h
  simp only [Bool.and_eq_true] at h
  refine ⟨Nat.eq_of_beq_eq_true h.1.1.1, of_decide_eq_true h.1.1.2, ?_, ?_⟩
  · intro r hr
    exact of_decide_eq_true (allRangeB_sound inst.nModes _ h.1.2 r hr)
  · intro j hj hC
    have hstep := allRangeB_sound inst.nGrid _ h.2 j hj
    rw [hC] at hstep
    exact of_decide_eq_true hstep

private theorem dualFeasibleB_sound (inst : FiberedLpInstance) (y mu : List RatQ)
    (h : dualFeasibleB inst y mu = true) : dualFeasible inst y mu := by
  unfold dualFeasibleB at h
  simp only [Bool.and_eq_true] at h
  refine ⟨Nat.eq_of_beq_eq_true h.1.1.1.1.1,
          Nat.eq_of_beq_eq_true h.1.1.1.1.2,
          of_decide_eq_true h.1.1.1.2, ?_, ?_, ?_⟩
  · intro j hjpos hjlt
    have hstep := allRangeB_sound inst.nGrid _ h.1.1.2 j hjlt
    have hne : Nat.beq j 0 = false := by
      cases j with
      | zero => exact False.elim (Nat.lt_irrefl 0 hjpos)
      | succ _ => rfl
    rw [hne] at hstep
    simp only [Bool.false_eq_true, ↓reduceIte, Bool.and_eq_true] at hstep
    refine ⟨of_decide_eq_true hstep.1, ?_⟩
    intro hnotC
    have hs2 := hstep.2
    rw [hnotC] at hs2
    exact of_decide_eq_true hs2
  · intro r hr
    exact of_decide_eq_true (allRangeB_sound inst.nModes _ h.1.2 r hr)
  · intro j hj
    exact of_decide_eq_true (allRangeB_sound inst.nGrid _ h.2 j hj)

private theorem compSlackB_sound (inst : FiberedLpInstance) (x y mu : List RatQ)
    (h : compSlackB inst x y mu = true) : compSlack inst x y mu := by
  unfold compSlackB at h
  simp only [Bool.and_eq_true] at h
  refine ⟨?_, ?_⟩
  · intro r hrpos hrlt
    have hstep := allRangeB_sound inst.nModes _ h.1 r hrlt
    have hne : Nat.beq r 0 = false := by
      cases r with
      | zero => exact False.elim (Nat.lt_irrefl 0 hrpos)
      | succ _ => rfl
    rw [hne] at hstep
    exact of_decide_eq_true hstep
  · intro j hjpos hjlt
    have hstep := allRangeB_sound inst.nGrid _ h.2 j hjlt
    have hne : Nat.beq j 0 = false := by
      cases j with
      | zero => exact False.elim (Nat.lt_irrefl 0 hjpos)
      | succ _ => rfl
    rw [hne] at hstep
    exact of_decide_eq_true hstep

-- ============================================================================
-- Public Flagship Theorems (20 Theorems, strictly ≤ {propext})
-- ============================================================================

/-- Theorem 1: Reflexivity of exact rational order `RatQ.le`. -/
theorem ratQ_le_refl (a : RatQ) : RatQ.le a a :=
  Int.le_refl _

/-- Theorem 2: Transitivity of exact rational order `RatQ.le`. -/
theorem ratQ_le_trans (a b c : RatQ) (hab : RatQ.le a b) (hbc : RatQ.le b c) :
    RatQ.le a c := by
  unfold RatQ.le at hab hbc ⊢
  have h1 : a.num * b.denInt * c.denInt ≤ b.num * a.denInt * c.denInt :=
    int_mul_le_mul_right_pos hab (denInt_pos c)
  have h2 : b.num * c.denInt * a.denInt ≤ c.num * b.denInt * a.denInt :=
    int_mul_le_mul_right_pos hbc (denInt_pos a)
  have hmid : b.num * a.denInt * c.denInt = b.num * c.denInt * a.denInt := by
    rw [Int.mul_assoc, Int.mul_comm a.denInt c.denInt, ← Int.mul_assoc]
  have hcomb : a.num * b.denInt * c.denInt ≤ c.num * b.denInt * a.denInt :=
    Int.le_trans (hmid ▸ h1) h2
  have hlhs : a.num * b.denInt * c.denInt = a.num * c.denInt * b.denInt := by
    rw [Int.mul_assoc, Int.mul_comm b.denInt c.denInt, ← Int.mul_assoc]
  have hrhs : c.num * b.denInt * a.denInt = c.num * a.denInt * b.denInt := by
    rw [Int.mul_assoc, Int.mul_comm b.denInt a.denInt, ← Int.mul_assoc]
  rw [hlhs, hrhs] at hcomb
  exact int_le_of_mul_le_mul_right_pos (denInt_pos b) hcomb

/-- Theorem 3: Additive monotonicity of exact rational order `RatQ.le`. -/
theorem ratQ_add_le_add (a b c d : RatQ) (hab : RatQ.le a b) (hcd : RatQ.le c d) :
    RatQ.le (RatQ.add a c) (RatQ.add b d) := by
  unfold RatQ.le at hab hcd ⊢
  rw [denInt_add, denInt_add]
  unfold RatQ.add
  dsimp only
  rw [Int.add_mul, Int.add_mul]
  have h1 : a.num * c.denInt * (b.denInt * d.denInt) ≤ b.num * d.denInt * (a.denInt * c.denInt) := by
    have hmul : (a.num * b.denInt) * (c.denInt * d.denInt)
        ≤ (b.num * a.denInt) * (c.denInt * d.denInt) :=
      int_mul_le_mul_right_pos hab (Int.mul_pos (denInt_pos c) (denInt_pos d))
    have hl : (a.num * b.denInt) * (c.denInt * d.denInt)
        = a.num * c.denInt * (b.denInt * d.denInt) := by
      rw [Int.mul_assoc, Int.mul_left_comm b.denInt c.denInt d.denInt, ← Int.mul_assoc]
    have hr : (b.num * a.denInt) * (c.denInt * d.denInt)
        = b.num * d.denInt * (a.denInt * c.denInt) := by
      rw [Int.mul_assoc, Int.mul_comm c.denInt d.denInt,
          Int.mul_left_comm a.denInt d.denInt c.denInt, ← Int.mul_assoc]
    rw [← hl, ← hr]
    exact hmul
  have h2 : c.num * a.denInt * (b.denInt * d.denInt) ≤ d.num * b.denInt * (a.denInt * c.denInt) := by
    have hmul : (c.num * d.denInt) * (a.denInt * b.denInt)
        ≤ (d.num * c.denInt) * (a.denInt * b.denInt) :=
      int_mul_le_mul_right_pos hcd (Int.mul_pos (denInt_pos a) (denInt_pos b))
    have hl : (c.num * d.denInt) * (a.denInt * b.denInt)
        = c.num * a.denInt * (b.denInt * d.denInt) := by
      rw [Int.mul_assoc, Int.mul_left_comm d.denInt a.denInt b.denInt,
          Int.mul_comm d.denInt b.denInt, ← Int.mul_assoc]
    have hr : (d.num * c.denInt) * (a.denInt * b.denInt)
        = d.num * b.denInt * (a.denInt * c.denInt) := by
      rw [Int.mul_assoc, Int.mul_comm a.denInt b.denInt,
          Int.mul_left_comm c.denInt b.denInt a.denInt, ← Int.mul_assoc,
          Int.mul_comm c.denInt a.denInt]
    rw [← hl, ← hr]
    exact hmul
  exact Int.add_le_add h1 h2

/-- Theorem 4: Product of nonnegative `RatQ` rationals is nonnegative. -/
theorem ratQ_mul_nonneg (a b : RatQ) (ha : RatQ.le RatQ.zero a) (hb : RatQ.le RatQ.zero b) :
    RatQ.le RatQ.zero (RatQ.mul a b) := by
  rw [ratQ_zero_le_iff_num] at ha hb ⊢
  exact Int.mul_nonneg ha hb

/-- Theorem 5: Exact algebraic Parseval / adjoint identity
    `∑_r y_r (K x)_r = ∑_j (Kᵀ y)_j x_j` over arbitrary finite `charMat`. -/
theorem ratQ_dot_eqv_transpose (charMat : List (List RatQ)) (nModes nGrid : Nat)
    (x y : List RatQ) :
    RatQ.eqv
      (sumRangeQ nModes (fun r => RatQ.mul (getQ y r) (fhatAt charMat nGrid x r)))
      (sumRangeQ nGrid (fun j => RatQ.mul (muFromYAt charMat nModes y j) (getQ x j))) := by
  have h1 : RatQ.eqv
      (sumRangeQ nModes (fun r => RatQ.mul (getQ y r) (fhatAt charMat nGrid x r)))
      (sumRangeQ nModes (fun r => sumRangeQ nGrid (fun j =>
        RatQ.mul (getQ y r) (RatQ.mul (getQ (getRow charMat r) j) (getQ x j))))) := by
    apply sumRangeQ_congr
    intro r _
    unfold fhatAt dotQ
    exact sumRangeQ_mul_left nGrid (getQ y r) _
  have h2 := sumRangeQ_swap nModes nGrid (fun r j =>
    RatQ.mul (getQ y r) (RatQ.mul (getQ (getRow charMat r) j) (getQ x j)))
  have h3 : RatQ.eqv
      (sumRangeQ nGrid (fun j => sumRangeQ nModes (fun r =>
        RatQ.mul (getQ y r) (RatQ.mul (getQ (getRow charMat r) j) (getQ x j)))))
      (sumRangeQ nGrid (fun j => RatQ.mul (muFromYAt charMat nModes y j) (getQ x j))) := by
    apply sumRangeQ_congr
    intro j _
    unfold muFromYAt
    apply ratQ_eqv_trans _ (ratQ_eqv_symm (sumRangeQ_mul_right nModes _ (getQ x j)))
    apply sumRangeQ_congr
    intro r _
    apply ratQ_eqv_trans (ratQ_eqv_symm (ratQ_mul_assoc (getQ y r) (getQ (getRow charMat r) j) (getQ x j)))
    exact ratQ_mul_congr (ratQ_mul_comm (getQ y r) (getQ (getRow charMat r) j)) (ratQ_eqv_refl _)
  exact ratQ_eqv_trans h1 (ratQ_eqv_trans h2 h3)

/-- Theorem 6: Exact fibered LP duality-gap decomposition
    `P(x) - D(y, μ) = ∑_{r≥1} y_r f̂_r + ∑_{j≥1} (-x_j) μ_j`. -/
theorem fibered_lp_duality_gap_identity (inst : FiberedLpInstance) (x y mu : List RatQ)
    (hwf : wfInstance inst)
    (hp : primalFeasible inst x)
    (hd : dualFeasible inst y mu) :
    RatQ.eqv (RatQ.sub (primalObj x) (dualObj y)) (dualityGapSum inst x y mu) := by
  obtain ⟨hgpos, hmpos, _, _, _, _⟩ := hwf
  obtain ⟨_, hnorm_fhat, _, _⟩ := hp
  obtain ⟨_, _, hmu0, _, _, hparseval⟩ := hd
  cases hng : inst.nGrid with
  | zero => exact False.elim (Nat.lt_irrefl 0 (hng ▸ hgpos))
  | succ ng' =>
    cases hnm : inst.nModes with
    | zero => exact False.elim (Nat.lt_irrefl 0 (hnm ▸ hmpos))
    | succ nm' =>
      have hadj := ratQ_dot_eqv_transpose inst.charMat inst.nModes inst.nGrid x y
      have hmu_dot : RatQ.eqv
          (sumRangeQ inst.nGrid (fun j => RatQ.mul (muFromYAt inst.charMat inst.nModes y j) (getQ x j)))
          (sumRangeQ inst.nGrid (fun j => RatQ.mul (getQ mu j) (getQ x j))) := by
        apply sumRangeQ_congr
        intro j hj
        exact ratQ_mul_congr (ratQ_eqv_symm (hparseval j hj)) (ratQ_eqv_refl _)
      have hpair := ratQ_eqv_trans hadj hmu_dot
      rw [hnm, hng] at hpair
      have hlhs := sumRangeQ_split_head nm' (fun r => RatQ.mul (getQ y r) (fhatAt inst.charMat (ng' + 1) x r))
      have hrhs := sumRangeQ_split_head ng' (fun j => RatQ.mul (getQ mu j) (getQ x j))
      -- Rewrite heads: y_0 * fhat_0 ≈ y_0 and mu_0 * x_0 ≈ x_0
      have hnorm' : RatQ.eqv (fhatAt inst.charMat (ng' + 1) x 0) RatQ.one := by
        rw [← hng]; exact hnorm_fhat
      have hheadL : RatQ.eqv (RatQ.mul (getQ y 0) (fhatAt inst.charMat (ng' + 1) x 0)) (dualObj y) :=
        ratQ_eqv_trans (ratQ_mul_congr (ratQ_eqv_refl _) hnorm') (ratQ_mul_one _)
      have hheadR : RatQ.eqv (RatQ.mul (getQ mu 0) (getQ x 0)) (primalObj x) :=
        ratQ_eqv_trans (ratQ_mul_congr hmu0 (ratQ_eqv_refl _)) (ratQ_one_mul _)
      have heq_split : RatQ.eqv
          (RatQ.add (dualObj y)
            (sumTailQ (nm' + 1) (fun r => RatQ.mul (getQ y r) (fhatAt inst.charMat (ng' + 1) x r))))
          (RatQ.add (primalObj x)
            (sumTailQ (ng' + 1) (fun j => RatQ.mul (getQ mu j) (getQ x j)))) := by
        apply ratQ_eqv_trans (ratQ_add_congr (ratQ_eqv_symm hheadL) (ratQ_eqv_refl _))
        apply ratQ_eqv_trans (ratQ_eqv_symm hlhs)
        apply ratQ_eqv_trans hpair
        apply ratQ_eqv_trans hrhs
        exact ratQ_add_congr hheadR (ratQ_eqv_refl _)
      have hcancel := ratQ_eqv_add_cancel heq_split
      unfold dualityGapSum
      rw [hnm, hng]
      apply ratQ_eqv_trans hcancel
      apply ratQ_add_congr (ratQ_eqv_refl _)
      unfold sumTailQ
      apply ratQ_eqv_trans (sumRangeQ_neg ng' _)
      apply sumRangeQ_congr
      intro k _
      apply ratQ_eqv_trans (ratQ_neg_congr (ratQ_mul_comm (getQ mu (k + 1)) (getQ x (k + 1))))
      exact ratQ_eqv_symm (ratQ_neg_mul (getQ x (k + 1)) (getQ mu (k + 1)))

private theorem dualityGap_terms_nonneg (inst : FiberedLpInstance) (x y mu : List RatQ)
    (hp : primalFeasible inst x) (hd : dualFeasible inst y mu) :
    (∀ r, 0 < r → r < inst.nModes →
      RatQ.le RatQ.zero (RatQ.mul (getQ y r) (fhatAt inst.charMat inst.nGrid x r))) ∧
    (∀ j, 0 < j → j < inst.nGrid →
      RatQ.le RatQ.zero (RatQ.mul (RatQ.neg (getQ x j)) (getQ mu j))) := by
  obtain ⟨_, _, hfhat_nn, hx_le0⟩ := hp
  obtain ⟨_, _, _, hmu_supp, hy_nn, _⟩ := hd
  refine ⟨?_, ?_⟩
  · intro r _ hrlt
    exact ratQ_mul_nonneg _ _ (hy_nn r hrlt) (hfhat_nn r hrlt)
  · intro j hjpos hjlt
    have ⟨hmu_nn, hmu_off⟩ := hmu_supp j hjpos hjlt
    cases hC : getB inst.inC j with
    | true =>
      exact ratQ_mul_nonneg _ _ (ratQ_zero_le_neg (hx_le0 j hjlt hC)) hmu_nn
    | false =>
      have h0 : RatQ.eqv (RatQ.mul (RatQ.neg (getQ x j)) (getQ mu j)) RatQ.zero :=
        ratQ_eqv_trans (ratQ_mul_congr (ratQ_eqv_refl _) (hmu_off hC)) (ratQ_mul_zero _)
      exact ratQ_le_of_eqv (ratQ_eqv_symm h0)

/-- Theorem 7 (Flagship Weak Duality): For every well-formed finite-grid `C`-constrained
    fibered LP instance, every primal-feasible `x`, and every dual-feasible `(y, μ)`,
    the dual bound never exceeds the primal objective: `D(y, μ) ≤ P(x)`. -/
theorem fibered_lp_weak_duality (inst : FiberedLpInstance) (x y mu : List RatQ)
    (hwf : wfInstance inst)
    (hp : primalFeasible inst x)
    (hd : dualFeasible inst y mu) :
    RatQ.le (dualObj y) (primalObj x) := by
  have hgap := fibered_lp_duality_gap_identity inst x y mu hwf hp hd
  have ⟨hFnn, hSnn⟩ := dualityGap_terms_nonneg inst x y mu hp hd
  have hsumF : RatQ.le RatQ.zero
      (sumTailQ inst.nModes (fun r => RatQ.mul (getQ y r) (fhatAt inst.charMat inst.nGrid x r))) := by
    cases hnm : inst.nModes with
    | zero => unfold sumTailQ; exact ratQ_le_refl _
    | succ m =>
      unfold sumTailQ
      exact sumRangeQ_nonneg m _ (fun k hk => hFnn (k + 1) (Nat.succ_pos k) (hnm ▸ Nat.succ_lt_succ hk))
  have hsumS : RatQ.le RatQ.zero
      (sumTailQ inst.nGrid (fun j => RatQ.mul (RatQ.neg (getQ x j)) (getQ mu j))) := by
    cases hng : inst.nGrid with
    | zero => unfold sumTailQ; exact ratQ_le_refl _
    | succ n =>
      unfold sumTailQ
      exact sumRangeQ_nonneg n _ (fun k hk => hSnn (k + 1) (Nat.succ_pos k) (hng ▸ Nat.succ_lt_succ hk))
  have hsum_nn : RatQ.le RatQ.zero (dualityGapSum inst x y mu) := by
    unfold dualityGapSum
    have h0 := ratQ_add_le_add RatQ.zero _ RatQ.zero _ hsumF hsumS
    exact ratQ_le_trans RatQ.zero (RatQ.add RatQ.zero RatQ.zero) _ (ratQ_le_of_eqv (ratQ_eqv_symm (ratQ_add_zero RatQ.zero))) h0
  rw [ratQ_le_iff_zero_le_sub]
  exact ratQ_le_trans RatQ.zero (dualityGapSum inst x y mu) (RatQ.sub (primalObj x) (dualObj y))
    hsum_nn (ratQ_le_of_eqv (ratQ_eqv_symm hgap))

/-- Theorem 8 (Flagship Strong Duality via Complementary Slackness): If primal-feasible `x`
    and dual-feasible `(y, μ)` satisfy complementary slackness, then `P(x) = D(y, μ)`. -/
theorem fibered_lp_strong_duality_of_cs (inst : FiberedLpInstance) (x y mu : List RatQ)
    (hwf : wfInstance inst)
    (hp : primalFeasible inst x)
    (hd : dualFeasible inst y mu)
    (hcs : compSlack inst x y mu) :
    RatQ.eqv (primalObj x) (dualObj y) := by
  have hgap := fibered_lp_duality_gap_identity inst x y mu hwf hp hd
  obtain ⟨hcsF, hcsS⟩ := hcs
  have hF0 : RatQ.eqv
      (sumTailQ inst.nModes (fun r => RatQ.mul (getQ y r) (fhatAt inst.charMat inst.nGrid x r)))
      RatQ.zero := by
    cases hnm : inst.nModes with
    | zero => exact ratQ_eqv_refl _
    | succ m =>
      unfold sumTailQ
      exact sumRangeQ_zero m _ (fun k hk => hcsF (k + 1) (Nat.succ_pos k) (hnm ▸ Nat.succ_lt_succ hk))
  have hS0 : RatQ.eqv
      (sumTailQ inst.nGrid (fun j => RatQ.mul (RatQ.neg (getQ x j)) (getQ mu j)))
      RatQ.zero := by
    cases hng : inst.nGrid with
    | zero => exact ratQ_eqv_refl _
    | succ n =>
      unfold sumTailQ
      apply sumRangeQ_zero n
      intro k hk
      have hterm := hcsS (k + 1) (Nat.succ_pos k) (hng ▸ Nat.succ_lt_succ hk)
      exact ratQ_eqv_trans (ratQ_neg_mul _ _) (ratQ_eqv_trans (ratQ_neg_congr hterm) ratQ_neg_zero)
  have hgap0 : RatQ.eqv (dualityGapSum inst x y mu) RatQ.zero :=
    ratQ_eqv_trans (ratQ_add_congr hF0 hS0) (ratQ_add_zero RatQ.zero)
  have hsub0 : RatQ.eqv (RatQ.sub (primalObj x) (dualObj y)) RatQ.zero :=
    ratQ_eqv_trans hgap hgap0
  exact ratQ_eqv_symm ((ratQ_eqv_iff_sub_eqv_zero (dualObj y) (primalObj x)).mpr hsub0)

/-- Theorem 9 (Simultaneous Primal & Dual Optimality from Complementary Slackness):
    Any primal-dual feasible pair satisfying complementary slackness is simultaneously
    globally primal-optimal and globally dual-optimal. -/
theorem fibered_lp_optimality_of_cs (inst : FiberedLpInstance) (x y mu : List RatQ)
    (hwf : wfInstance inst)
    (hp : primalFeasible inst x)
    (hd : dualFeasible inst y mu)
    (hcs : compSlack inst x y mu) :
    (∀ x', primalFeasible inst x' → RatQ.le (primalObj x) (primalObj x')) ∧
    (∀ y' mu', dualFeasible inst y' mu' → RatQ.le (dualObj y') (dualObj y)) := by
  have heq := fibered_lp_strong_duality_of_cs inst x y mu hwf hp hd hcs
  refine ⟨?_, ?_⟩
  · intro x' hp'
    exact ratQ_le_trans (primalObj x) (dualObj y) (primalObj x')
      (ratQ_le_of_eqv heq) (fibered_lp_weak_duality inst x' y mu hwf hp' hd)
  · intro y' mu' hd'
    exact ratQ_le_trans (dualObj y') (primalObj x) (dualObj y)
      (fibered_lp_weak_duality inst x y' mu' hwf hp hd') (ratQ_le_of_eqv heq)

/-- Theorem 10 (Converse Complementary Slackness, `arXiv:2607.25254` Proposition 2):
    If a primal-dual feasible pair attains zero duality gap `P(x) = D(y, μ)`, then
    pointwise complementary slackness holds at every nontrivial mode and nonzero grid point. -/
theorem fibered_lp_cs_of_zero_gap (inst : FiberedLpInstance) (x y mu : List RatQ)
    (hwf : wfInstance inst)
    (hp : primalFeasible inst x)
    (hd : dualFeasible inst y mu)
    (heq : RatQ.eqv (primalObj x) (dualObj y)) :
    compSlack inst x y mu := by
  have hgap := fibered_lp_duality_gap_identity inst x y mu hwf hp hd
  have hsub0 : RatQ.eqv (RatQ.sub (primalObj x) (dualObj y)) RatQ.zero :=
    (ratQ_eqv_iff_sub_eqv_zero (dualObj y) (primalObj x)).mp (ratQ_eqv_symm heq)
  have hgap0 : RatQ.eqv (dualityGapSum inst x y mu) RatQ.zero :=
    ratQ_eqv_trans (ratQ_eqv_symm hgap) hsub0
  have ⟨hFnn, hSnn⟩ := dualityGap_terms_nonneg inst x y mu hp hd
  have hsumF : RatQ.le RatQ.zero
      (sumTailQ inst.nModes (fun r => RatQ.mul (getQ y r) (fhatAt inst.charMat inst.nGrid x r))) := by
    cases hnm : inst.nModes with
    | zero => exact ratQ_le_refl _
    | succ m =>
      unfold sumTailQ
      exact sumRangeQ_nonneg m _ (fun k hk => hFnn (k + 1) (Nat.succ_pos k) (hnm ▸ Nat.succ_lt_succ hk))
  have hsumS : RatQ.le RatQ.zero
      (sumTailQ inst.nGrid (fun j => RatQ.mul (RatQ.neg (getQ x j)) (getQ mu j))) := by
    cases hng : inst.nGrid with
    | zero => exact ratQ_le_refl _
    | succ n =>
      unfold sumTailQ
      exact sumRangeQ_nonneg n _ (fun k hk => hSnn (k + 1) (Nat.succ_pos k) (hng ▸ Nat.succ_lt_succ hk))
  have ⟨hF0, hS0⟩ := ratQ_add_eqv_zero_of_nonneg hsumF hsumS hgap0
  refine ⟨?_, ?_⟩
  · intro r hrpos hrlt
    cases hnm : inst.nModes with
    | zero => exact False.elim (Nat.not_lt_zero _ (hnm ▸ hrlt))
    | succ m =>
      cases r with
      | zero => exact False.elim (Nat.lt_irrefl 0 hrpos)
      | succ k =>
        rw [hnm] at hF0
        unfold sumTailQ at hF0
        have hrlt' : k + 1 < m + 1 := hnm ▸ hrlt
        have hk : k < m := Nat.lt_of_succ_lt_succ hrlt'
        exact sumRangeQ_eqv_zero_terms m _
          (fun i hi => hFnn (i + 1) (Nat.succ_pos i) (by rw [hnm]; exact Nat.succ_lt_succ hi)) hF0 k hk
  · intro j hjpos hjlt
    cases hng : inst.nGrid with
    | zero => exact False.elim (Nat.not_lt_zero _ (hng ▸ hjlt))
    | succ n =>
      cases j with
      | zero => exact False.elim (Nat.lt_irrefl 0 hjpos)
      | succ k =>
        rw [hng] at hS0
        unfold sumTailQ at hS0
        have hjlt' : k + 1 < n + 1 := hng ▸ hjlt
        have hk : k < n := Nat.lt_of_succ_lt_succ hjlt'
        have hneg0 := sumRangeQ_eqv_zero_terms n _
          (fun i hi => hSnn (i + 1) (Nat.succ_pos i) (by rw [hng]; exact Nat.succ_lt_succ hi)) hS0 k hk
        exact ratQ_eqv_zero_of_neg_eqv_zero (ratQ_eqv_trans (ratQ_eqv_symm (ratQ_neg_mul _ _)) hneg0)

/-- Theorem 11 (Inclusion Functoriality / Monotonicity in `C`, `arXiv:2607.25254` Prop. 1):
    Enlarging the admissible difference set `C₁ ⊆ C₂` preserves dual feasibility and
    transports every dual lower bound to any `C₂`-primal-feasible vector. -/
theorem fibered_lp_dual_monotone_C
    (inst1 inst2 : FiberedLpInstance) (y mu : List RatQ)
    (hnG : inst1.nGrid = inst2.nGrid)
    (hnM : inst1.nModes = inst2.nModes)
    (hK : inst1.charMat = inst2.charMat)
    (hsub : maskSubset inst1.inC inst2.inC inst1.nGrid)
    (hd1 : dualFeasible inst1 y mu) :
    dualFeasible inst2 y mu := by
  obtain ⟨hylen, hmulen, hmu0, hsupp, hynn, hpars⟩ := hd1
  refine ⟨hnM ▸ hylen, hnG ▸ hmulen, hmu0, ?_, ?_, ?_⟩
  · intro j hjpos hjlt
    have hjlt1 : j < inst1.nGrid := hnG.symm ▸ hjlt
    have ⟨hnn, hoff⟩ := hsupp j hjpos hjlt1
    refine ⟨hnn, ?_⟩
    intro hnotC2
    cases hC1 : getB inst1.inC j with
    | false => exact hoff hC1
    | true =>
      have hC2 := hsub j hjlt1 hC1
      rw [hnotC2] at hC2
      exact Bool.noConfusion hC2
  · intro r hr
    exact hynn r (hnM.symm ▸ hr)
  · intro j hj
    have hpj := hpars j (hnG.symm ▸ hj)
    rw [hK, hnM] at hpj
    exact hpj

/-- Theorem 12 (Dual Feasibility Positivity Monotonicity): Every dual-feasible certificate
    has nonnegative objective `0 ≤ D(y, μ)`, and therefore every primal-feasible `x` on a
    well-formed instance admitting a dual certificate satisfies `0 ≤ P(x)`. -/
theorem fibered_lp_dual_obj_nonneg (inst : FiberedLpInstance) (x y mu : List RatQ)
    (hwf : wfInstance inst)
    (hp : primalFeasible inst x)
    (hd : dualFeasible inst y mu) :
    RatQ.le RatQ.zero (dualObj y) ∧ RatQ.le RatQ.zero (primalObj x) := by
  have hy0 : RatQ.le RatQ.zero (dualObj y) := hd.2.2.2.2.1 0 hwf.2.1
  have hwd := fibered_lp_weak_duality inst x y mu hwf hp hd
  exact ⟨hy0, ratQ_le_trans RatQ.zero (dualObj y) (primalObj x) hy0 hwd⟩

/-- Theorem 13 (`BW_16 / E_8` Exact Fiber LP Tightness, `arXiv:2607.25254` Theorem 8):
    The `BW_16` over `sqrt(2) E_8` instance is well-formed, admits a primal-feasible
    phase-independent magic vector and dual-feasible autocorrelation satisfying
    complementary slackness, and attains exact base center density `P = D = 1`
    (ambient center density `1/16`). -/
theorem fibered_bw16_e8_dual_tight :
    wfInstance bw16E8Inst ∧
    primalFeasible bw16E8Inst bw16E8Primal ∧
    dualFeasible bw16E8Inst bw16E8DualY bw16E8DualMu ∧
    compSlack bw16E8Inst bw16E8Primal bw16E8DualY bw16E8DualMu ∧
    RatQ.eqv (primalObj bw16E8Primal) RatQ.one ∧
    RatQ.eqv (dualObj bw16E8DualY) RatQ.one ∧
    RatQ.eqv (RatQ.mul (dualObj bw16E8DualY) bw16AmbientDensity) (RatQ.mkQ 1 16) := by
  have hwf : wfInstance bw16E8Inst := wfInstanceB_sound bw16E8Inst (by decide)
  have hp : primalFeasible bw16E8Inst bw16E8Primal :=
    primalFeasibleB_sound bw16E8Inst bw16E8Primal (by decide)
  have hd : dualFeasible bw16E8Inst bw16E8DualY bw16E8DualMu :=
    dualFeasibleB_sound bw16E8Inst bw16E8DualY bw16E8DualMu (by decide)
  have hcs : compSlack bw16E8Inst bw16E8Primal bw16E8DualY bw16E8DualMu :=
    compSlackB_sound bw16E8Inst bw16E8Primal bw16E8DualY bw16E8DualMu (by decide)
  exact ⟨hwf, hp, hd, hcs, rfl, rfl, rfl⟩

/-- Theorem 14 (`BW_16 / E_8` Universal Primal/Dual Optimality Bound):
    Every primal-feasible kernel on `bw16E8Inst` satisfies `1 ≤ P(x)`, and every
    dual-feasible certificate satisfies `D(y, μ) ≤ 1`. -/
theorem fibered_bw16_e8_primal_lower_bound :
    (∀ x, primalFeasible bw16E8Inst x → RatQ.le RatQ.one (primalObj x)) ∧
    (∀ y mu, dualFeasible bw16E8Inst y mu → RatQ.le (dualObj y) RatQ.one) := by
  have ⟨hwf, hp, hd, hcs, _, _, _⟩ := fibered_bw16_e8_dual_tight
  have ⟨hoptP, hoptD⟩ := fibered_lp_optimality_of_cs bw16E8Inst bw16E8Primal bw16E8DualY bw16E8DualMu hwf hp hd hcs
  exact ⟨fun x hx => hoptP x hx, fun y mu hy => hoptD y mu hy⟩

/-- Theorem 15 (Cohn-Rajagopal `D_5 / A_3` Strict `> 1` LP Obstruction, `arXiv:2607.25254` Theorem 11):
    `a3ObstructionInst` is well-formed and admits an exact rational dual-feasible certificate
    with dual objective `289801 / 288000 = 1 + 1801 / 288000 > 1`. -/
theorem fibered_a3_obstruction_gt_one :
    wfInstance a3ObstructionInst ∧
    dualFeasible a3ObstructionInst a3ObstructionDualY a3ObstructionDualMu ∧
    RatQ.eqv (dualObj a3ObstructionDualY) a3ObstructionBound ∧
    RatQ.lt RatQ.one (dualObj a3ObstructionDualY) := by
  have hwf : wfInstance a3ObstructionInst := wfInstanceB_sound a3ObstructionInst (by decide)
  have hd : dualFeasible a3ObstructionInst a3ObstructionDualY a3ObstructionDualMu :=
    dualFeasibleB_sound a3ObstructionInst a3ObstructionDualY a3ObstructionDualMu (by decide)
  have hgt : RatQ.lt RatQ.one (dualObj a3ObstructionDualY) := by decide
  exact ⟨hwf, hd, rfl, hgt⟩

/-- Theorem 16 (No Primal Two-Point LP Proof of `δ ≤ 1` for `D_5 / A_3`):
    By weak duality against the exact `289801 / 288000` dual certificate, every primal-feasible
    vector `x` on `a3ObstructionInst` satisfies `1 < P(x)` and hence `¬ (P(x) ≤ 1)`. -/
theorem fibered_a3_no_primal_le_one (x : List RatQ)
    (hp : primalFeasible a3ObstructionInst x) :
    RatQ.lt RatQ.one (primalObj x) ∧ ¬ RatQ.le (primalObj x) RatQ.one := by
  have ⟨hwf, hd, _, hgt⟩ := fibered_a3_obstruction_gt_one
  have hwd := fibered_lp_weak_duality a3ObstructionInst x a3ObstructionDualY a3ObstructionDualMu hwf hp hd
  have hlt := ratQ_lt_of_lt_of_le hgt hwd
  exact ⟨hlt, ratQ_not_le_of_lt hlt⟩

/-- Theorem 17 (Zero-Axiom `NonVacuity` Inhabitant):
    Constructively exhibits executable witnesses for both the tight `BW_16 / E_8` optimum
    and the strict `> 1` `D_5 / A_3` obstruction with zero axioms (`[]`). -/
theorem fibered_nonvacuity_witness :
    (wfInstanceB bw16E8Inst = true ∧
     primalFeasibleB bw16E8Inst bw16E8Primal = true ∧
     dualFeasibleB bw16E8Inst bw16E8DualY bw16E8DualMu = true ∧
     compSlackB bw16E8Inst bw16E8Primal bw16E8DualY bw16E8DualMu = true) ∧
    (wfInstanceB a3ObstructionInst = true ∧
     dualFeasibleB a3ObstructionInst a3ObstructionDualY a3ObstructionDualMu = true ∧
     RatQ.ltB RatQ.one (dualObj a3ObstructionDualY) = true) :=
  ⟨⟨rfl, rfl, rfl, rfl⟩, ⟨rfl, rfl, rfl⟩⟩

/-- Theorem 18 (Mutant 1 Disproof): Placing positive mass `μ_1 = 1/2` on forbidden
    difference `j = 1 ∉ C` violates dual feasibility (while inflating `D = 3/2 > 1`). -/
theorem fibered_mutant_01_forbidden_support_disproved :
    ¬ dualFeasible bw16E8Inst mutantForbiddenSupportDualY mutantForbiddenSupportDualMu := by
  intro hd
  have h1 := (hd.2.2.2.1 1 (by decide) (by decide)).2 rfl
  have hne : ¬ RatQ.eqv (getQ mutantForbiddenSupportDualMu 1) RatQ.zero := by decide
  exact hne h1

/-- Theorem 19 (Mutant 2 Disproof): Introducing a negative Fourier channel `y_2 = -1/2 < 0`
    violates dual feasibility (while inflating `D = 3/2 > 1` with all space constraints intact). -/
theorem fibered_mutant_02_neg_spectrum_disproved :
    ¬ dualFeasible bw16E8Inst mutantNegSpectrumDualY mutantNegSpectrumDualMu := by
  intro hd
  have h2 := hd.2.2.2.2.1 2 (by decide)
  have hnot : ¬ RatQ.le RatQ.zero (getQ mutantNegSpectrumDualY 2) := by decide
  exact hnot h2

/-- Theorem 20 (Mutant 3 Disproof): Allowing positive value `x_2 = 1/2 > 0` on admissible
    difference `j = 2 ∈ C` violates primal feasibility (while deflating `P = 1/2 < 1`). -/
theorem fibered_mutant_03_pos_on_C_disproved :
    ¬ primalFeasible bw16E8Inst mutantPositiveOnCPrimal := by
  intro hp
  have h2 := hp.2.2.2 2 (by decide) rfl
  have hnot : ¬ RatQ.le (getQ mutantPositiveOnCPrimal 2) RatQ.zero := by decide
  exact hnot h2

end FiberedLpProofs
