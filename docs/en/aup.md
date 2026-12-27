# Acceptable Use Policy (AUP) — `IIX-Sumbar`

This Acceptable Use Policy (AUP) is binding on all prospective and active participants of **`IIX-Sumbar`** — including **APJII West Sumatra Members**, **Direct Members** (Universities, Research Institutions, and Local Government), and ***Open Interconnect* Participants** (National ISPs, cross-regional operators serving West Sumatra, and Content/CDN providers).

---

## 1. Neutral Governance & Regulatory Compliance

1. **Neutral Shared Asset:** All `IIX-Sumbar` infrastructure is operated neutrally by the APJII West Sumatra Regional Board. No participant receives preferential traffic priority, unilateral control over the Peering LAN, or exemption from technical standards.
2. **100% Indonesian Domestic Traffic:** In compliance with Ministry of Communication and Digital Affairs (Komdigi) regulations for non-NAP ISP license holders, `IIX-Sumbar` ports may only be used to exchange Indonesian domestic traffic. Transiting international traffic through `IIX-Sumbar` is strictly prohibited.
3. **No Inter-IXP Bridging:** Members connected to multiple Internet Exchange Points are strictly prohibited from re-announcing or transiting prefixes from another IXP into `IIX-Sumbar`, or vice versa, without written authorization and full regulatory compliance.
4. **Licensed Jartup Transport (`MTU 1500`):** All last-mile access links to `IIX-Sumbar` nodes must run over licensed **Closed Fixed Network (Jartup)** transport supporting pure end-to-end `MTU 1500` bytes in accordance with Peering LAN Layer 2 standards.
5. **Neutral Local Measurement Ecosystem:** Traffic exchange to local speed measurement servers (**Ookla Speedtest** and **nPerf**) across `IIX-Sumbar` is neutral and equally open to servers operated by local West Sumatra APJII ISPs, national ISPs, and cross-regional operators serving West Sumatra.

---

## 2. Administrative & Routing Readiness Obligations

Every participant must maintain the following requirements for the entire duration of their connection to `IIX-Sumbar`:

1. **Executed Agreement:** Maintain an active Cooperation Agreement (PKS) or Multilateral Peering Agreement (MLPA) approved by the APJII West Sumatra Regional Board / APJII National Board.
2. **Valid Public ASN & IP Space:** Hold a valid public Autonomous System Number (ASN) and IPv4 and/or IPv6 address space legitimately registered with APNIC/IDNIC (or a recognized RIR).
3. **Accurate IRR Objects & RPKI ROAs:**
   - Maintain up-to-date **IRR objects (`AS-SET`, `route`, `route6`)** in APNIC, IDNIC, or RADB.
   - Publish valid **RPKI Route Origin Authorizations (ROAs)** covering all prefixes announced to `IIX-Sumbar`.
4. **Current PeeringDB Record:** Maintain an active network profile on **PeeringDB**, including `irr_as_set`, `info_prefixes4`, `info_prefixes6`, and reachable technical NOC contact details.
5. **Responsive NOC Contact:** Provide an active NOC email and operational escalation path so `IIX-Sumbar` NOC can coordinate promptly during incidents, maintenance, or security events.
6. **Objective Naming & Ordering:** Public directories and IX-F exports list members using their **legal company/institution name** per PeeringDB/APNIC/IDNIC records, sorted strictly in ascending ASN order.

---

## 3. Strict Layer 2 Prohibitions

1. **No Multi-MAC or Unmanaged L2 Devices:** Each `IIX-Sumbar` access port must emit **exactly `1` MAC address** belonging to the member's BGP router interface. Connecting unmanaged switches, hubs, or bridges that leak customer or internal MAC addresses onto the Peering LAN is strictly prohibited.
2. **No Control-Plane Noise:** Members must disable all L2 discovery, loop-control, dynamic addressing, and multicast routing protocols on the interface facing `IIX-Sumbar`, including:
   - `STP / RSTP / MSTP` (BPDU)
   - `LLDP`, `CDP`, `MNDP`, `VTP`, `DTP`, `UDLD`
   - `DHCP` (`UDP 67/68`) and `DHCPv6` (`UDP 546/547`)
   - `IPv6 Router Advertisement` (`ICMPv6 Type 134`)
   - `Proxy-ARP` and IGP/FHRP protocols (`OSPF`, `IS-IS`, `EIGRP`, `RIP`, `PIM`, `VRRP`, `HSRP`)
3. **EtherType Whitelist Only:** Only **IPv4 (`0x0800`)**, **ARP (`0x0806`)**, and **IPv6 (`0x86DD`)** frames are permitted on the Peering LAN.
4. **Mandatory Quarantine Prior to Production:** New connections, hardware/port replacements, and post-incident reconnections must never be placed directly on the production Peering LAN without first passing *Quarantine VLAN* verification.

---

## 4. Strict Layer 3 & Routing Security Prohibitions (MANRS)

1. **No Default Route or Unauthorized Transit:** Members must not announce a default route (`0.0.0.0/0` or `::/0`) to the Route Servers or peers, and must not point static or default routes toward another member's Peering LAN IP address without a written bilateral agreement.
2. **No Route Leaks or BGP Hijacks:** Members may only announce prefixes belonging to their own network or authorized downstream customers explicitly recorded in their IRR `AS-SET`.
3. **No Bogons or Invalid Prefix Lengths:** Announcing private/bogon ASNs, bogon/documentation IP blocks, or prefixes more specific than `/24` (IPv4) or `/48` (IPv6) is prohibited — except legitimate **RTBH Blackhole (`65535:666`)** host routes (`/32` IPv4 or `/128` IPv6) within the member's own authorized address space.
4. **Anti-Spoofing (`BCP 38` / MANRS):** Members must enforce Source Address Validation (such as Unicast Reverse Path Forwarding / uRPF or edge ingress ACLs) on their access networks to prevent spoofed-source DDoS traffic from entering the Peering LAN.
5. **Strict BGP Next-Hop:** The BGP `NEXT_HOP` attribute announced to Route Servers must match the member's own assigned Peering LAN IP address (*strict next-hop*), except for valid RTBH next-hop rewriting performed by the Route Server.

---

## 5. Enforcement & Sanctions

1. **Administrative Violations:** Minor administrative discrepancies (such as outdated PeeringDB records or stale IRR objects) will receive written notice from NOC / APJII West Sumatra with a **`7` calendar day** remediation window.
2. ***Emergency Disconnect*:** For technical violations threatening Peering LAN stability — including L2 loops, broadcast/multicast storms, repeated MAC flapping, rogue DHCP/IPv6 RA injection, route leaks/hijacks, or DDoS floods originating from a member port — `IIX-Sumbar` NOC is authorized to **immediately isolate the port to the *Quarantine VLAN* or administratively shut it down without prior consent**.
3. **Reconnection Criteria:** Any port isolated via *Emergency Disconnect* will only be restored to production after the member provides a brief Root Cause Analysis (RCA), remediates the router/network configuration, and passes a clean *Quarantine VLAN* audit with `0` prohibited packets. See [NOC, Maintenance & SLA](noc-and-sla.md) for the full procedure.

---

## 6. Policy Updates

The APJII West Sumatra Regional Board (through the IX & Data Center Division) may revise this AUP in alignment with **APJII IIX National** policies, **MANRS for IXPs**, **Euro-IX / IX-F BCP**, and **Komdigi** regulations. Material revisions will be announced via official NOC channels prior to taking effect.
