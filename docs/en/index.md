# `IIX-Sumbar` Official Public Documentation

**`IIX-Sumbar` (Indonesia Internet Exchange — APJII West Sumatra Regional Board)** is a neutral regional Internet Exchange Point built and operated **100% within West Sumatra Province** as a shared infrastructure asset of the **APJII West Sumatra Regional Board** (*Pengurus Wilayah APJII Sumatera Barat*).

<div class="spec-strip" role="region" aria-label="IIX-Sumbar Specification Summary">
  <div class="spec-item">
    <span class="spec-label">Architecture</span>
    <span class="spec-value">Multi-Node / 1 Peering LAN</span>
  </div>
  <div class="spec-item">
    <span class="spec-label">Regional Scope</span>
    <span class="spec-value">Payakumbuh (Pilot) &middot; Padang &middot; Bukittinggi</span>
  </div>
  <div class="spec-item">
    <span class="spec-label">Peering LAN MTU</span>
    <span class="spec-value"><code>1500</code> bytes pure</span>
  </div>
  <div class="spec-item">
    <span class="spec-label">Availability SLA</span>
    <span class="spec-value"><code>&gt;= 99.9%</code> / node</span>
  </div>
</div>

## Multi-Node Architecture (`1 Shared Peering LAN` — 100% Intra-West Sumatra)

`IIX-Sumbar` is designed as a **Multi-Node architecture over a single shared Peering LAN** entirely within West Sumatra Province, featuring native **Dual-Stack IPv4/IPv6**, a **Dual-Path Ring** inter-node design, and **Active-Active High Availability Route Servers**:

- **Node 1 (Phase 1 Pilot Project):** **`Payakumbuh City`** — initial inland highland pilot site (`~500+ m` elevation, coastal tsunami-free, geo-redundant DRC counterpart to Padang City) with open multi-carrier licensed Jartup cross-connect access.
- **Node 2 (Phase 2 Expansion):** **`Padang City`** — direct interconnection point for Padang-based ISPs, universities/research institutions, local government networks (*Direct Members*), as well as *Open Interconnect* and content/CDN participants.
- **Regional West Sumatra Expansion (Subsequent Phases):** Planned expansion to **Node 3 `Bukittinggi`** and the **`Solok`** corridor to serve central West Sumatra and complete the **West Sumatra Dual-Path Ring** (Northern Ring via Bukittinggi/Padang Panjang `~3–5 ms` and Southern Ring via Batusangkar/Ombilin–Solok) evolving to **EVPN-VXLAN + BGP ECMP with ARP/ND suppression**.
- **Operational Resilience (*Provincial Islanding*):** Each core node operates an independent Route Server (`RS1` Payakumbuh, `RS2` Padang, and future regional nodes) together with a local RPKI validator. If an inter-city trunk experiences a temporary outage, local peering traffic within each node continues uninterrupted.

## Regulatory Compliance & Ecosystem Neutrality

1. **100% Indonesian Domestic Traffic:** `IIX-Sumbar` strictly facilitates Indonesian domestic traffic exchange in compliance with Ministry of Communication and Digital Affairs (Komdigi) non-NAP ISP licensing rules. Members are strictly prohibited from transiting international traffic or bridging traffic between different IXPs across an `IIX-Sumbar` port.
2. **Licensed Jartup Transport (`MTU 1500`):** All member last-mile connections and inter-node Layer 2 trunks (`Payakumbuh <-> Padang City` and future regional nodes) must run over licensed **Closed Fixed Network (*Jaringan Tetap Tertutup* / Jartup)** operators supporting pure end-to-end `MTU 1500` bytes.
3. **Neutral & Inclusive Governance:** `IIX-Sumbar`'s neutrality is enforced through collective governance by the APJII West Sumatra Regional Board without preferential technical treatment for any operator, operational control by a **multi-operator Joint NOC Team**, full isolation from co-host production networks, and non-discriminatory multi-carrier Jartup cross-connect access. Pilot and expansion sites remain open to any West Sumatra data center facility meeting technical standards. All official member directories are sorted strictly in ascending ASN order using legal company/institution names per PeeringDB/APNIC/IDNIC records. Local network measurement services (**Ookla Speedtest** and **nPerf**) connected via `IIX-Sumbar` are neutral and equally accessible across servers operated by local West Sumatra APJII ISPs, national ISPs, and cross-regional operators serving West Sumatra.

