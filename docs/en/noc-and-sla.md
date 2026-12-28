# NOC, Maintenance Window & SLA (`IIX-Sumbar`)

This document outlines official public NOC communication channels, neutral multi-operator governance, planned maintenance procedures using *Graceful Shutdown*, the *Emergency Disconnect* policy, and the **`IIX-Sumbar`** availability Service Level Agreement (SLA).

---

## 1. Public NOC Contacts & Neutral Governance

Day-to-day operations of `IIX-Sumbar` are carried out by a **neutral multi-operator Joint NOC Team** (at least `2–3` active technical administrators from distinct member organizations) operating under the mandate of the **Head of IX & Data Center Division, APJII West Sumatra Regional Board**, enforcing *four-eyes change management* on all core configuration changes.

| Purpose | Official Email Address | Scope |
| --- | --- | --- |
| **NOC Operations & Incidents** | `noc@sumbar.apjii.or.id` | Incident reporting, scheduled MAC changes, maintenance notices, and operational coordination |
| **Peering & Onboarding** | `peering@sumbar.apjii.or.id` | New member applications, *Quarantine VLAN* scheduling, `AS-SET`/PeeringDB updates, and *Open Interconnect* |
| **Regional Treasurer / Technical Team** | `aan@sumbar.apjii.or.id` | Technical standards, governance, and operational documentation coordination |

- **Chairman, APJII West Sumatra Regional Board:** Darmawi (`PT. Marawa Transmisi Media`)
- **Head of IX & Data Center Division:** Amirullah (`PT Gnet Biaro Data`)
- **Treasurer, APJII West Sumatra Regional Board / Technical Team:** Aan Rizal (`aan@sumbar.apjii.or.id`)

> For security and privacy, public `IIX-Sumbar` documentation publishes organizational email channels only. Direct inter-NOC rapid escalation channels are shared privately with verified technical PICs upon completion of onboarding.

---

## 2. Planned Maintenance Window

### 2.1 Standard Schedule & Advance Notice
- **Standard Maintenance Window:** **`00:00 – 04:00 WIB` (`UTC+7`)**, outside regional peak traffic hours.
- **Major Maintenance** *(switch OS upgrades, hardware replacements, trunk architecture migrations)*: announced at least **`7` calendar days (`D-7`)** in advance.
- **Routine Maintenance** *(Route Server OS patching, BGP daemon/RPKI validator/portal updates)*: announced at least **`3` calendar days (`D-3`)** in advance.
- **Emergency Security Maintenance** *(critical zero-day remediation)*: minimum **`2` hours** advance notice, prioritizing hitless traffic drain.

### 2.2 Mandatory *Graceful Shutdown* Procedure (`RFC 8326`)
Maintenance on **`RS1`** (Node 1 Payakumbuh City) and **`RS2`** (Node 2 Padang City) is **never performed simultaneously**. Standard NOC execution steps:

1. **Pre-Flight Verification:** Confirm the companion Route Server is healthy (`Established` with members and RPKI synchronized) and save a rollback configuration snapshot.
2. **Activate `65535:0`:** Tag all outbound routes from the target Route Server with Well-Known Community **`65535:0` (`GRACEFUL_SHUTDOWN`)**.
3. **Convergence Hold (`5–10` minutes):** Allow member routers to lower `LOCAL_PREF` to `0` and drain preference smoothly to the companion Route Server with zero packet loss.
4. **Execute & Verify:** Perform maintenance, validate daemon syntax, confirm BGP sessions and RPKI synchronization recover cleanly, then remove `65535:0`.
5. **Post-Maintenance Notice:** Notify all members upon completion. If issues persist past `50%` of the window, NOC immediately executes rollback to the last known good configuration.

---

## 3. *Emergency Disconnect* & Reconnection Policy

### 3.1 Objective Disconnect Triggers
To protect all participants on the shared Peering LAN, `IIX-Sumbar` NOC is authorized and obligated to **immediately isolate or shut down a member port without waiting for prior approval** if any of the following objective triggers occur:

1. **Layer 2 Loop or Broadcast/Multicast Storm** originating from a member port and threatening switch fabric or inter-node trunk stability.
2. **Repeated Port-Security Violations / Massive MAC Flapping** disrupting the Peering LAN forwarding table.
3. **Route Leak or BGP Hijack** (including unauthorized announcement of third-party prefixes or illegal inter-IXP transit).
4. **Massive DDoS Flood or Spoofed Traffic** originating from a member port and threatening fabric or trunk capacity.
5. **Severe AUP Violation**, such as rogue DHCP/IPv6 RA injection or illegal default-route pointing.

### 3.2 Isolation & Notification Timeline
1. **Immediate Isolation (target `< 5` minutes from detection):** Move the offending port to **`VLAN 999` (*Quarantine VLAN*)** or administratively shut down the interface, and disable the member's BGP sessions on `RS1` and `RS2`.
2. **Forensic Capture:** Preserve switch logs, violation counters, packet/sFlow captures, and BGP/RPKI logs as objective technical evidence.
3. **Formal Notice (target `<= 15` minutes post-isolation):** Deliver an *Emergency Disconnect Notice* (timestamp, objective cause, and supporting technical logs) to the member's technical PIC and the Head of IX & Data Center Division.

### 3.3 Mandatory Reconnection Criteria
A disconnected port **cannot be restored directly to `VLAN 100`**. The member must:
1. Submit a concise Root Cause Analysis (RCA) explaining the remediation applied to their router or network.
2. Pass a fresh audit in **`VLAN 999` (*Quarantine VLAN*)** achieving `0` prohibited packets per [Onboarding & Quarantine VLAN](onboarding-quarantine.md).

---

## 4. Incident Severity & Response Targets

| Severity | Incident Definition | Target Initial Response (MTTA) | Target Restoration (MTTR) |
| :---: | --- | :---: | :---: |
| **P1 (Critical)** | Complete Peering LAN outage on a node, core switch failure, both Route Servers down, or fabric-wide broadcast storm | `<= 15 minutes` | `<= 2 hours` |
| **P2 (High)** | Inter-node trunk outage (`Payakumbuh <-> Padang`), single Route Server (`RS1`/`RS2`) down, or RPKI validator sync failure `> 2` hours | `<= 30 minutes` | `<= 4 hours` |
| **P3 (Medium)** | Single member port fault, SFP/SFP+ DOM optical degradation, single port-security violation, or portal/graphing disruption | `<= 2 hours` | `<= 8 hours` |
| **P4 (Low)** | Onboarding requests, planned MAC changes, PeeringDB/IRR updates, or general technical inquiries | `<= 1 business day` | `<= 3 business days` |

---

## 5. Availability SLA Target (`>= 99.9%`)

- **Monthly Per-Node Availability Target:** **`>= 99.9%`** per calendar month.
- **Calculation Formula:**

```text
Availability (%) = ((Total Minutes in Month - Unplanned Downtime Minutes) / Total Minutes in Month) * 100%
```

In a 30-day month (`43,200` minutes), the maximum allowable unplanned downtime per node is **`<= 43.2` minutes per month**.

- **SLA Exclusions:**
  1. Scheduled *Planned Maintenance* windows announced in accordance with Section 2.
  2. *Force majeure* events, such as natural disasters or external utility failures exceeding colocation facility backup capacity.
  3. Outages caused by member-owned routers, configuration errors, or member last-mile transport circuits.
