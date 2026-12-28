# Standar Teknis Layer 2 & Layer 3 (`IIX-Sumbar`)

Dokumen ini merangkum spesifikasi teknis operasional yang wajib dipenuhi pada antarmuka router anggota yang terhubung ke **`IIX-Sumbar`**, mengacu pada **Kebijakan Teknis IIX APJII Pusat**, **MANRS for IXPs**, dan **Euro-IX / IX-F Best Current Practices**.

---

## 1. Parameter Dokumentasi Publik (Fase 0 / Pra-Alokasi Resmi)

Sambil menunggu penerbitan alokasi resmi ASN Route Server dan blok IPv4/IPv6 Peering LAN dari **Bidang IIX APJII Pusat**, dokumentasi publik ini menggunakan nilai placeholder standar RFC agar contoh konfigurasi tetap konsisten. Saat alokasi resmi terbit, nilai berikut akan diperbarui pada halaman ini dan diumumkan ke seluruh anggota.

| Parameter | Nilai Dokumentasi (Fase 0) | Standar Acuan | Keterangan |
| --- | --- | --- | --- |
| `<RS_ASN>` | `65530` | `RFC 5398` / `RFC 6996` | ASN Route Server `IIX-Sumbar` |
| `<PEERING_VLAN>` | `100` | `IEEE 802.1Q` | VLAN Peering LAN produksi (diserahkan ke port member sebagai *untagged / access*) |
| `<QUARANTINE_VLAN>` | `999` | `Euro-IX BCP` | VLAN Karantina lokal per node untuk onboarding & audit ulang |
| `<PEERING_IPV4_PREFIX>` | `192.0.2.0/24` | `RFC 5737` | Blok IPv4 Peering LAN produksi |
| `<PEERING_IPV6_PREFIX>` | `2001:db8:100::/64` | `RFC 3849` | Blok IPv6 Peering LAN produksi |
| `RS1` (Node 1 — `Kota Payakumbuh`, Pilot Fase 1) | `192.0.2.253` / `2001:db8:100::253` | `RFC 5737` / `3849` | Sesi eBGP Dual-Stack Route Server 1 |
| `RS2` (Node 2 — `Kota Padang`) | `192.0.2.254` / `2001:db8:100::254` | `RFC 5737` / `3849` | Sesi eBGP Dual-Stack Route Server 2 |
| RTBH Blackhole Next-Hop | `192.0.2.250` / `2001:db8:100::250` | `RFC 7999` | Next-hop *discard* (dipetakan ke static ARP/ND MAC `02:00:de:ad:be:ef`) |

---

## 2. Standar Teknis Layer 2 (*Port Hygiene*)

Switch fabric `IIX-Sumbar` menerapkan kebijakan hardening seragam di setiap port akses anggota. Router anggota wajib dikonfigurasi bersih sebelum terhubung ke Peering LAN agar tidak memicu *port-security violation* atau drop oleh ACL hardware.

### 2.1 Spesifikasi Antarmuka & Port-Security

| Parameter | Standar Wajib |
| --- | --- |
| **Mode Port Switch** | Port akses *untagged* (tanpa tag VLAN 802.1Q pada port akses standar; trunk/tagged hanya bila disetujui khusus melalui mekanisme transport Jartup resmi). |
| **MTU Peering LAN** | **`1500` byte** murni dan seragam end-to-end (IPv4 & IPv6). |
| **Batas MAC Address** | **`1 port = 1 MAC address`** secara statis/sticky. Batas sementara `2` MAC (maksimal `24` jam) hanya diberikan pada jendela migrasi router terencana dengan persetujuan tertulis NOC. |
| **EtherType Diizinkan** | Hanya **IPv4 (`0x0800`)**, **ARP (`0x0806`)**, dan **IPv6 (`0x86DD`)**. Seluruh EtherType lain di-drop secara default. |
| **Storm Control** | Batas broadcast, multicast, dan unknown-unicast aktif pada ambang ketat (`0.5%–1%` atau cap `pps` konservatif) di setiap port anggota. |
| **Link Aggregation (LAG)** | Hanya diaktifkan apabila disepakati secara resmi untuk kapasitas port jamak (LACP aktif-aktif dengan satu MAC agregat). |

### 2.2 Daftar Protokol yang Wajib Dimatikan di Router Member

