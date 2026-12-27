# `IIX-Sumbar` Official Public Documentation

**`IIX-Sumbar` (Indonesia Internet Exchange — APJII West Sumatra Regional Board)** is a neutral regional Internet Exchange Point built and operated as a shared infrastructure asset of the **APJII West Sumatra Regional Board** (*Pengurus Wilayah APJII Sumatera Barat*).

<div class="spec-strip" role="region" aria-label="IIX-Sumbar Specification Summary">
  <div class="spec-item">
    <span class="spec-label">Architecture</span>
    <span class="spec-value">Multi-Node / 1 Peering LAN</span>
  </div>
  <div class="spec-item">
    <span class="spec-label">Node Scope</span>
    <span class="spec-value">Pekanbaru (Pilot) &middot; Padang &middot; West Sumatra</span>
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

## Multi-Node Architecture (`1 Shared Peering LAN`)

`IIX-Sumbar` is designed as a **Multi-Node architecture over a single shared Peering LAN** with full **Dual-Stack IPv4/IPv6** support and **Active-Active High Availability Route Servers**:

- **Node 1 (Phase 1 Pilot Project):** `neuCentrIX Pekanbaru` ([PeeringDB fac/11842](https://www.peeringdb.com/fac/11842)) — initial pilot-project location (not a permanent node commitment) for West Sumatra APJII member ISPs with existing Metro-E transport to Pekanbaru as well as *Open Interconnect* participants.
- **Node 2 (Phase 2 Expansion):** `Padang City` — direct interconnection point for Padang-based ISPs, universities/research institutions, and local government networks (*Direct Members*).
- **Regional West Sumatra Expansion (Subsequent Phases):** Open to deploying additional nodes in geographically central cities of West Sumatra — such as **`Bukittinggi`** and **`Payakumbuh`** — to offer more balanced regional reach, shorten licensed Jartup last-mile distances for members across the province, and strengthen multi-site resilience via **EVPN-VXLAN with ARP/ND suppression**.
- **Operational Resilience (*Provincial Islanding*):** Each core node operates an independent Route Server (`RS1`, `RS2`, and future regional nodes) together with a local RPKI validator. If an inter-city trunk experiences a temporary outage, local peering traffic within each node continues uninterrupted.

## Regulatory Compliance & Ecosystem Neutrality

1. **100% Indonesian Domestic Traffic:** `IIX-Sumbar` strictly facilitates Indonesian domestic traffic exchange in compliance with Ministry of Communication and Digital Affairs (Komdigi) non-NAP ISP licensing rules. Members are strictly prohibited from transiting international traffic or bridging traffic between different IXPs across an `IIX-Sumbar` port.
2. **Licensed Jartup Transport (`MTU 1500`):** All member last-mile connections and the inter-node Layer 2 trunk (`Pekanbaru <-> Padang`) must run over licensed **Closed Fixed Network (*Jaringan Tetap Tertutup* / Jartup)** operators supporting pure end-to-end `MTU 1500` bytes.
3. **Neutral & Inclusive Governance:** `IIX-Sumbar`'s neutrality refers to shared IXP governance by the APJII West Sumatra Regional Board without preferential technical treatment for any single operator, alongside equal cross-connect access across licensed Jartup carriers (rather than facility ownership affiliation). Phase 1 deployment at `neuCentrIX Pekanbaru` (`fac/11842`) serves strictly as an **initial pilot project** based on existing member Metro-E fiber density (not a permanent colocation commitment); permanent node placement and expansion in Padang City or other sites remain open to any data center facility meeting technical standards and open multi-carrier cross-connect access. All official member directories are sorted strictly in ascending ASN order using legal company/institution names per PeeringDB/APNIC/IDNIC records. Local network measurement services (**Ookla Speedtest** and **nPerf**) connected via `IIX-Sumbar` are neutral and equally accessible across servers operated by local West Sumatra APJII ISPs, national ISPs, and cross-regional operators serving West Sumatra.

## Membership Categories & *Open Interconnect*

`IIX-Sumbar` welcomes three categories of eligible participants:

| Category | Participant Scope |
| --- | --- |
| **APJII West Sumatra Members** | Licensed Internet Service Providers (ISPs) registered under the APJII West Sumatra Regional Board. |
| **Direct Members** | Universities, research networks, and regional government institutions in West Sumatra holding a public ASN and APNIC/IDNIC IP space. |
| ***Open Interconnect* Participants** | National ISPs, cross-regional operators serving West Sumatra, and content/CDN providers through tiered port contribution options (`1G` / `10G` / `100G`) supporting sustainable self-funded operations of the shared infrastructure. |

Active production members in `Connected` state are published automatically in standard **IX-F Member Export JSON** format and synchronized with **PeeringDB**.

## Technical & Operational Guides

| Document | Core Coverage |
| --- | --- |
| [Acceptable Use Policy (AUP)](aup.md) | Administrative obligations, Layer 2 & Layer 3 prohibitions, MANRS/BCP 38 compliance, and enforcement policy. |
| [Layer 2 & Layer 3 Technical Standards](technical-standards.md) | Port hygiene, `MTU 1500`, `1 port = 1 MAC`, prohibited router protocols, Dual-Stack, RPKI ROV Strict, IRR, and `max-prefix`. |
| [BGP Communities Guide](bgp-communities.md) | BGP Large Communities (`RFC 8092`), RTBH Blackhole (`65535:666`), Graceful Shutdown (`65535:0`), and member router configuration examples. |
| [Onboarding & Quarantine VLAN](onboarding-quarantine.md) | Step-by-step onboarding workflow, IRR/RPKI/PeeringDB prerequisites, *Quarantine VLAN* checklist, and lab self-check via `audit-quarantine.sh`. |
| [NOC, Maintenance & SLA](noc-and-sla.md) | Public NOC contacts, `00:00-04:00 WIB` maintenance window, *Graceful Shutdown* procedure, *Emergency Disconnect*, and `>= 99.9%` availability SLA. |

## Public Service Links

- **Portal & Looking Glass (`Birdseye` Read-Only):** [https://portal.iix-sumbar.id/lg](https://portal.iix-sumbar.id/lg)
- **IX-F Member Export JSON:** [https://portal.iix-sumbar.id/api/v4/member-export/ixf/1.0](https://portal.iix-sumbar.id/api/v4/member-export/ixf/1.0)
- **PeeringDB — Phase 1 Pilot Facility (`neuCentrIX Pekanbaru`):** [https://www.peeringdb.com/fac/11842](https://www.peeringdb.com/fac/11842)
- **Public Documentation Repository:** [https://github.com/aanrizal01/iix-sumbar-docs](https://github.com/aanrizal01/iix-sumbar-docs)

## Governance & Official Contacts

- **Chairman, APJII West Sumatra Regional Board:** Darmawi (`PT. Marawa Transmisi Media`)
- **Head of IX & Data Center Division:** Amirullah (`PT Gnet Biaro Data`)
- **Treasurer, APJII West Sumatra Regional Board / Technical Team:** Aan Rizal (`aan@sumbar.apjii.or.id`)
- **NOC Operations:** `noc@sumbar.apjii.or.id`
- **Peering & Onboarding:** `peering@sumbar.apjii.or.id`
