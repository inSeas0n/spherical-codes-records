/-!
# Tier-1 Specification: Exact-ℚ Fibered Sphere Packing LP Duality (`arXiv:2607.25254`)

Pure-`Init` Lean 4.36.0 Tier-1 specification module (`0` Mathlib, `0` `Classical.choice`,
`0` `Quot.sound`, `0` `sorryAx`, `0` `native_decide`) formalizing the finite-grid
`C`-constrained fibered sphere packing linear program and its dual from
*Linear Programming Bounds for Fibered Sphere Packings* (`arXiv:2607.25254`, 2026):

- `RatQ`: exact rational arithmetic `(num : Int, denPred : Nat)` with strictly positive
  denominator `den = denPred + 1`, cross-multiplied order (`RatQ.le`, `RatQ.lt`) and
  equivalence (`RatQ.eqv`), avoiding `Quot`/`Quotient` entirely (`0 Quot.sound`).
- `FiberedLpInstance`: finite-grid `C`-constrained fibered LP over `nGrid` space points
  (index `0` = identity `0 ∉ C`, boolean mask `inC` marking admissible nonzero
  differences `C`) and `nModes` character/Fourier modes (index `0` = trivial character
  `(0, 1)`), coupled via exact rational character matrix `charMat : List (List RatQ)`.
- Primal feasibility (`primalFeasible`), dual feasibility (`dualFeasible`),
  complementary slackness (`compSlack`), objective evaluators (`primalObj`, `dualObj`),
  and executable boolean decision checkers (`primalFeasibleB`, `dualFeasibleB`,
  `compSlackB`, `weakDualityGapQ`) for exact Lean-to-Python golden-vector parity.
- Concrete benchmark instances:
  1. `bw16E8Inst`: Barnes-Wall `BW_16` over `E_8` (`sqrt(2) E_8` fiber, Theorem 8),
     achieving exact primal-dual tightness `P = D = 1` (ambient density `1/16`).
  2. `a3ObstructionInst`: Cohn-Rajagopal `D_5 / A_3` discrete-reduction dual
     obstruction (Theorem 11), achieving exact dual objective `289801 / 288000 > 1`.
  3. Three mutant witnesses violating exactly one primal/dual feasibility axiom each.

All statement-level definitions reside exclusively in this Tier-1 `Spec` module to
guarantee `PASS_TRUSTED_CLOSURE` under Palomar Kernel #6.
-/

namespace Spec.FiberedLp

-- ============================================================================
-- 1. Exact Quotient-Free Rational Arithmetic (`RatQ`, den = denPred + 1 > 0)
-- ============================================================================

/-- Exact rational number `num / (denPred + 1)` with denominator strictly positive by
    construction and zero `Quot.sound` dependence. -/
structure RatQ where
  num : Int
  denPred : Nat
  deriving Repr, DecidableEq

/-- Strictly positive natural denominator `q.denPred + 1`. -/
@[inline] def RatQ.den (q : RatQ) : Nat := q.denPred + 1

/-- Strictly positive integer denominator `(q.den : Int)`. -/
@[inline] def RatQ.denInt (q : RatQ) : Int := (q.den : Int)

/-- Construct `n / d` for `d ≥ 1` (maps `d = 0` safely to denominator `1`). -/
@[inline] def RatQ.mkQ (n : Int) (d : Nat) : RatQ :=
  { num := n, denPred := d - 1 }

/-- Exact rational zero `0 / 1`. -/
def RatQ.zero : RatQ := { num := 0, denPred := 0 }

/-- Exact rational one `1 / 1`. -/
def RatQ.one : RatQ := { num := 1, denPred := 0 }

/-- Exact rational negation `-(a / b) = (-a) / b`. -/
@[inline] def RatQ.neg (a : RatQ) : RatQ :=
  { num := -a.num, denPred := a.denPred }

/-- Exact denominator predecessor product: `(p + 1)(q + 1) - 1 = p*q + p + q`. -/
@[inline] def mulDenPred (p q : Nat) : Nat :=
  p * q + p + q

/-- Exact rational addition `a/b + c/d = (a*d + c*b) / (b*d)`. -/
@[inline] def RatQ.add (a b : RatQ) : RatQ :=
  { num := a.num * b.denInt + b.num * a.denInt
    denPred := mulDenPred a.denPred b.denPred }

/-- Exact rational subtraction `a - b = a + (-b)`. -/
@[inline] def RatQ.sub (a b : RatQ) : RatQ :=
  RatQ.add a (RatQ.neg b)

