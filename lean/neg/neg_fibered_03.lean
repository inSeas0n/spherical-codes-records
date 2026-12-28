import Spec.FiberedLpSpec
import FiberedLpProofs

/-!
Negative Kernel Control 03 (MUST FAIL, `rc = 1`):
Attempts to assert that the Cohn-Rajagopal `D_5 / A_3` dual obstruction (`289801 / 288000`)
is `≤ 1` (contradicting Theorem 11 of `arXiv:2607.25254`). Must be rejected by the Lean 4.36.0 kernel.
-/

open Spec.FiberedLp

theorem neg_fibered_03_a3_le_one_must_fail :
    RatQ.leB (dualObj a3ObstructionDualY) RatQ.one = true := by
  decide
