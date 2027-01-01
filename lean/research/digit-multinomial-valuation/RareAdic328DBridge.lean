import Target
import RareAdic328D

namespace DecimalDigitMultinomial

private theorem list_multinomial_mul_denominator (digits : List ℕ) :
    digits.multinomial * denominator digits = digits.sum.factorial := by
  induction digits with
  | nil => decide
  | cons d ds ih =>
    simp only [List.multinomial_cons, denominator, List.map_cons, List.prod_cons, List.sum_cons]
    change (Nat.choose (d+ds.sum) d * ds.multinomial) * (d.factorial * denominator ds) =
      (d+ds.sum).factorial
    calc
      _ = Nat.choose (d+ds.sum) d * d.factorial * (ds.multinomial * denominator ds) := by ring
      _ = _ := by
        rw [ih]
        simpa only [Nat.add_sub_cancel_left] using
          Nat.choose_mul_factorial_mul_factorial (Nat.le_add_right d ds.sum)

private theorem frozen_coefficient_eq (n : ℕ) :
    digitCoefficient n = coefficient (Nat.digits 10 n) := by
  unfold digitCoefficient coefficient
  rw [← list_multinomial_mul_denominator]
  symm
  apply Nat.mul_div_cancel
  simp only [denominator]
  exact List.prod_pos (by
    intro k hk
    obtain ⟨d, _, rfl⟩ := List.mem_map.mp hk
    exact Nat.factorial_pos d)

/-- The small-two-adic branch bound for the exact frozen coefficient. -/
theorem frozen_rare_two_adic_branch (n : ℕ)
    (hval : (digitCoefficient n).factorization 2 ≤ (digitCoefficient n).factorization 5) :
    ((Nat.digits 10 n).map gapWeight).sum + 3*ds 5 (ds 10 n) ≤ 12*ds 2 (ds 10 n) := by
  rw [frozen_coefficient_eq] at hval
  exact rare_two_adic_branch (Nat.digits 10 n) (fun _ hd => Nat.digits_lt_base (by decide) hd) hval

/-- In particular, a frozen-target fixed point in this valuation branch
obeys the same digit-weight bound with the number's own factorization. -/
theorem fixed_point_rare_two_adic_branch (n : ℕ) (hfixed : digitCoefficient n = n)
    (hval : n.factorization 2 ≤ n.factorization 5) :
    ((Nat.digits 10 n).map gapWeight).sum + 3*ds 5 (ds 10 n) ≤ 12*ds 2 (ds 10 n) :=
  frozen_rare_two_adic_branch n (by simpa only [hfixed] using hval)

end DecimalDigitMultinomial

#print axioms DecimalDigitMultinomial.frozen_rare_two_adic_branch
#print axioms DecimalDigitMultinomial.fixed_point_rare_two_adic_branch