Sebelum masuk ke *Quarantine VLAN* maupun produksi, engineer anggota wajib memastikan seluruh protokol berikut **nonaktif total** pada antarmuka yang menghadap `IIX-Sumbar`:

| Kategori | Protokol / Paket yang Wajib Dimatikan | Dampak Jika Aktif |
| --- | --- | --- |
| **Loop & Trunking L2** | `STP`, `RSTP`, `MSTP` (BPDU), `VTP`, `DTP`, `UDLD` | Diblokir `bpduguard`/`bpdufilter`; memicu isolasi port otomatis |
| **Neighbor Discovery** | `LLDP` (`0x88CC`), `CDP`, `MNDP` (`UDP 5678`) | Gagal audit *Quarantine VLAN* |
| **Dynamic Addressing** | `DHCPv4` Client/Server/Relay (`UDP 67/68`), `DHCPv6` (`UDP 546/547`) | Diblokir ACL ingress; potensi gangguan addressing Peering LAN |
| **IPv6 Auto-Config** | `IPv6 Router Advertisement` (`ICMPv6 Type 134`) | Diblokir ACL ingress; melanggar AUP berat |
| **Proxy & Redirect** | `Proxy-ARP`, `ICMP Redirect` | Mengacaukan tabel ARP/routing anggota lain |
| **Routing & Redundansi Multicast** | `OSPF` (`proto 89`), `IS-IS`, `EIGRP`, `RIP`, `PIM` (`proto 103`), `VRRP` (`proto 112`), `HSRP` (`UDP 1985`) | Polusi multicast & gagal audit *Quarantine VLAN* |

### 2.3 Contoh Hardening Antarmuka Layer 2 pada Router Member

#### MikroTik RouterOS v7
```routeros
# Contoh antarmuka menghadap IIX-Sumbar: sfp-sfpplus1
/interface ethernet set sfp-sfpplus1 mtu=1500 l2mtu=1580 arp=enabled

# Matikan Neighbor Discovery (CDP/LLDP/MNDP) pada antarmuka IXP
/ip neighbor discovery-settings set discover-interface-list=!IIX-SUMBAR
# Pastikan sfp-sfpplus1 masuk daftar antarmuka IIX-SUMBAR dan tidak berada di bridge

# Pastikan IPv6 Router Advertisement (ND) tidak dikirim ke antarmuka IXP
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
# Jangan aktifkan stanza protocols router-advertisement pada antarmuka IXP
```

### 2.4 Interkoneksi Multi-Node & Dual-Path Ring Intra-Sumatera Barat
- Trunk Layer 2 antar-node (`Kota Payakumbuh <-> Kota Padang` dengan rancangan **Dual-Path Ring Sumatera Barat**: Ring Utara melalui Bukittinggi/Padang Panjang `~3–5 ms` dan Ring Selatan melalui Batusangkar/Ombilin–Solok, serta kesiapan ekspansi Node 3 `Bukittinggi`) beroperasi di atas layanan Jartup berizin dengan kapasitas transport `MTU >= 1600` byte. Saat topologi berkembang menjadi `>= 3` node aktif, mengaktifkan kedua jalur ring secara *Active-Active*, atau melampaui ambang skala anggota, fabric berevolusi menuju **EVPN-VXLAN + BGP ECMP dengan *ARP/ND suppression*** sementara Peering LAN bagi seluruh anggota tetap seragam pada **`MTU 1500`**.
- `VLAN 999` (*Quarantine VLAN*) bersifat **lokal di setiap node** dan tidak di-extend melintasi trunk antar-kota.
- **Standar Fisik & LACP:** Koneksi fisik wajib memakai fiber **Single-Mode OS2 LC/UPC** (`1000BASE-LX` / `10GBASE-LR` / `100GBASE-LR4`, tanpa mencampur APC/UPC maupun multimode). Upgrade kapasitas multi-port menggunakan **IEEE 802.3ad LACP mode `Active`** dengan batas tetap `1 LAG = 1 MAC`.

---

## 3. Standar Teknis Layer 3 & Keamanan Routing (MANRS)

