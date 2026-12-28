import Spec.FiberedLpSpec
import FiberedLpProofs

/-!
Negative Kernel Control 02 (MUST FAIL, `rc = 1`):
Attempts to assert that Mutant 2 (`mutantNegSpectrumDualY / Mu`, negative Fourier mode `y_2 = -1/2`)
is dual-feasible on `bw16E8Inst`. Must be rejected by the Lean 4.36.0 kernel.
-/

open Spec.FiberedLp

theorem neg_fibered_02_neg_spectrum_must_fail :
    dualFeasibleB bw16E8Inst mutantNegSpectrumDualY mutantNegSpectrumDualMu = true := by
  decide
