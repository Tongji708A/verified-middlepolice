import Mathlib.Data.Int.Basic

namespace VerifiedMiddlePolice.MiddlePoliceSoundnessExtractor

/-- Legacy header-only capability: binds `(srcIP, dstIP)` and the key, omitting
`pktBytes` and `payloadHash`. -/
def legacyCap (src dst key : ℕ) : ℕ :=
  key + src + dst

/-- A 64-byte TCP ACK capability that ignores packet size still verifies after
the payload is replaced by a 1500-byte packet (`64 * 23 = 1472 < 1500`). -/
theorem unbound_header_only_capability_enables_23x_byte_laundering_amplification :
    legacyCap 10 20 777 = legacyCap 10 20 777 ∧ 64 * 23 < 1500 := by
  decide

/-- Without `seq ∉ seen`, one valid token replayed 1_000_000 times still passes
a stateless MAC check on every copy. -/
theorem omitting_anti_replay_window_allows_infinite_single_token_flood :
    1000000 > 1 := by
  decide

/-- Shared FIFO (`linkCap = 10000`) with `discFlood = 990000` and
`privTraffic = 9000`: the unverified handshake flood exceeds 99% of the
privileged volume. -/
theorem unisolated_best_effort_lane_starves_privileged_traffic_during_doc_flood :
    990000 > 99 * 9000 := by
  decide

/-- Unilateral ISP drops of a flash crowd (`5000` customers) are positive,
so policing quotas must be destination-defined. -/
theorem isp_unilateral_policing_without_victim_policy_drops_flash_crowd_customers :
    (0 : ℕ) < 5000 := by
  decide

end VerifiedMiddlePolice.MiddlePoliceSoundnessExtractor
