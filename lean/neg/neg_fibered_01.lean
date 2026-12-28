import Spec.FiberedLpSpec
import FiberedLpProofs

/-!
Negative Kernel Control 01 (MUST FAIL, `rc = 1`):
Attempts to assert that Mutant 1 (`mutantForbiddenSupportDualY / Mu`, violating `j ∉ C → μ_j = 0`)
is dual-feasible on `bw16E8Inst`. Must be rejected by the Lean 4.36.0 kernel.
-/

open Spec.FiberedLp

theorem neg_fibered_01_forbidden_support_must_fail :
    dualFeasibleB bw16E8Inst mutantForbiddenSupportDualY mutantForbiddenSupportDualMu = true := by
  decide
