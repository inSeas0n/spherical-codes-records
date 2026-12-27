import SphericalCodesRecords

/-!
# Palomar Verification Challenge — Spherical Codes Records (Pure-`Init` Lean 4.36.0)

Hayden-style minimal-import challenge specification for the `D = 12, N = 218` generalized
kissing number breakthrough (`K(12, 3/8) >= 218`) in `SphericalCodesRecords` (wrapping
untouched `SphericalCert_d12_N218.lean`, accompanied by 104 additional standalone positive
certificates and 105 paired 1-ULP failing negative controls audited by `scripts/verify_codes.py`):
- Zero Mathlib imports, zero floats, zero `sorryAx`, zero `native_decide`, zero `Classical.choice`.
- Definitional `rfl` checks unfolding core shifted-`Nat` parameters and helpers into primitive
  Lean `Init` types.
- Unabbreviated `example` restatements covering all 18 constructive helper, soundness, witness,
  baseline-beat, and `3/8` generalized kissing number threshold theorems.
- `#guard_msgs` `#print axioms` pins proving every theorem stays strictly within
  `{propext, Quot.sound}` (`7/18` zero-axiom, `9/18` `[propext]`, `2/18` `[propext, Quot.sound]`).
-/

namespace SphericalCodesChallenge

-- =============================================================================
-- 1. Definitional unfolding checks (primitive Lean Init types)
-- =============================================================================

example : certScale = 1000000000 := rfl
example : certDim = 12 := rfl
example : dScaleSq = 12000000000000000000 := rfl
example : certP = 374827003501 := rfl
example : certQ = 1000000000000 := rfl
example : certP2 = 140495282553538666257001 := rfl
example : certQ2 = 1000000000000000000000000 := rfl
example : baselineCeil12 = 375188838666 := rfl

example (u : ShiftedVec) :
    toListInt u = (toListNat u).map (fun (x : Nat) => (x : Int) - (certScale : Int)) := rfl

example (u : ShiftedVec) :
    (toListNat u).length = certDim := rfl

-- =============================================================================
-- 2. Unabbreviated theorem restatements (18 constructive theorems; 100% coverage)
-- =============================================================================

example (u v : ShiftedVec) :
    dotNat u v = dotListNat (toListNat u) (toListNat v) :=
  dotNat_eq_list u v

example (u : ShiftedVec) :
    sumFields u = sumListNat (toListNat u) :=
  sumFields_eq_list u

example (u : ShiftedVec) :
    (toListNat u).length = certDim :=
  toListNat_len u

example (a b c d : Int) :
    (a + b) + (c + d) = (a + c) + (b + d) :=
  int_add_add_add_comm a b c d

example (s : Nat) (xs ys : List Nat) (hlen : xs.length = ys.length) :
    dotInt (xs.map (fun (x : Nat) => (x : Int) - (s : Int)))
           (ys.map (fun (y : Nat) => (y : Int) - (s : Int)))
      + (s : Int) * ((sumListNat xs + sumListNat ys : Nat) : Int)
    = ((dotListNat xs ys + xs.length * (s * s) : Nat) : Int) :=
  dotListInt_shift s xs ys hlen

example (w : List Int) (u : ShiftedVec) (h : checkVecValid w u = true) :
    w = toListInt u ∧ 0 < u.normSq ∧ sumFields u = u.coordSum ∧
      dotInt (toListInt u) (toListInt u) = (u.normSq : Int) :=
  checkVecValid_sound w u h

example (ws : List (List Int)) (us : List ShiftedVec) (h : checkAllValid ws us = true) :
    ws.length = us.length ∧
      ∀ (i : Nat) (hi : i < ws.length) (hui : i < us.length), checkVecValid ws[i] us[i] = true :=
  checkAllValid_sound ws us h

example (u : ShiftedVec) (us : List ShiftedVec) (h : checkOneNatPair u us = true) :
    ∀ (j : Nat) (hj : j < us.length), checkPairNat u us[j] = true :=
  checkOneNatPair_sound u us h

example (us : List ShiftedVec) (h : checkAllNatPairs us = true) :
    ∀ (i j : Nat) (hij : i < j) (hj : j < us.length), checkPairNat us[i] us[j] = true :=
  checkAllNatPairs_sound us h