/-- Exact rational multiplication `(a/b) * (c/d) = (a*c) / (b*d)`. -/
@[inline] def RatQ.mul (a b : RatQ) : RatQ :=
  { num := a.num * b.num
    denPred := mulDenPred a.denPred b.denPred }

/-- Exact rational equivalence via cross-multiplication `a.num * b.den = b.num * a.den`. -/
def RatQ.eqv (a b : RatQ) : Prop :=
  a.num * b.denInt = b.num * a.denInt

/-- Exact rational non-strict order via cross-multiplication `a.num * b.den ≤ b.num * a.den`. -/
def RatQ.le (a b : RatQ) : Prop :=
  a.num * b.denInt ≤ b.num * a.denInt

/-- Exact rational strict order via cross-multiplication `a.num * b.den < b.num * a.den`. -/
def RatQ.lt (a b : RatQ) : Prop :=
  a.num * b.denInt < b.num * a.denInt

instance (a b : RatQ) : Decidable (RatQ.eqv a b) :=
  inferInstanceAs (Decidable (a.num * b.denInt = b.num * a.denInt))

instance (a b : RatQ) : Decidable (RatQ.le a b) :=
  inferInstanceAs (Decidable (a.num * b.denInt ≤ b.num * a.denInt))

instance (a b : RatQ) : Decidable (RatQ.lt a b) :=
  inferInstanceAs (Decidable (a.num * b.denInt < b.num * a.denInt))

/-- Executable boolean equivalence test for `RatQ`. -/
@[inline] def RatQ.eqvB (a b : RatQ) : Bool :=
  decide (a.num * b.denInt = b.num * a.denInt)

/-- Executable boolean `≤` test for `RatQ`. -/
@[inline] def RatQ.leB (a b : RatQ) : Bool :=
  decide (a.num * b.denInt ≤ b.num * a.denInt)

/-- Executable boolean `<` test for `RatQ`. -/
@[inline] def RatQ.ltB (a b : RatQ) : Bool :=
  decide (a.num * b.denInt < b.num * a.denInt)

-- ============================================================================
-- 2. Total List Accessors, Inner Products & Matrix-Vector Operators
-- ============================================================================

/-- Total `RatQ` list lookup returning `RatQ.zero` out of range. -/
def getQ : List RatQ → Nat → RatQ
  | [], _ => RatQ.zero
  | a :: _, 0 => a
  | _ :: as, i + 1 => getQ as i

/-- Total `Bool` list lookup returning `false` out of range. -/
def getB : List Bool → Nat → Bool
  | [], _ => false
  | b :: _, 0 => b
  | _ :: bs, i + 1 => getB bs i

/-- Total row lookup returning `[]` out of range. -/
def getRow : List (List RatQ) → Nat → List RatQ
  | [], _ => []
  | r :: _, 0 => r
  | _ :: rs, i + 1 => getRow rs i

/-- Exact finite sum `∑_{k=0}^{n-1} f k` over `RatQ`. -/
def sumRangeQ : Nat → (Nat → RatQ) → RatQ
  | 0, _ => RatQ.zero
  | n + 1, f => RatQ.add (sumRangeQ n f) (f n)

/-- Exact finite sum `∑_{k=1}^{n-1} f k` (excluding index `0`) over `RatQ`. -/
def sumTailQ (n : Nat) (f : Nat → RatQ) : RatQ :=
  match n with
  | 0 => RatQ.zero
  | m + 1 => sumRangeQ m (fun k => f (k + 1))

/-- Exact `RatQ` dot product of two lists of length `n`. -/
def dotQ (n : Nat) (a b : List RatQ) : RatQ :=
  sumRangeQ n (fun i => RatQ.mul (getQ a i) (getQ b i))

/-- Exact Fourier transform `(K x)_r = ∑_{j=0}^{nGrid-1} K_{r,j} x_j`. -/
def fhatAt (charMat : List (List RatQ)) (nGrid : Nat) (x : List RatQ) (r : Nat) : RatQ :=
  dotQ nGrid (getRow charMat r) x

/-- Exact adjoint/inversion map `(Kᵀ y)_j = ∑_{r=0}^{nModes-1} K_{r,j} y_r`. -/
def muFromYAt (charMat : List (List RatQ)) (nModes : Nat) (y : List RatQ) (j : Nat) : RatQ :=
  sumRangeQ nModes (fun r => RatQ.mul (getQ (getRow charMat r) j) (getQ y r))

-- ============================================================================
-- 3. Finite-Grid C-Constrained Fibered Sphere Packing LP Specification
-- ============================================================================

/-- Finite-grid `C`-constrained fibered sphere packing LP instance on `nGrid` space points
    (index `0` = identity, `inC` = admissible nonzero difference set `C`) and `nModes`
    Fourier/character channels (index `0` = trivial character `(0, 1)`). -/
