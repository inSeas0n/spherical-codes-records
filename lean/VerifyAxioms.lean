import SphericalCodesRecords

/-!
# Constructive Axiom Audit — `SphericalCodesRecords` (Pure-`Init` Lean 4.36.0)

Pins `#print axioms` via `#guard_msgs` across all 38 public theorems:
- 18 spherical-code `K(12, 3/8) >= 218` witness & soundness theorems (`≤ {propext, Quot.sound}`).
- 20 exact-ℚ fibered sphere packing LP duality (`arXiv:2607.25254`) theorems (`≤ {propext}`,
  `5/20` zero-axiom, `15/20` `[propext]`, `0` `Quot.sound`, `0` `Classical.choice`).
Zero `sorryAx`, zero `native_decide`, zero `Lean.ofReduceBool`, zero `Classical.choice`.
-/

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

/-- info: 'FiberedLpProofs.ratQ_le_refl' depends on axioms: [propext] -/
#guard_msgs in
#print axioms FiberedLpProofs.ratQ_le_refl

/-- info: 'FiberedLpProofs.ratQ_le_trans' depends on axioms: [propext] -/
#guard_msgs in
#print axioms FiberedLpProofs.ratQ_le_trans

/-- info: 'FiberedLpProofs.ratQ_add_le_add' depends on axioms: [propext] -/
#guard_msgs in
#print axioms FiberedLpProofs.ratQ_add_le_add

/-- info: 'FiberedLpProofs.ratQ_mul_nonneg' depends on axioms: [propext] -/
#guard_msgs in
#print axioms FiberedLpProofs.ratQ_mul_nonneg

/-- info: 'FiberedLpProofs.ratQ_dot_eqv_transpose' depends on axioms: [propext] -/
#guard_msgs in
#print axioms FiberedLpProofs.ratQ_dot_eqv_transpose

/-- info: 'FiberedLpProofs.fibered_lp_duality_gap_identity' depends on axioms: [propext] -/
#guard_msgs in
#print axioms FiberedLpProofs.fibered_lp_duality_gap_identity

/-- info: 'FiberedLpProofs.fibered_lp_weak_duality' depends on axioms: [propext] -/
#guard_msgs in
#print axioms FiberedLpProofs.fibered_lp_weak_duality

/-- info: 'FiberedLpProofs.fibered_lp_strong_duality_of_cs' depends on axioms: [propext] -/
#guard_msgs in
#print axioms FiberedLpProofs.fibered_lp_strong_duality_of_cs

/-- info: 'FiberedLpProofs.fibered_lp_optimality_of_cs' depends on axioms: [propext] -/
#guard_msgs in
#print axioms FiberedLpProofs.fibered_lp_optimality_of_cs

/-- info: 'FiberedLpProofs.fibered_lp_cs_of_zero_gap' depends on axioms: [propext] -/
#guard_msgs in
#print axioms FiberedLpProofs.fibered_lp_cs_of_zero_gap

/-- info: 'FiberedLpProofs.fibered_lp_dual_monotone_C' does not depend on any axioms -/
#guard_msgs in
#print axioms FiberedLpProofs.fibered_lp_dual_monotone_C

/-- info: 'FiberedLpProofs.fibered_lp_dual_obj_nonneg' depends on axioms: [propext] -/
#guard_msgs in
#print axioms FiberedLpProofs.fibered_lp_dual_obj_nonneg

/-- info: 'FiberedLpProofs.fibered_bw16_e8_dual_tight' depends on axioms: [propext] -/
#guard_msgs in
#print axioms FiberedLpProofs.fibered_bw16_e8_dual_tight

/-- info: 'FiberedLpProofs.fibered_bw16_e8_primal_lower_bound' depends on axioms: [propext] -/
#guard_msgs in
#print axioms FiberedLpProofs.fibered_bw16_e8_primal_lower_bound

/-- info: 'FiberedLpProofs.fibered_a3_obstruction_gt_one' depends on axioms: [propext] -/
#guard_msgs in
#print axioms FiberedLpProofs.fibered_a3_obstruction_gt_one

/-- info: 'FiberedLpProofs.fibered_a3_no_primal_le_one' depends on axioms: [propext] -/
#guard_msgs in
#print axioms FiberedLpProofs.fibered_a3_no_primal_le_one

/-- info: 'FiberedLpProofs.fibered_nonvacuity_witness' does not depend on any axioms -/
#guard_msgs in
#print axioms FiberedLpProofs.fibered_nonvacuity_witness

/-- info: 'FiberedLpProofs.fibered_mutant_01_forbidden_support_disproved' does not depend on any axioms -/
#guard_msgs in
#print axioms FiberedLpProofs.fibered_mutant_01_forbidden_support_disproved

/-- info: 'FiberedLpProofs.fibered_mutant_02_neg_spectrum_disproved' does not depend on any axioms -/
#guard_msgs in
#print axioms FiberedLpProofs.fibered_mutant_02_neg_spectrum_disproved

/-- info: 'FiberedLpProofs.fibered_mutant_03_pos_on_C_disproved' does not depend on any axioms -/
#guard_msgs in
#print axioms FiberedLpProofs.fibered_mutant_03_pos_on_C_disproved
