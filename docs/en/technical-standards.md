# Layer 2 & Layer 3 Technical Standards (`IIX-Sumbar`)

This document summarizes the technical requirements enforced on member router interfaces connected to **`IIX-Sumbar`**, aligned with **APJII IIX National Technical Policy**, **MANRS for IXPs**, and **Euro-IX / IX-F Best Current Practices**.

---

## 1. Public Documentation Parameters (Phase 0 / Pre-Allocation)

Pending formal Route Server ASN and Peering LAN IPv4/IPv6 prefix allocation from **APJII National IIX Division**, this public documentation uses standardized RFC documentation placeholders so configuration examples remain uniform. Once official allocations are issued, these values will be updated here and announced to all members.

| Parameter | Documentation Value (Phase 0) | Reference Standard | Description |
| --- | --- | --- | --- |
| `<RS_ASN>` | `65530` | `RFC 5398` / `RFC 6996` | `IIX-Sumbar` Route Server ASN |
| `<PEERING_VLAN>` | `100` | `IEEE 802.1Q` | Production Peering LAN VLAN (delivered *untagged / access* on standard member ports) |
| `<QUARANTINE_VLAN>` | `999` | `Euro-IX BCP` | Local per-node Quarantine VLAN for onboarding and post-incident audits |
| `<PEERING_IPV4_PREFIX>` | `192.0.2.0/24` | `RFC 5737` | Production Peering LAN IPv4 prefix |
| `<PEERING_IPV6_PREFIX>` | `2001:db8:100::/64` | `RFC 3849` | Production Peering LAN IPv6 prefix |
| `RS1` (Node 1 — `Payakumbuh City`, Phase 1 Pilot) | `192.0.2.253` / `2001:db8:100::253` | `RFC 5737` / `3849` | Route Server 1 Dual-Stack eBGP endpoint |
| `RS2` (Node 2 — `Padang City`) | `192.0.2.254` / `2001:db8:100::254` | `RFC 5737` / `3849` | Route Server 2 Dual-Stack eBGP endpoint |
| RTBH Blackhole Next-Hop | `192.0.2.250` / `2001:db8:100::250` | `RFC 7999` | Discard next-hop (mapped to static ARP/ND MAC `02:00:de:ad:be:ef`) |

---

## 2. Layer 2 Technical Standards (*Port Hygiene*)

The `IIX-Sumbar` switch fabric enforces uniform Layer 2 hardening across every member access port. Member routers must be cleanly configured prior to connection to avoid port-security violations or hardware ACL drops.

### 2.1 Interface & Port-Security Specifications

| Parameter | Mandatory Standard |
| --- | --- |
| **Switch Port Mode** | Untagged access port (no 802.1Q VLAN tagging on standard ports; tagged delivery only when explicitly provisioned via licensed Jartup transport). |
| **Peering LAN MTU** | **`1500` bytes** pure and uniform end-to-end (IPv4 & IPv6). |
| **MAC Address Limit** | **`1 port = 1 MAC address`** enforced statically/sticky. A temporary `2`-MAC allowance (maximum `24` hours) is granted only during scheduled router migrations with written NOC approval. |
| **Permitted EtherTypes** | Strictly **IPv4 (`0x0800`)**, **ARP (`0x0806`)**, and **IPv6 (`0x86DD`)**. All other EtherTypes are dropped by default. |
| **Storm Control** | Broadcast, multicast, and unknown-unicast thresholds enforced conservatively (`0.5%–1%` or strict `pps` cap) on every member port. |
| **Link Aggregation (LAG)** | Enabled only for approved multi-port upgrades (active-active LACP presenting a single aggregate MAC address). |

### 2.2 Protocols That Must Be Disabled on Member Routers

Before entering the *Quarantine VLAN* or production Peering LAN, member engineers must ensure all protocols listed below are **completely disabled** on the `IIX-Sumbar`-facing interface:

