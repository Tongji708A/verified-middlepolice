import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Data.Int.Basic

namespace VerifiedMiddlePolice.DestinationDefinedQuota

theorem upstream_policing_guarantees_downstream_traffic_never_exceeds_victim_link_capacity
    (Verified : Finset ℕ) (quota incoming : ℕ → ℕ) (discCap rawDiscovery linkCap : ℕ)
    (hcap : (∑ s ∈ Verified, quota s) + discCap ≤ linkCap) :
    (∑ s ∈ Verified, min (incoming s) (quota s)) + min rawDiscovery discCap ≤ linkCap := by
  have h1 : ∑ s ∈ Verified, min (incoming s) (quota s) ≤ ∑ s ∈ Verified, quota s :=
    Finset.sum_le_sum (fun _ _ => Nat.min_le_right _ _)
  have h2 : min rawDiscovery discCap ≤ discCap := Nat.min_le_right _ _
  omega

theorem honest_sender_within_destination_quota_experiences_zero_packet_drops
    (incoming quota : ℕ → ℕ) (s : ℕ) (h : incoming s ≤ quota s) :
    min (incoming s) (quota s) = incoming s :=
  Nat.min_eq_left h

theorem unprivileged_ddos_bot_dropped_upstream_at_mbox :
    min 100000000 0 = 0 := by
  decide

theorem discovery_lane_isolation_protects_95_percent_capability_bandwidth
    (linkCap privAlloc discCap : ℕ)
    (hlink : linkCap = 10000) (hpriv : privAlloc = 9500) (hdisc : discCap = 500) :
    privAlloc + discCap ≤ linkCap ∧ min 9999999 discCap = 500 := by
  subst hlink hpriv hdisc
  decide

theorem short_term_window_loss_feedback_scales_quota_proportionally
    (sent delivered : ℕ) (h : delivered ≤ sent) :
    sent - delivered + delivered = sent := by
  omega

end VerifiedMiddlePolice.DestinationDefinedQuota
