# Member Onboarding & *Quarantine VLAN* (`IIX-Sumbar`)

Every new member connection, port addition or replacement, BGP router hardware swap, or post-incident reconnection **must pass through the local *Quarantine VLAN* (`VLAN 999` per node)** before being moved onto the production Peering LAN (`VLAN 100`).

---

## 1. Step-by-Step Onboarding Workflow

| Step | Description | Owner |
| :---: | --- | --- |
| **1** | Membership application (APJII West Sumatra Member, *Direct Member*, or *Open Interconnect*) and execution of PKS / MLPA. | Applicant & APJII West Sumatra IX Division |
| **2** | Verification of public routing readiness: **IRR (`AS-SET`, `route`/`route6`)**, **RPKI ROAs**, and **PeeringDB** profile. | Applicant & `IIX-Sumbar` NOC |
| **3** | Physical cross-connect or licensed **Jartup** circuit (`MTU 1500`) installation and SFP/SFP+ optical power verification (`Rx/Tx dBm`). | Applicant, Co-Host/Jartup & NOC |
| **4** | Port isolation in local **`VLAN 999` (*Quarantine VLAN*)** for `24–72` hours covering `tcpdump` packet inspection, MTU testing, and test BGP verification. | `IIX-Sumbar` NOC & Member Engineer |
| **5** | Static locking of `1` MAC address, cutover to **`VLAN 100` (Production)**, Dual-Stack eBGP activation to `RS1` & `RS2`, and Looking Glass verification. | `IIX-Sumbar` NOC & Member Engineer |

---

## 2. Administrative, IRR, RPKI & PeeringDB Prerequisites

Before requesting a port turn-up slot via `peering@sumbar.apjii.or.id`, confirm all items below are ready:

### 2.1 Administration & Identity
- Legal company/institution name matching official corporate and APNIC/IDNIC records.
- Valid public ASN and reachable NOC technical contacts (group NOC email and PIC).
- Executed PKS / MLPA approved by the Head of IX & Data Center Division, APJII West Sumatra Regional Board.

### 2.2 IRR Objects (`AS-SET`, `route`, `route6`)
- Maintain an `as-set` object (e.g. `AS-EXAMPLE-SUMBAR`) in APNIC, IDNIC, or RADB covering your ASN and authorized downstream customer ASNs.
- Ensure every announced IPv4 (`/8`–`/24`) and IPv6 (`/12`–`/48`) prefix has a matching `route` / `route6` object.
- Validate locally using `bgpq4` before onboarding:
  ```bash
  bgpq4 -4 -l test-v4 AS-EXAMPLE-SUMBAR
  bgpq4 -6 -l test-v6 AS-EXAMPLE-SUMBAR
  ```

### 2.3 RPKI Route Origin Authorizations (ROAs)
- Publish valid **ROAs** in MyAPNIC / IDNIC for all prefixes to be announced to `IIX-Sumbar`.
- Verify that the ROA *MaxLength* covers the exact prefix lengths you advertise so routes are never rejected as **`RPKI Invalid`** by `RS1` and `RS2`.