### 3.1 Arsitektur Route Server Active-Active HA
- `IIX-Sumbar` mengoperasikan **2 Route Server secara Active-Active**: **`RS1`** di Node 1 (`Kota Payakumbuh`, Pilot Fase 1) dan **`RS2`** di Node 2 (`Kota Padang`).
- Setiap anggota **wajib membangun sesi eBGP Dual-Stack (IPv4 dan IPv6)** ke **kedua Route Server** (`RS1` dan `RS2`) secara bersamaan untuk redundansi penuh dan ketahanan *provincial islanding*.
- **Transparent AS:** Route Server tidak menyisipkan `<RS_ASN>` ke dalam `AS-PATH` rute yang didistribusikan dan mempertahankan `NEXT_HOP` asli dari anggota pengirim (kecuali pada rute RTBH valid).
- **Nonaktifkan *Enforce First-AS*:** Karena Route Server bekerja dalam mode *Transparent AS*, router anggota wajib menonaktifkan pemeriksaan `bgp enforce-first-as` (Cisco/FRR) atau padanannya pada sesi menuju `RS1` & `RS2`.

### 3.2 Kebijakan Filtering Ketat (*MANRS for IXPs*)

Konfigurasi Route Server `IIX-Sumbar` dihasilkan secara otomatis setiap `4–6` jam dari sumber kebenaran terpusat (`IX-F JSON`, IRR, RPKI, dan PeeringDB) dengan aturan penyaringan berikut:

| Kontrol Keamanan | Kebijakan yang Diterapkan di `RS1` & `RS2` |
| --- | --- |
| **Dual-Stack Native** | Sesi IPv4 dan IPv6 berjalan sejajar dengan kebijakan filtering identik. |
| **RPKI ROV Strict** | Setiap node menjalankan validator RPKI lokal (`Routinator`). Seluruh prefix berstatus **`RPKI Invalid` langsung ditolak (*drop*)** dan ditandai pada Looking Glass (`Birdseye`). |
| **IRR Strict Prefix Filter** | Hanya prefix dan origin ASN yang terdaftar pada objek `AS-SET` anggota di IRR (`APNIC`/`IDNIC`/`RADB`) yang diterima. |
| **Bogon & Prefix Length Guard** | Menolak ASN bogon/privat, IP bogon, blok Peering LAN `IIX-Sumbar`, *default route* (`0.0.0.0/0`, `::/0`), serta prefix di luar rentang **`/8`–`/24` (IPv4)** dan **`/12`–`/48` (IPv6)** (kecuali `/32` & `/128` untuk RTBH sah). |
| **Max-Prefix Enforcement** | Batas maksimum prefix per sesi ditarik otomatis dari profil **PeeringDB** (`info_prefixes4` dan `info_prefixes6`) ditambah margin operasional terukur. Pelanggaran batas memicu pemblokiran/penahanan sesi otomatis untuk melindungi router anggota lain. |
| **AS-PATH Hygiene** | Menolak `AS-PATH` dengan panjang `> 32` hops, `AS-PATH` mengandung jaringan *transit-free* (Tier-1) yang tidak semestinya, atau `NEXT_HOP` tidak sesuai IP Peering LAN anggota (*strict next-hop*). |
| **Transparansi Penolakan** | Rute yang ditolak tidak langsung hilang tanpa jejak; alasan penolakan (`RPKI Invalid`, `IRR prefix not found`, `max-prefix`, dll.) dicatat dan dapat diperiksa secara terbuka melalui **Looking Glass `IIX-Sumbar` (`Birdseye` Read-Only)** saat layanan produksi aktif. |

### 3.3 Rekomendasi Konfigurasi Sisi Router Member
1. **Aktifkan Validasi RPKI di Router Sendiri:** Selain mengandalkan RPKI ROV di Route Server, anggota sangat dianjurkan mengaktifkan validasi RPKI lokal untuk sesi bilateral (*direct peering*).
2. **Terapkan Filter Outbound Ketat:** Hanya umumkan prefix milik sendiri/pelanggan downstream yang sah ke `RS1` & `RS2`. Jangan pernah mengiklankan tabel *full-route* transit ke Peering LAN.
3. **Terapkan Dukungan *Graceful Shutdown* (`65535:0`):** Konfigurasikan kebijakan inbound router untuk menurunkan `LOCAL_PREF` menjadi `0` saat menerima community `65535:0` agar pemeliharaan Route Server berjalan tanpa *packet loss*. Lihat detailnya di [Panduan BGP Communities](bgp-communities.md).
4. **Hapus Sesi *Send-Community* yang Terbatas:** Pastikan pengiriman **Standard Community** dan **Large Community (`RFC 8092`)** diaktifkan pada sesi eBGP menuju `RS1` dan `RS2`.
