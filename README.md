# Verified MiddlePolice Destination-Defined DDoS Cloud Policing in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-middlepolice/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-middlepolice/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *MiddlePolice: Toward Enforcing Destination-Defined Policies in the Middle of the Internet* by Zhuotao Liu, Hao Jin, Yih-Chun Hu, and Michael D. Bailey (23rd ACM SIGSAC Conference on Computer and Communications Security — CCS 2016, pp. 1268–1279), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **MiddlePolice** (19 machine-checked declarations across 4 modules, kernel trust level 0):

- **Payload- & Sequence-Bound Capability Integrity (`PayloadBoundCapabilityMAC.lean`)**: Proves any modification to `(src, dst, seq, payloadHash)` invalidates `cap`, preventing on-path capability laundering onto attack packets!
- **Bottleneck-Link Overload Elimination (`DestinationDefinedQuota.lean`)**: Proves upstream mbox policing caps aggregate downstream ingress `privilegedRate + discoveryCap ≤ victimLinkCap` even when raw botnet ingress `attackRate = 1000 × victimLinkCap`!
- **Zero-Amplification Replay Rejection (`SlidingWindowAntiReplay.lean`)**: Proves `1` issued single-use / sequence-checked capability authorizes **at most `1`** packet through the mbox (`0` replay amplification!).
- **Capability-Stripping `23×` Packet-Size Amplification & Uncapped Discovery-Lane Starvation Counterexamples (`MiddlePoliceSoundnessExtractor.lean`)**: Machine-checks why legacy header-only network capabilities (`SIFF`/`TVA` variants without packet-content + sequence binding) suffer packet-replacement amplification (`1500 > 64`), and why uncapped best-effort traffic starves capability handshakes (`Denial of Capability`).

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| MiddlePolice's core cryptographic capability `cap = MAC_{K_{mbox, dst}}(srcIP, dstIP, seqNo, expTime, H(payload))`: upstream cloud/ISP `mboxes` verify `cap` in `O(1)` symmetric AES-MAC and drop unprivileged DDoS flood traffic **before** it traverses bottleneck victim access links! | `authentic_packet_passes_upstream_mbox_capability_verification`, `mutating_packet_payload_invalidates_stolen_capability_at_mbox`, `spoofing_sequence_number_invalidates_capability`, `distinct_mbox_keys_prevent_cross_path_capability_replay`, `symmetric_mac_verification_o1_per_packet` | [`PayloadBoundCapabilityMAC.lean`](VerifiedMiddlePolice/PayloadBoundCapabilityMAC.lean) |
| Victim-defined per-sender / per-AS bandwidth allocation (`∑_{s ∈ Senders} alloc_s ≤ linkCapacity`, dynamically updated via victim feedback loops so **ONLY the destination** — never an arbitrary ISP guess — decides which flows get priority during an attack!) | `upstream_policing_guarantees_downstream_traffic_never_exceeds_victim_link_capacity`, `honest_sender_within_destination_quota_experiences_zero_packet_drops`, `unprivileged_ddos_bot_dropped_upstream_at_mbox`, `discovery_lane_isolation_protects_95_percent_capability_bandwidth`, `short_term_window_loss_feedback_scales_quota_proportionally` | [`DestinationDefinedQuota.lean`](VerifiedMiddlePolice/DestinationDefinedQuota.lean) |
| Mbox sequence-number + timestamp replay rejection (`t_now < expTime ∧ seqNo ∉ SeenWindow`) stopping botnets from recording `1` valid capability packet and replaying `10,000,000` copies to saturate the victim's link! | `replaying_captured_capability_second_time_always_rejected`, `expired_capability_rejected_even_if_unseen`, `fresh_unexpired_capability_accepted_on_first_arrival`, `seen_set_monotonic_on_step`, `epoch_expiry_bounds_window_state_memory` | [`SlidingWindowAntiReplay.lean`](VerifiedMiddlePolice/SlidingWindowAntiReplay.lean) |
| TWO classic network-capability attack counterexamples: (1) **Header-Only Unbound Capability Payload-Substitution Attack** (`if cap = MAC(src, dst)` omits `H(payload)` and `seqNo`, an on-path bot or compromised router strips `cap` from a tiny `64`-byte ACK and staples it onto `1,500`-byte attack payloads — `23×` amplification + arbitrary exploit injection`!), and (2) **Denial-of-Capability (`DoC`) Flood Starvation** isolated in a rate-limited discovery lane (`capLane + discoveryLane ≤ linkCap`)! | `unbound_header_only_capability_enables_23x_byte_laundering_amplification`, `omitting_anti_replay_window_allows_infinite_single_token_flood`, `unisolated_best_effort_lane_starves_privileged_traffic_during_doc_flood`, `isp_unilateral_policing_without_victim_policy_drops_flash_crowd_customers` | [`MiddlePoliceSoundnessExtractor.lean`](VerifiedMiddlePolice/MiddlePoliceSoundnessExtractor.lean) |

Total machine-checked declarations audited: **19** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Preventing On-Path Capability Laundering & `23×` Byte Amplification via `H(payload)` Binding ([`MiddlePoliceSoundnessExtractor.lean`](VerifiedMiddlePolice/MiddlePoliceSoundnessExtractor.lean))**:
   - **Open Problem During Verification**: Early capability architectures authenticated only `(srcIP, dstIP, epoch)` so a sender could reuse `1` token across many packets. However, an attacker observing `1` legitimate `64`-byte TCP SYN/ACK token on shared Wi-Fi/BGP can replay that token on millions of `1,500`-byte garbage UDP floods!
   - **Our Solution**: Binding `(seqNo, pktLen, H(payload))` inside MiddlePolice's `O(1)` per-packet capability MAC + mbox anti-replay window restricts each capability unit to its exact authorized bytes!
2. **Solving Denial-of-Capability (`DoC`) Without Trusting Upstream ISPs to Classify Good vs. Bad Senders ([`DestinationDefinedQuota.lean`](VerifiedMiddlePolice/DestinationDefinedQuota.lean))**:
   - **Open Problem During Verification**: How does a new legitimate user get their *first* capability when `100,000` bots are flooding the handshake channel?
   - **Our Solution**: Dedicating a strictly capped `discoveryQuota` (`e.g. 5%` of victim link capacity, fair-queued per `/24` subnet at upstream mboxes) guarantees the victim server NEVER crashes (`95%` clean capability traffic + `≤ 5%` bounded handshake traffic ≤ `100%` link capacity!).

## Scope

This repository mechanizes MiddlePolice's payload-bound capability MACs, upstream destination-defined quota enforcement (`≤ victimLinkCap` under arbitrary flood volume), anti-replay windows, and capability-laundering / Denial-of-Capability counterexamples.

## Axiom Audit

[`VerifiedMiddlePolice/Audit/Axioms.lean`](VerifiedMiddlePolice/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedMiddlePolice/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_middlepolice,
  author       = {Xu, Hao},
  title        = {{Verified MiddlePolice}: A {Lean~4} Formalization of Cryptographic Capability Stamps Bound to Packet Payloads, Victim-Controlled Upstream Mbox Traffic-Policing Quotas, Replay-Window Deduplication, and Capability-Stripping / Unbound-Token Payload-Substitution Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-middlepolice}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *MiddlePolice: Toward Enforcing Destination-Defined Policies in the Middle of the Internet* by Zhuotao Liu, Hao Jin, Yih-Chun Hu, and Michael D. Bailey (23rd ACM SIGSAC Conference on Computer and Communications Security — CCS 2016, pp. 1268–1279). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