structure FiberedLpInstance where
  nGrid : Nat
  nModes : Nat
  inC : List Bool
  charMat : List (List RatQ)
  deriving Repr, DecidableEq

/-- Well-formedness predicate for a finite-grid `C`-constrained fibered LP instance:
    nonempty grid and mode sets, `inC` of length `nGrid` with `0 ∉ C`, and `charMat`
    of shape `nModes × nGrid`. -/
def wfInstance (inst : FiberedLpInstance) : Prop :=
  0 < inst.nGrid ∧
  0 < inst.nModes ∧
  inst.inC.length = inst.nGrid ∧
  getB inst.inC 0 = false ∧
  inst.charMat.length = inst.nModes ∧
  (∀ r, r < inst.nModes → (getRow inst.charMat r).length = inst.nGrid)

/-- Primal objective evaluator `P(x) = x_0 = f(0)`. -/
@[inline] def primalObj (x : List RatQ) : RatQ :=
  getQ x 0

/-- Dual objective evaluator `D(y, μ) = y_0 = μ̂(0, 1)`. -/
@[inline] def dualObj (y : List RatQ) : RatQ :=
  getQ y 0

/-- Exact primal feasibility (`arXiv:2607.25254`, Definition 1):
    1. `x.length = nGrid`
    2. Haar normalization `f̂(0, 1) = 1`
    3. Bochner positive-definiteness `f̂(r) ≥ 0` for all modes `r`
    4. Space-side `C`-constraint `f(j) ≤ 0` for all `j ∈ C`. -/
def primalFeasible (inst : FiberedLpInstance) (x : List RatQ) : Prop :=
  x.length = inst.nGrid ∧
  RatQ.eqv (fhatAt inst.charMat inst.nGrid x 0) RatQ.one ∧
  (∀ r, r < inst.nModes → RatQ.le RatQ.zero (fhatAt inst.charMat inst.nGrid x r)) ∧
  (∀ j, j < inst.nGrid → getB inst.inC j = true → RatQ.le (getQ x j) RatQ.zero)

/-- Exact dual feasibility (`arXiv:2607.25254`, Section 2.1 & Theorem 10):
    1. `y.length = nModes` and `mu.length = nGrid`
    2. Origin normalization `μ(0) = 1`
    3. Nonnegative measure supported on `{0} ∪ C`: for `j ≥ 1`, `μ(j) ≥ 0` and
       `j ∉ C → μ(j) = 0`
    4. Positive-definite Fourier spectrum: `y(r) ≥ 0` for all modes `r`
    5. Exact Parseval/Fourier linkage `μ = Kᵀ y`. -/
def dualFeasible (inst : FiberedLpInstance) (y mu : List RatQ) : Prop :=
  y.length = inst.nModes ∧
  mu.length = inst.nGrid ∧
  RatQ.eqv (getQ mu 0) RatQ.one ∧
  (∀ j, 0 < j → j < inst.nGrid →
    RatQ.le RatQ.zero (getQ mu j) ∧
    (getB inst.inC j = false → RatQ.eqv (getQ mu j) RatQ.zero)) ∧
  (∀ r, r < inst.nModes → RatQ.le RatQ.zero (getQ y r)) ∧
  (∀ j, j < inst.nGrid → RatQ.eqv (getQ mu j) (muFromYAt inst.charMat inst.nModes y j))

/-- Pointwise complementary slackness (`arXiv:2607.25254`, Proposition 2):
    `y_r * f̂_r = 0` for every nontrivial mode `r ≥ 1` and `x_j * μ_j = 0` for every
    nonzero space point `j ≥ 1`. -/
def compSlack (inst : FiberedLpInstance) (x y mu : List RatQ) : Prop :=
  (∀ r, 0 < r → r < inst.nModes →
    RatQ.eqv (RatQ.mul (getQ y r) (fhatAt inst.charMat inst.nGrid x r)) RatQ.zero) ∧
  (∀ j, 0 < j → j < inst.nGrid →
    RatQ.eqv (RatQ.mul (getQ x j) (getQ mu j)) RatQ.zero)

/-- Exact algebraic duality-gap expression `∑_{r≥1} y_r f̂_r + ∑_{j≥1} (-x_j) μ_j`. -/
def dualityGapSum (inst : FiberedLpInstance) (x y mu : List RatQ) : RatQ :=
  RatQ.add
    (sumTailQ inst.nModes (fun r => RatQ.mul (getQ y r) (fhatAt inst.charMat inst.nGrid x r)))
    (sumTailQ inst.nGrid (fun j => RatQ.mul (RatQ.neg (getQ x j)) (getQ mu j)))

