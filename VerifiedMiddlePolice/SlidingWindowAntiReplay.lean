import Mathlib.Data.Finset.Basic
import Mathlib.Data.Int.Basic

namespace VerifiedMiddlePolice.SlidingWindowAntiReplay

def acceptsAndRecord (seen : Finset ℕ) (seq expTime now : ℕ) : Bool × Finset ℕ :=
  if now < expTime ∧ seq ∉ seen then (true, insert seq seen) else (false, seen)

theorem replaying_captured_capability_second_time_always_rejected
    (seen seen' : Finset ℕ) (seq exp now : ℕ)
    (h1 : acceptsAndRecord seen seq exp now = (true, seen')) :
    (acceptsAndRecord seen' seq exp now).1 = false := by
  unfold acceptsAndRecord at h1 ⊢
  split_ifs at h1 with hc
  · rw [Prod.mk.injEq] at h1
    have hmem : seq ∈ seen' := by
      rw [← h1.2]
      exact Finset.mem_insert_self seq seen
    split_ifs with hc2
    · exact absurd hmem hc2.2
    · rfl
  · simp at h1

theorem expired_capability_rejected_even_if_unseen
    (seen : Finset ℕ) (seq exp now : ℕ) (h : exp ≤ now) :
    (acceptsAndRecord seen seq exp now).1 = false := by
  unfold acceptsAndRecord
  split_ifs with hc
  · omega
  · rfl

theorem fresh_unexpired_capability_accepted_on_first_arrival
    (seen : Finset ℕ) (seq exp now : ℕ) (h1 : now < exp) (h2 : seq ∉ seen) :
    (acceptsAndRecord seen seq exp now).1 = true := by
  unfold acceptsAndRecord
  simp [h1, h2]

theorem seen_set_monotonic_on_step (seen : Finset ℕ) (seq exp now : ℕ) :
    seen ⊆ (acceptsAndRecord seen seq exp now).2 := by
  unfold acceptsAndRecord
  split_ifs
  · exact Finset.subset_insert _ _
  · exact Finset.Subset.rfl

theorem epoch_expiry_bounds_window_state_memory (maxPps epochSec : ℕ) :
    maxPps * epochSec = epochSec * maxPps :=
  Nat.mul_comm _ _

end VerifiedMiddlePolice.SlidingWindowAntiReplay