## Membership Categories & *Open Interconnect*

`IIX-Sumbar` welcomes three categories of eligible participants:

| Category | Participant Scope |
| --- | --- |
| **APJII West Sumatra Members** | Licensed Internet Service Providers (ISPs) registered under the APJII West Sumatra Regional Board. |
| **Direct Members** | Universities, research networks, and regional government institutions in West Sumatra holding a public ASN and APNIC/IDNIC IP space. |
| ***Open Interconnect* Participants** | National ISPs, cross-regional operators serving West Sumatra, and content/CDN providers through tiered port contribution options (`1G` / `10G` / `100G`) supporting sustainable self-funded operations of the shared infrastructure. |

Active production members in `Connected` state will be published automatically in standard **IX-F Member Export JSON** format and synchronized with **PeeringDB** upon Phase 1 go-live.

## Technical & Operational Guides

| Document | Core Coverage |
| --- | --- |
| [Acceptable Use Policy (AUP)](aup.md) | Administrative obligations, Layer 2 & Layer 3 prohibitions, MANRS/BCP 38 compliance, and enforcement policy. |
| [Layer 2 & Layer 3 Technical Standards](technical-standards.md) | Port hygiene, `MTU 1500`, `1 port = 1 MAC`, LACP, prohibited router protocols, Dual-Stack, RPKI ROV Strict, IRR, and `max-prefix`. |
| [BGP Communities Guide](bgp-communities.md) | BGP Large Communities (`RFC 8092`), RTBH Blackhole (`65535:666`), Graceful Shutdown (`65535:0`), and member router configuration examples. |
| [Onboarding & Quarantine VLAN](onboarding-quarantine.md) | Step-by-step onboarding workflow, IRR/RPKI/PeeringDB prerequisites, *Quarantine VLAN* checklist, and lab self-check via `audit-quarantine.sh`. |
| [NOC, Maintenance & SLA](noc-and-sla.md) | Public NOC contacts, `00:00-04:00 WIB` maintenance window, *Graceful Shutdown* procedure, *Emergency Disconnect*, and `>= 99.9%` availability SLA. |

## Public Service Links

- **Public Documentation Repository:** [https://github.com/aanrizal01/iix-sumbar-docs](https://github.com/aanrizal01/iix-sumbar-docs)
- **Self-Check Script (`audit-quarantine.sh`):** [https://github.com/aanrizal01/iix-sumbar-docs/blob/main/tools/audit-quarantine.sh](https://github.com/aanrizal01/iix-sumbar-docs/blob/main/tools/audit-quarantine.sh)
- **PeeringDB Directory:** [https://www.peeringdb.com](https://www.peeringdb.com) *(official `IIX-Sumbar` IXP object synced from IX-F JSON upon Phase 1 go-live)*
- **Looking Glass (`Birdseye` Read-Only) & IX-F Member Export JSON:** Official production URLs will be announced via official APJII West Sumatra NOC channels once Phase 1 enters production.

## Governance & Official Contacts

- **Chairman, APJII West Sumatra Regional Board:** Darmawi (`PT. Marawa Transmisi Media`)
- **Head of IX & Data Center Division:** Amirullah (`PT Gnet Biaro Data`)
- **Treasurer, APJII West Sumatra Regional Board / Technical Team:** Aan Rizal (`aan@sumbar.apjii.or.id`)
- **NOC Operations:** `noc@sumbar.apjii.or.id`
- **Peering & Onboarding:** `peering@sumbar.apjii.or.id`