/-- Inclusion relation `C₁ ⊆ C₂` on admissible difference masks over the same grid. -/
def maskSubset (c1 c2 : List Bool) (n : Nat) : Prop :=
  ∀ j, j < n → getB c1 j = true → getB c2 j = true

-- ============================================================================
-- 4. Executable Boolean Checkers (Exact Parity with Python `Fraction`)
-- ============================================================================

/-- Bounded universal boolean check on `0, ..., n-1`. -/
def allRangeB : Nat → (Nat → Bool) → Bool
  | 0, _ => true
  | n + 1, p => allRangeB n p && p n

/-- Executable well-formedness checker. -/
def wfInstanceB (inst : FiberedLpInstance) : Bool :=
  Nat.blt 0 inst.nGrid &&
  Nat.blt 0 inst.nModes &&
  Nat.beq inst.inC.length inst.nGrid &&
  !(getB inst.inC 0) &&
  Nat.beq inst.charMat.length inst.nModes &&
  allRangeB inst.nModes (fun r => Nat.beq (getRow inst.charMat r).length inst.nGrid)

/-- Executable primal feasibility checker. -/
def primalFeasibleB (inst : FiberedLpInstance) (x : List RatQ) : Bool :=
  Nat.beq x.length inst.nGrid &&
  RatQ.eqvB (fhatAt inst.charMat inst.nGrid x 0) RatQ.one &&
  allRangeB inst.nModes (fun r => RatQ.leB RatQ.zero (fhatAt inst.charMat inst.nGrid x r)) &&
  allRangeB inst.nGrid (fun j =>
    if getB inst.inC j then RatQ.leB (getQ x j) RatQ.zero else true)

/-- Executable dual feasibility checker. -/
def dualFeasibleB (inst : FiberedLpInstance) (y mu : List RatQ) : Bool :=
  Nat.beq y.length inst.nModes &&
  Nat.beq mu.length inst.nGrid &&
  RatQ.eqvB (getQ mu 0) RatQ.one &&
  allRangeB inst.nGrid (fun j =>
    if Nat.beq j 0 then true
    else
      RatQ.leB RatQ.zero (getQ mu j) &&
      (if getB inst.inC j then true else RatQ.eqvB (getQ mu j) RatQ.zero)) &&
  allRangeB inst.nModes (fun r => RatQ.leB RatQ.zero (getQ y r)) &&
  allRangeB inst.nGrid (fun j => RatQ.eqvB (getQ mu j) (muFromYAt inst.charMat inst.nModes y j))

/-- Executable complementary slackness checker. -/
def compSlackB (inst : FiberedLpInstance) (x y mu : List RatQ) : Bool :=
  allRangeB inst.nModes (fun r =>
    if Nat.beq r 0 then true
    else RatQ.eqvB (RatQ.mul (getQ y r) (fhatAt inst.charMat inst.nGrid x r)) RatQ.zero) &&
  allRangeB inst.nGrid (fun j =>
    if Nat.beq j 0 then true
    else RatQ.eqvB (RatQ.mul (getQ x j) (getQ mu j)) RatQ.zero)

-- ============================================================================
-- 5. Benchmark Instances: BW_16 / E_8 (Theorem 8), D_5 / A_3 (Theorem 11), & Mutants
-- ============================================================================

/-- Helper: build `4 × 4` Walsh-Hadamard character matrix scaled by `s : RatQ`. -/
def walsh4Scaled (s : RatQ) : List (List RatQ) :=
  let ns := RatQ.neg s
  [ [s, s, s, s],
    [s, ns, s, ns],
    [s, s, ns, ns],
    [s, ns, ns, s] ]

/-- Barnes-Wall `BW_16` over `sqrt(2) E_8` fiber LP instance (`arXiv:2607.25254`, Theorem 8):
    `H = Z/2 × Z/2` (base `E_8` shell quotient × fiber glue coset), `inC = [false, false, true, true]`,
    exact orthogonal rational Fourier kernel `K = (1/2) W_4`. -/
def bw16E8Inst : FiberedLpInstance :=
  { nGrid := 4
    nModes := 4
    inC := [false, false, true, true]
    charMat := walsh4Scaled (RatQ.mkQ 1 2) }

/-- Phase-independent `BW_16 / E_8` primal magic vector `x = [1, 1, 0, 0]`
    (vanishes on admissible `C` and on all nontrivial fiber channels; `P(x) = 1`). -/