### 2.4 PeeringDB Profile
- Create or update your network record on [PeeringDB](https://www.peeringdb.com) with accurate values for:
  - `IRR as-set/route-set` (e.g. `APNIC::AS-XXX` or `RADB::AS-XXX`)
  - `IPv4 Prefixes` (`info_prefixes4`) and `IPv6 Prefixes` (`info_prefixes6`) — automatically used to compute `max-prefix` limits
  - `NOC Contact` (active NOC email)

---

## 3. *Quarantine VLAN* Audit Checklist (`VLAN 999`)

During quarantine (`24–72` hours; minimum `4` hours for emergency reconnection with written approval from 2 NOC administrators), the local audit host captures traffic from the member port. A port **PASSES** only when every criterion records **`0` violations**:

| Audit Check | Indicator / Filter | Pass Criterion |
| --- | --- | --- |
| **Unique MAC Count** | Observed `ether src` & switch FDB | Exactly **`1` unique MAC address** (member BGP router) |
| **Spanning Tree / BPDU** | `stp` (`01:80:c2:00:00:00`) | **`0` packets** |
| **LLDP** | EtherType `0x88cc` | **`0` packets** |
| **CDP / VTP / DTP** | Multicast `01:00:0c:cc:cc:cc` | **`0` packets** |
| **MNDP (MikroTik)** | `UDP port 5678` | **`0` packets** |
| **DHCPv4 & DHCPv6** | `UDP 67/68`, `UDP 546/547` | **`0` packets** |
| **IPv6 Router Advertisement** | `ICMPv6 Type 134` | **`0` packets** |
| **IGP & FHRP Multicast** | `OSPF (89)`, `VRRP (112)`, `PIM (103)`, `HSRP (UDP 1985)` | **`0` packets** |
| **Non-Whitelist EtherType** | Anything outside `0x0800`, `0x0806`, `0x86DD` | **`0` packets** |
| **Pure `MTU 1500` Test** | `ping -M do -s 1472` (IPv4) & `ping6 -s 1452` (IPv6) | `0%` packet loss, no fragmentation |
| **Test BGP Session** | Prefix announcements to quarantine test host | IRR & RPKI Valid, `0` bogons, `0` default routes |

> **Quarantine Test Subnets (Phase 0):** Node 1 (`Pekanbaru`) uses documentation space `198.51.100.0/24` & `2001:db8:999:1::/64`; Node 2 (`Padang City`) uses `203.0.113.0/24` & `2001:db8:999:2::/64`. Specific test IPs and gateways are issued by NOC once your onboarding ticket is approved.

---

## 4. Lab Self-Check Before Cutover (`audit-quarantine.sh`)

To verify router cleanliness in your own lab before scheduling onboarding, `IIX-Sumbar` publishes the public script [`tools/audit-quarantine.sh`](https://github.com/aanrizal01/iix-sumbar-docs/blob/main/tools/audit-quarantine.sh).

### 4.1 Lab Setup
1. Connect the target BGP router interface directly to a Linux host/VM (`Debian`/`Ubuntu`) with `tcpdump`, `gawk`, and `coreutils` installed.
2. Assign test IPs on both ends and apply all Layer 2 hardening rules from [Layer 2 & Layer 3 Technical Standards](technical-standards.md).

### 4.2 Running the Self-Check Script

```bash
# 1. Make the public audit script executable
chmod +x tools/audit-quarantine.sh

# 2. Verify dependencies (tcpdump, awk, sort, timeout)
./tools/audit-quarantine.sh --check-deps

# 3. Run a 5-minute (300-second) live capture against your lab router interface
#    Replace eth1, AS64512, and the expected MAC with your lab values
sudo ./audit-quarantine.sh \
  --iface eth1 \
  --member-asn AS64512 \
  --expected-mac aa:bb:cc:dd:ee:ff \
  --duration 300 \
  --output-dir ./quarantine-selfcheck

# 4. Optional: re-analyze an existing offline PCAP file
./tools/audit-quarantine.sh \
  --pcap ./quarantine-selfcheck/quarantine-AS64512-*.pcap \
  --member-asn AS64512 \
  --expected-mac aa:bb:cc:dd:ee:ff \
  --audit-mac 00:11:22:33:44:55 \
  --output-dir ./quarantine-selfcheck
```

### 4.3 Pure `MTU 1500` Verification
Confirm unfragmented `1500`-byte reachability toward the test gateway:

```bash
# IPv4 MTU 1500 test (1472 payload + 20 IP header + 8 ICMP header = 1500 bytes)
ping -c 10 -M do -s 1472 <TEST_GATEWAY_IPV4>

# IPv6 MTU 1500 test (1452 payload + 40 IPv6 header + 8 ICMPv6 header = 1500 bytes)
ping6 -c 10 -s 1452 <TEST_GATEWAY_IPV6>
```

Once `audit-quarantine.sh` returns **`PASS`** and MTU testing succeeds with `0%` packet loss, your router is ready for `IIX-Sumbar` *Quarantine VLAN* admission and production cutover.

---

## 5. Production Cutover (`VLAN 100`)

After NOC signs off on the *Quarantine VLAN* audit:
1. NOC statically locks your `1` verified router MAC address on switch port-security and moves the port from `VLAN 999` to **`VLAN 100`**.
2. Your engineer updates the router interface to the assigned production IPv4/IPv6 Peering LAN addresses and enables Dual-Stack eBGP sessions to **`RS1`** and **`RS2`**.
3. NOC updates port status to `Connected`, triggering automatic Route Server synchronization.
4. Final verification: both Dual-Stack BGP sessions reach `Established`, accepted routes appear in the [`IIX-Sumbar` Looking Glass](https://portal.iix-sumbar.id/lg), and your membership entry is automatically published in **IX-F Member Export JSON**.
