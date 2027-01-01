import Mathlib

namespace DecimalDigitMultinomial

def ds (p n : ℕ) : ℕ := (Nat.digits p n).sum

def gapWeight (d : ℕ) : ℕ :=
  if d = 4 ∨ d = 8 then 0 else d

def denominator (digits : List ℕ) : ℕ :=
  (digits.map Nat.factorial).prod

def coefficient (digits : List ℕ) : ℕ :=
  digits.sum.factorial / denominator digits

private theorem denominator_pos (digits : List ℕ) :
    0 < denominator digits := by
  unfold denominator
  induction digits with
  | nil => decide
  | cons d digits ih =>
    simpa only [List.map_cons, List.prod_cons] using Nat.mul_pos (Nat.factorial_pos d) ih

private theorem denominator_dvd (digits : List ℕ) :
    denominator digits ∣ digits.sum.factorial := by
  unfold denominator
  induction digits with
  | nil => decide
  | cons d digits ih =>
    simp only [List.sum_cons, List.map_cons, List.prod_cons]
    have h := Nat.factorial_mul_factorial_dvd_factorial (show d ≤ d+digits.sum by omega)
    simp only [Nat.add_sub_cancel_left] at h
    exact (Nat.mul_dvd_mul_left _ ih).trans h

private theorem denominator_val (p : ℕ) (digits : List ℕ) :
    (denominator digits).factorization p =
      (digits.map (fun d => d.factorial.factorization p)).sum := by
  induction digits with
  | nil => simp [denominator]
  | cons d digits ih =>
    change (d.factorial * denominator digits).factorization p =
      d.factorial.factorization p + (digits.map (fun d => d.factorial.factorization p)).sum
    rw [Nat.factorization_mul (Nat.factorial_ne_zero d)
      (denominator_pos digits).ne', Finsupp.add_apply, ih]

private theorem fact_legendre (p : ℕ) (hp : p.Prime) (n : ℕ) :
    (p-1) * n.factorial.factorization p + ds p n = n := by
  have := Fact.mk hp
  rw [Nat.factorization_def _ hp, sub_one_mul_padicValNat_factorial]
  exact Nat.sub_add_cancel (Nat.digit_sum_le p n)

private theorem local_digit (d : ℕ) (hd : d < 10) :
    gapWeight d + 12*d.factorial.factorization 2 ≤
      9*d + 12*d.factorial.factorization 5 := by
  have check : ∀ d : Fin 10, gapWeight d.val + 12*d.val.factorial.factorization 2 ≤
      9*d.val + 12*d.val.factorial.factorization 5 := by decide +kernel
  exact check ⟨d,hd⟩

theorem exceptional_weight_le (digits : List ℕ) (hds : ∀ d ∈ digits, d < 10) :
    (digits.map gapWeight).sum + 12*(denominator digits).factorization 2 ≤
      9*digits.sum + 12*(denominator digits).factorization 5 := by
  rw [denominator_val, denominator_val]
  induction digits with
  | nil => decide
  | cons d digits ih =>
    have hd := local_digit d (hds d (by simp))
    have hi := ih (fun x hx => hds x (by simp [hx]))
    simp only [List.map_cons, List.sum_cons]
    omega

/-- If two-adic valuation is no larger than five-adic valuation, almost
all digit weight comes from 4 and 8, with an explicit logarithmic defect. -/
theorem rare_two_adic_branch (digits : List ℕ) (hds : ∀ d ∈ digits, d < 10)
    (hval : (coefficient digits).factorization 2 ≤ (coefficient digits).factorization 5) :
    (digits.map gapWeight).sum + 3*ds 5 digits.sum ≤ 12*ds 2 digits.sum := by
  have hmult : coefficient digits * denominator digits = digits.sum.factorial :=
    Nat.div_mul_cancel (denominator_dvd digits)
  have hpos : coefficient digits ≠ 0 := by
    intro hzero
    rw [hzero, zero_mul] at hmult
    exact Nat.factorial_ne_zero _ hmult.symm
  have ha (p : ℕ) :
      (coefficient digits).factorization p + (denominator digits).factorization p =
        digits.sum.factorial.factorization p := by
    rw [← hmult, Nat.factorization_mul hpos (denominator_pos digits).ne', Finsupp.add_apply]
  have h2 := fact_legendre 2 Nat.prime_two digits.sum
  have h5 := fact_legendre 5 (by decide) digits.sum
  have hb := exceptional_weight_le digits hds
  have ha2 := ha 2
  have ha5 := ha 5
  omega

end DecimalDigitMultinomial

#print axioms DecimalDigitMultinomial.rare_two_adic_branch
