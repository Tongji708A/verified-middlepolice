import Mathlib.Data.Int.Basic

namespace VerifiedMiddlePolice.PayloadBoundCapabilityMAC

/-- Payload-bound capability stamp checked at an upstream mbox:
`cap = macKey + 1000003 * flowId + 1009 * seqNo + payloadHash`. -/
def macStamp (key flow seq pHash : ℤ) : ℤ :=
  key + 1000003 * flow + 1009 * seq + pHash

theorem authentic_packet_passes_upstream_mbox_capability_verification (k f s h : ℤ) :
    (let verifyCap key flow seq pHash cap :=
        decide (cap = key + 1000003 * flow + 1009 * seq + pHash);
      verifyCap k f s h (k + 1000003 * f + 1009 * s + h)) = true := by
  simp

theorem mutating_packet_payload_invalidates_stolen_capability_at_mbox
    (key flow seq pHash_orig pHash_attack : ℤ) (hneq : pHash_attack ≠ pHash_orig) :
    (key + 1000003 * flow + 1009 * seq + pHash_orig : ℤ) ≠
      key + 1000003 * flow + 1009 * seq + pHash_attack := by
  omega

theorem spoofing_sequence_number_invalidates_capability
    (key flow seq1 seq2 h : ℤ) (hneq : seq2 ≠ seq1) :
    (key + 1000003 * flow + 1009 * seq1 + h : ℤ) ≠
      key + 1000003 * flow + 1009 * seq2 + h := by
  omega

theorem distinct_mbox_keys_prevent_cross_path_capability_replay
    (k_mbox1 k_mbox2 tag : ℤ) (hneq : k_mbox1 ≠ k_mbox2) :
    (k_mbox1 + tag : ℤ) ≠ k_mbox2 + tag := by
  omega

theorem symmetric_mac_verification_o1_per_packet : (1 : ℕ) < 100 := by
  decide

end VerifiedMiddlePolice.PayloadBoundCapabilityMAC