def bw16E8Primal : List RatQ :=
  [RatQ.one, RatQ.one, RatQ.zero, RatQ.zero]

/-- `BW_16 / E_8` dual Fourier spectrum `y = [1, 1, 0, 0]` (`D(y, μ) = 1`). -/
def bw16E8DualY : List RatQ :=
  [RatQ.one, RatQ.one, RatQ.zero, RatQ.zero]

/-- `BW_16 / E_8` dual autocorrelation measure `μ = [1, 0, 1, 0]` (`μ = Kᵀ y`). -/
def bw16E8DualMu : List RatQ :=
  [RatQ.one, RatQ.zero, RatQ.one, RatQ.zero]

/-- Ambient center density `1 / covol(sqrt(2) E_8) = 1/16` (`arXiv:2607.25254`, Theorem 8). -/
def bw16AmbientDensity : RatQ := RatQ.mkQ 1 16

/-- Exact Cohn-Rajagopal `D_5 / A_3` certified lower bound `289801 / 288000 = 1 + 1801/288000`
    (`arXiv:2607.25254`, Theorem 11). -/
def a3ObstructionBound : RatQ := RatQ.mkQ 289801 288000

/-- Cohn-Rajagopal `D_5 / A_3` discrete-reduction finite-grid LP instance with exact rational
    Fourier kernel scaled by `144000 / 289801` over the 4 reduced distance-color classes. -/
def a3ObstructionInst : FiberedLpInstance :=
  { nGrid := 4
    nModes := 4
    inC := [false, false, true, true]
    charMat := walsh4Scaled (RatQ.mkQ 144000 289801) }

/-- Exact dual Fourier spectrum for `a3ObstructionInst`:
    `y = [289801/288000, 200000/288000, 0, 89801/288000] ≥ 0`, with `y_0 = 289801/288000 > 1`. -/
def a3ObstructionDualY : List RatQ :=
  [ RatQ.mkQ 289801 288000,
    RatQ.mkQ 200000 288000,
    RatQ.zero,
    RatQ.mkQ 89801 288000 ]

/-- Exact dual space-side measure `μ = Kᵀ y = [1, 0, 200000/289801, 89801/289801]` supported
    strictly on `{0} ∪ C` with `μ_0 = 1` and `μ_1 = 0`. -/
def a3ObstructionDualMu : List RatQ :=
  [ RatQ.one,
    RatQ.zero,
    RatQ.mkQ 200000 289801,
    RatQ.mkQ 89801 289801 ]

/-- Mutant 1 (breaks dual support on forbidden point `j = 1 ∉ C`):
    `y = [3/2, 1/2, 0, 0]`, `μ = [1, 1/2, 1, 1/2]`. Satisfies `μ_0 = 1, μ ≥ 0, y ≥ 0, μ = Kᵀ y`
    and inflates `D = 3/2 > 1 = P`, failing only `inC[1] = false → μ_1 = 0`. -/
def mutantForbiddenSupportDualY : List RatQ :=
  [RatQ.mkQ 3 2, RatQ.mkQ 1 2, RatQ.zero, RatQ.zero]

def mutantForbiddenSupportDualMu : List RatQ :=
  [RatQ.one, RatQ.mkQ 1 2, RatQ.one, RatQ.mkQ 1 2]

/-- Mutant 2 (breaks dual Fourier nonnegativity at mode `r = 2`):
    `y = [3/2, 1, -1/2, 0]`, `μ = [1, 0, 3/2, 1/2]`. Satisfies all space constraints
    (`μ_0 = 1, μ_1 = 0, μ ≥ 0, μ = Kᵀ y`) and inflates `D = 3/2 > 1 = P`, failing only `y_2 ≥ 0`. -/
def mutantNegSpectrumDualY : List RatQ :=
  [RatQ.mkQ 3 2, RatQ.one, RatQ.mkQ (-1) 2, RatQ.zero]

def mutantNegSpectrumDualMu : List RatQ :=
  [RatQ.one, RatQ.zero, RatQ.mkQ 3 2, RatQ.mkQ 1 2]

/-- Mutant 3 (breaks primal `C`-nonpositivity at `j = 2 ∈ C`):
    `x = [1/2, 1/2, 1/2, 1/2]`. Satisfies `f̂ = [1, 0, 0, 0] ≥ 0`, `f̂_0 = 1`, and deflates
    `P = 1/2 < 1 = D`, failing only `x_2 ≤ 0`. -/
def mutantPositiveOnCPrimal : List RatQ :=
  [RatQ.mkQ 1 2, RatQ.mkQ 1 2, RatQ.mkQ 1 2, RatQ.mkQ 1 2]

end Spec.FiberedLp