| Category | Prohibited Protocol / Frame | Impact If Active |
| --- | --- | --- |
| **L2 Loop & Trunking** | `STP`, `RSTP`, `MSTP` (BPDU), `VTP`, `DTP`, `UDLD` | Blocked by `bpduguard`/`bpdufilter`; triggers automatic port isolation |
| **Neighbor Discovery** | `LLDP` (`0x88CC`), `CDP`, `MNDP` (`UDP 5678`) | Fails *Quarantine VLAN* audit |
| **Dynamic Addressing** | `DHCPv4` Client/Server/Relay (`UDP 67/68`), `DHCPv6` (`UDP 546/547`) | Dropped by ingress ACL; risks Peering LAN addressing disruption |
| **IPv6 Auto-Config** | `IPv6 Router Advertisement` (`ICMPv6 Type 134`) | Dropped by ingress ACL; constitutes severe AUP violation |
| **Proxy & Redirects** | `Proxy-ARP`, `ICMP Redirect` | Corrupts neighbor ARP and routing tables |
| **Multicast Routing & FHRP** | `OSPF` (`proto 89`), `IS-IS`, `EIGRP`, `RIP`, `PIM` (`proto 103`), `VRRP` (`proto 112`), `HSRP` (`UDP 1985`) | Multicast noise and *Quarantine VLAN* audit failure |

### 2.3 Member Router Layer 2 Hardening Examples

#### MikroTik RouterOS v7
```routeros
# Example interface facing IIX-Sumbar: sfp-sfpplus1
/interface ethernet set sfp-sfpplus1 mtu=1500 l2mtu=1580 arp=enabled

# Disable Neighbor Discovery (CDP/LLDP/MNDP) on the IXP interface
/ip neighbor discovery-settings set discover-interface-list=!IIX-SUMBAR
# Ensure sfp-sfpplus1 belongs to list IIX-SUMBAR and is NOT part of any bridge

# Ensure IPv6 Router Advertisement (ND) is not transmitted toward the IXP
/ipv6 nd add interface=sfp-sfpplus1 disabled=yes
/ipv6 nd set [find default=yes] disabled=yes
```

#### Cisco IOS-XE / IOS-XR
```text
! Cisco IOS-XE
interface TenGigabitEthernet0/0/0
 description IIX-SUMBAR-PEERING-LAN
 mtu 1500
 no ip proxy-arp
 no ip redirects
 no ip unreachables
 no cdp enable
 no lldp transmit
 no lldp receive
 ipv6 nd ra suppress all
 no mop enabled
```

```text
! Cisco IOS-XR
interface TenGigE0/0/0/0
 description IIX-SUMBAR-PEERING-LAN
 mtu 1514
 ipv4 mtu 1500
 ipv6 mtu 1500
 ipv6 nd suppress-ra
 lldp
  receive disable
  transmit disable
 !
```

#### Juniper Junos
```junos
set interfaces xe-0/0/0 description "IIX-SUMBAR-PEERING-LAN"
set interfaces xe-0/0/0 mtu 1514
set interfaces xe-0/0/0 unit 0 family inet mtu 1500
set interfaces xe-0/0/0 unit 0 family inet6 mtu 1500
set protocols lldp interface xe-0/0/0 disable
set protocols router-advertisement interface xe-0/0/0.0 no-managed-configuration
# Do not enable protocols router-advertisement on the IXP peering interface
```

### 2.4 Multi-Node Interconnection & Intra-West Sumatra Dual-Path Ring
- Inter-node Layer 2 trunks (`Payakumbuh City <-> Padang City` using the **West Sumatra Dual-Path Ring** design: Northern Ring via Bukittinggi/Padang Panjang `~3–5 ms` and Southern Ring via Batusangkar/Ombilin–Solok, ready for Node 3 `Bukittinggi`) run over licensed Jartup transport provisioned with `MTU >= 1600` bytes. Once the topology grows to `>= 3` active nodes, activates dual active-active rings, or exceeds member scale thresholds, the fabric evolves to **EVPN-VXLAN + BGP ECMP with ARP/ND suppression** while the member-facing Peering LAN remains strictly **`MTU 1500`**.
- `VLAN 999` (*Quarantine VLAN*) is strictly **local to each node** and is never extended across inter-city trunks.
- **Physical & LACP Standards:** Physical links must use **Single-Mode OS2 LC/UPC** fiber (`1000BASE-LX` / `10GBASE-LR` / `100GBASE-LR4`, never mixing APC/UPC or multimode). Multi-port upgrades require **IEEE 802.3ad LACP `Active` mode** while keeping `1 LAG = 1 MAC`.

