import Mathlib

theorem pm187Tail : ∀ a q e : ℝ, 0 ≤ a → 0 ≤ q → a*q < 1 → 0 < e →
    ∃ B : ℕ, ∀ (α : Type) (I : Finset α) (s : α → ℕ),
      (∀ i ∈ I, B ≤ s i) →
      (∀ n : ℕ, ((I.filter (fun i => s i = n)).card : ℝ) ≤ a^n) →
      ∑ i ∈ I, q^(s i) ≤ e := by
  intro a q e ha hq haq he
  have hs := summable_geometric_of_lt_one (mul_nonneg ha hq) haq
  obtain ⟨J,hJ⟩ := summable_iff_vanishing_norm.mp hs e he
  refine ⟨J.sup id + 1, ?_⟩
  intro α I s hB hnum
  have hd : Disjoint (I.image s) J := by
    apply Finset.disjoint_left.mpr
    intro n hn h
    obtain ⟨i,hi,rfl⟩ := Finset.mem_image.mp hn
    exact (Nat.not_le_of_lt (hB i hi)) (Finset.le_sup (f := id) h)
  have htail := hJ (I.image s) hd
  rw [Real.norm_eq_abs] at htail
  calc
    ∑ i ∈ I, q^(s i) = ∑ n ∈ I.image s, ∑ i ∈ I.filter (fun i => s i = n), q^(s i) :=
      (Finset.sum_fiberwise_of_maps_to (fun i hi => Finset.mem_image_of_mem s hi) _).symm
    _ ≤ ∑ n ∈ I.image s, (a*q)^n := by
      apply Finset.sum_le_sum
      intro n _
      have heq : ∑ i ∈ I.filter (fun i => s i = n), q^(s i) =
          ∑ _i ∈ I.filter (fun i => s i = n), q^n :=
        Finset.sum_congr rfl (fun i hi => congrArg (q^·) (Finset.mem_filter.mp hi).2)
      rw [heq, Finset.sum_const, nsmul_eq_mul, mul_pow]
      exact mul_le_mul_of_nonneg_right (hnum n) (pow_nonneg hq _)
    _ ≤ e := (le_abs_self _).trans htail.le

theorem main_result : ∀ a q e : ℝ, 0 ≤ a → 0 ≤ q → a*q < 1 → 0 < e →
  ∃ B : ℕ, ∀ (α : Type) (I : Finset α) (s : α → ℕ),
    (∀ i ∈ I, B ≤ s i) →
    (∀ n : ℕ, ((I.filter (fun i => s i = n)).card : ℝ) ≤ a^n) →
    ∑ i ∈ I, q^(s i) ≤ e :=
by
  exact pm187Tail

#print axioms main_result