example (u v : ShiftedVec)
    (hSumU : sumFields u = u.coordSum) (hSumV : sumFields v = v.coordSum)
    (hPair : checkPairNat u v = true) :
    dotInt (toListInt u) (toListInt v) ≤ 0 ∨
      (certQ : Int) * (certQ : Int) * (dotInt (toListInt u) (toListInt v) * dotInt (toListInt u) (toListInt v))
      < (certP : Int) * (certP : Int) * ((u.normSq : Int) * (v.normSq : Int)) :=
  nat_pair_sound u v hSumU hSumV hPair

example : witnessVecs.length = 218 :=
  witness_count

example : checkAllValid witnessVecs witnessShifted = true :=
  witness_valid_all

example :
    ∀ (i : Nat) (hi : i < witnessVecs.length),
      witnessVecs[i].length = certDim ∧ 0 < dotInt witnessVecs[i] witnessVecs[i] :=
  witness_all_nonzero

example : checkAllNatPairs witnessShifted = true :=
  witness_pairs_nat_ok

example :
    ∀ (i j : Nat) (hij : i < j) (hj : j < witnessVecs.length),
      dotInt witnessVecs[i] witnessVecs[j] ≤ 0 ∨
        (certQ : Int) * (certQ : Int) * (dotInt witnessVecs[i] witnessVecs[j] * dotInt witnessVecs[i] witnessVecs[j])
        < (certP : Int) * (certP : Int) * (dotInt witnessVecs[i] witnessVecs[i] * dotInt witnessVecs[j] witnessVecs[j]) :=
  witness_pairwise_dot_bound

example : certP < baselineCeil12 :=
  bound_beats_baseline

example : certP * 8 < 3 * certQ :=
  SphericalCodesRecords.kissing_threshold_d12_N218_lt_three_eighths

example : 3 * certQ < baselineCeil12 * 8 :=
  SphericalCodesRecords.baseline_d12_N218_gt_three_eighths

-- =============================================================================
-- 3. Constructive axiom pins (fully-qualified; strictly <= {propext, Quot.sound})
-- =============================================================================

/-- info: 'dotNat_eq_list' depends on axioms: [propext] -/
#guard_msgs in
#print axioms dotNat_eq_list

/-- info: 'sumFields_eq_list' does not depend on any axioms -/
#guard_msgs in
#print axioms sumFields_eq_list

/-- info: 'toListNat_len' does not depend on any axioms -/
#guard_msgs in
#print axioms toListNat_len

/-- info: 'int_add_add_add_comm' depends on axioms: [propext] -/
#guard_msgs in
#print axioms int_add_add_add_comm

/-- info: 'dotListInt_shift' depends on axioms: [propext] -/
#guard_msgs in
#print axioms dotListInt_shift

/-- info: 'checkVecValid_sound' depends on axioms: [propext] -/
#guard_msgs in
#print axioms checkVecValid_sound

/-- info: 'checkAllValid_sound' depends on axioms: [propext] -/
#guard_msgs in
#print axioms checkAllValid_sound

/-- info: 'checkOneNatPair_sound' depends on axioms: [propext] -/
#guard_msgs in
#print axioms checkOneNatPair_sound

/-- info: 'checkAllNatPairs_sound' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms checkAllNatPairs_sound

/-- info: 'nat_pair_sound' depends on axioms: [propext] -/
#guard_msgs in
#print axioms nat_pair_sound

/-- info: 'witness_count' does not depend on any axioms -/
#guard_msgs in
#print axioms witness_count

/-- info: 'witness_valid_all' depends on axioms: [propext] -/
#guard_msgs in
#print axioms witness_valid_all

/-- info: 'witness_all_nonzero' depends on axioms: [propext] -/
#guard_msgs in
#print axioms witness_all_nonzero

/-- info: 'witness_pairs_nat_ok' does not depend on any axioms -/
#guard_msgs in
#print axioms witness_pairs_nat_ok

/-- info: 'witness_pairwise_dot_bound' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms witness_pairwise_dot_bound

/-- info: 'bound_beats_baseline' does not depend on any axioms -/
#guard_msgs in
#print axioms bound_beats_baseline

/-- info: 'SphericalCodesRecords.kissing_threshold_d12_N218_lt_three_eighths' does not depend on any axioms -/
#guard_msgs in
#print axioms SphericalCodesRecords.kissing_threshold_d12_N218_lt_three_eighths

/-- info: 'SphericalCodesRecords.baseline_d12_N218_gt_three_eighths' does not depend on any axioms -/
#guard_msgs in
#print axioms SphericalCodesRecords.baseline_d12_N218_gt_three_eighths

end SphericalCodesChallenge