---

## 3. Layer 3 Technical Standards & Routing Security (MANRS)

### 3.1 Active-Active HA Route Server Architecture
- `IIX-Sumbar` operates **2 Route Servers in Active-Active mode**: **`RS1`** at Node 1 (`Payakumbuh City`, Phase 1 Pilot) and **`RS2`** at Node 2 (`Padang City`).
- Every member **must establish Dual-Stack (IPv4 and IPv6) eBGP sessions to both Route Servers** (`RS1` and `RS2`) for full redundancy and *provincial islanding* resilience.
- **Transparent AS:** Route Servers do not prepend `<RS_ASN>` to the `AS-PATH` and preserve the advertising member's original `NEXT_HOP` (except for valid RTBH routes).
- **Disable *Enforce First-AS*:** Because Route Servers operate in Transparent AS mode, member routers must disable `bgp enforce-first-as` (Cisco/FRR) or equivalent checks on sessions toward `RS1` and `RS2`.

### 3.2 Mandatory Route Server Filtering (*MANRS for IXPs*)

`IIX-Sumbar` Route Server configurations are automatically generated every `4–6` hours from centralized sources of truth (`IX-F JSON`, IRR, RPKI, and PeeringDB) enforcing the following controls:

| Security Control | Policy Enforced on `RS1` & `RS2` |
| --- | --- |
| **Native Dual-Stack** | IPv4 and IPv6 sessions run in parallel with identical filtering policies. |
| **RPKI ROV Strict** | Each node runs a local RPKI validator (`Routinator`). All **`RPKI Invalid`** routes are **immediately dropped** and tagged for Looking Glass inspection. |
| **Strict IRR Prefix Filtering** | Only prefixes and origin ASNs explicitly listed in the member's IRR `AS-SET` (`APNIC`/`IDNIC`/`RADB`) are accepted. |
| **Bogon & Prefix-Length Guard** | Drops bogon/private ASNs, bogon IPs, the `IIX-Sumbar` Peering LAN prefix, default routes (`0.0.0.0/0`, `::/0`), and prefixes outside **`/8`–`/24` (IPv4)** or **`/12`–`/48` (IPv6)** (except authorized `/32` and `/128` RTBH routes). |
| **Max-Prefix Enforcement** | Per-session prefix ceilings are automatically pulled from **PeeringDB** (`info_prefixes4` / `info_prefixes6`) with an operational margin. Exceeding the limit triggers controlled session blocking to protect peer routers. |
| **AS-PATH Hygiene** | Rejects `AS-PATH` lengths `> 32` hops, unexpected transit-free (Tier-1) ASNs, or non-matching `NEXT_HOP` addresses (*strict next-hop*). |
| **Rejection Transparency** | Rejected routes retain their rejection reason (`RPKI Invalid`, `IRR prefix not found`, `max-prefix`, etc.) and are exposed publicly via the **`IIX-Sumbar` Looking Glass (`Birdseye` Read-Only)** once production services go live. |

### 3.3 Member-Side Configuration Recommendations
1. **Enable Local RPKI Validation:** Beyond Route Server ROV, members are strongly encouraged to validate RPKI locally for direct bilateral peering sessions.
2. **Enforce Strict Outbound Filters:** Announce only your own prefixes and authorized downstream customer prefixes to `RS1` and `RS2`. Never leak full transit tables onto the Peering LAN.
3. **Honor *Graceful Shutdown* (`65535:0`):** Configure inbound BGP policies to lower `LOCAL_PREF` to `0` on routes carrying `65535:0` so Route Server maintenance completes with zero packet loss. See the [BGP Communities Guide](bgp-communities.md).
4. **Enable Community Exchange:** Ensure both Standard Communities and **Large Communities (`RFC 8092`)** are enabled on sessions to `RS1` and `RS2`.
