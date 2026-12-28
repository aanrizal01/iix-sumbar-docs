# Panduan BGP Communities `IIX-Sumbar`

`IIX-Sumbar` mengadopsi **BGP Large Communities (`RFC 8092`)** sebagai standar utama kontrol kebijakan routing agar mendukung penuh **4-byte ASN** milik seluruh anggota di Sumatera Barat, dipadukan dengan Well-Known Communities standar industri untuk **RTBH Blackhole (`RFC 7999`)** dan **Graceful Shutdown (`RFC 8326`)**.

> **Catatan Parameter Fase 0:** Seluruh contoh pada halaman ini menggunakan ASN Route Server sementara `<RS_ASN> = 65530`, alamat `RS1` = `192.0.2.253` / `2001:db8:100::253`, alamat `RS2` = `192.0.2.254` / `2001:db8:100::254`, RTBH Next-Hop = `192.0.2.250` / `2001:db8:100::250`, serta contoh ASN dokumentasi `AS64512` (router anggota) dan `AS64513` (ASN peer tujuan). Ganti `<RS_ASN>` dan alamat IP dengan alokasi produksi resmi saat go-live.

---

## 1. Tabel Referensi BGP Communities

### 1.1 BGP Large Communities Kontrol (Member -> Route Server)

Gunakan community berikut saat mengumumkan prefix ke `RS1` & `RS2` untuk mengatur distribusi dan rekayasa jalur (*traffic engineering*) per peer tujuan (`<PEER_ASN>`):

| Large Community (`RFC 8092`) | Fungsi |
| --- | --- |
| `<RS_ASN>:0:0` | **Do not announce to any:** Jangan umumkan prefix ke seluruh peer (gunakan bersama `:1:<PEER_ASN>` untuk pengumuman selektif). |
| `<RS_ASN>:0:<PEER_ASN>` | **Do not announce to peer:** Jangan umumkan prefix ke `<PEER_ASN>` tertentu. |
| `<RS_ASN>:1:<PEER_ASN>` | **Announce to peer:** Umumkan prefix secara selektif hanya ke `<PEER_ASN>` tertentu (saat `<RS_ASN>:0:0` aktif). |
| `<RS_ASN>:101:<PEER_ASN>` | **Prepend 1x:** Tambahkan AS asal sebanyak `1` kali saat rute dikirim ke `<PEER_ASN>`. |
| `<RS_ASN>:102:<PEER_ASN>` | **Prepend 2x:** Tambahkan AS asal sebanyak `2` kali saat rute dikirim ke `<PEER_ASN>`. |
| `<RS_ASN>:103:<PEER_ASN>` | **Prepend 3x:** Tambahkan AS asal sebanyak `3` kali saat rute dikirim ke `<PEER_ASN>`. |

### 1.2 BGP Large Communities Informasional (Route Server -> Member)

Route Server `IIX-Sumbar` menyematkan penanda informasional berikut pada rute yang diteruskan ke router anggota:

| Large Community (`RFC 8092`) | Makna Informasional |
| --- | --- |
| `<RS_ASN>:1000:1` | Rute berasal dari anggota yang terhubung di **Node 1 (`Kota Payakumbuh` — Pilot Fase 1)**. |
| `<RS_ASN>:1000:2` | Rute berasal dari anggota yang terhubung di **Node 2 (`Kota Padang`)**. |
| `<RS_ASN>:1000:<NODE_ID>` | Dicadangkan (`3` dan seterusnya) untuk node ekspansi regional Sumatera Barat (seperti **`Bukittinggi`** / koridor **`Solok`**) saat diaktifkan. |
| `<RS_ASN>:1001:1` | Status validasi **RPKI Valid**. |
| `<RS_ASN>:1001:2` | Status validasi **RPKI Unknown** *(seluruh rute `RPKI Invalid` ditolak otomatis di Route Server)*. |

### 1.3 Well-Known Communities (`RFC 7999` & `RFC 8326`)

| Well-Known Community | RFC | Arah | Fungsi |
| --- | :---: | :---: | --- |
| `65535:666` (`BLACKHOLE`) | `RFC 7999` | Member <-> RS | **IXP RTBH Blackhole** darurat mitigasi DDoS untuk prefix `/32` (IPv4) atau `/128` (IPv6) milik sah anggota. Route Server memvalidasi kepemilikan prefix terhadap IRR/RPKI, menambahkan `NO_EXPORT` (`65535:65281`), dan menulis ulang `NEXT_HOP` ke alamat RTBH (`192.0.2.250` / `2001:db8:100::250`). |
| `65535:0` (`GRACEFUL_SHUTDOWN`) | `RFC 8326` | Member <-> RS | **Graceful Shutdown** untuk pemeliharaan terencana router anggota atau Route Server tanpa *packet loss*. Penerima wajib menurunkan `LOCAL_PREF` rute ber-tag `65535:0` menjadi `0`. |

---

## 2. Prasyarat RTBH Blackhole (`65535:666`) pada Router Member

Agar router anggota dapat membuang (*drop*) trafik DDoS yang ditandai RTBH oleh anggota lain tanpa meneruskannya melewati switch fabric:

1. Daftarkan entri **static ARP (IPv4)** dan **static Neighbor Discovery (IPv6)** untuk alamat RTBH Next-Hop (`192.0.2.250` dan `2001:db8:100::250`) menuju *dead MAC* standar **`02:00:de:ad:be:ef`** pada antarmuka Peering LAN.
2. Pada filter inbound BGP dari `RS1` & `RS2`, terima prefix `/32` (IPv4) dan `/128` (IPv6) **hanya jika** membawa community `65535:666`, lalu pastikan rute tersebut tidak disebarkan keluar AS (`no-export`).
3. Saat anggota sendiri ingin mengaktifkan RTBH untuk alamat korban DDoS (`/32` atau `/128`), pastikan prefix induknya (`/24` atau `/48` yang mencakup alamat tersebut) terdaftar sah pada `AS-SET` IRR anggota.

---

## 3. Contoh Konfigurasi Sisi Router Member

Seluruh contoh di bawah mencakup:
- Sesi eBGP Dual-Stack ke `RS1` & `RS2` (nonaktifkan *enforce-first-as*)
- Penanganan inbound **Graceful Shutdown (`65535:0` -> `LOCAL_PREF 0`)** dan penerimaan **RTBH (`65535:666`)**
- Pengiriman Large Community outbound (contoh: prepend `1x` ke `AS64513` dengan `65530:101:64513`, serta tidak mengumumkan ke `AS64514` dengan `65530:0:64514`)
- Pemetaan static ARP/ND RTBH menuju `02:00:de:ad:be:ef`

### 3.1 MikroTik RouterOS v7

```routeros
# ----------------------------------------------------------------------------
# 1. Static ARP/ND RTBH Blackhole Next-Hop pada antarmuka Peering LAN
# ----------------------------------------------------------------------------
/ip arp add address=192.0.2.250 mac-address=02:00:de:ad:be:ef interface=sfp-sfpplus1 comment="IIX-Sumbar RTBH v4"
/ipv6 neighbor add address=2001:db8:100::250 mac-address=02:00:de:ad:be:ef interface=sfp-sfpplus1 comment="IIX-Sumbar RTBH v6"

# ----------------------------------------------------------------------------
# 2. Daftar Prefix Milik Sendiri & Contoh RTBH Korban DDoS
# ----------------------------------------------------------------------------
/routing filter num-list
# Daftar prefix milik sendiri (ganti dengan prefix sah terdaftar IRR/RPKI)
/ip firewall address-list add list=MY-PREFIX-V4 address=198.51.100.0/24
/ipv6 firewall address-list add list=MY-PREFIX-V6 address=2001:db8:200::/48

# Contoh daftar host /32 & /128 yang sedang di-blackhole darurat
/ip firewall address-list add list=MY-RTBH-V4 address=198.51.100.10/32
/ipv6 firewall address-list add list=MY-RTBH-V6 address=2001:db8:200::10/128

# ----------------------------------------------------------------------------
# 3. Routing Filter Inbound dari RS1 & RS2 (Graceful Shutdown + RTBH)
# ----------------------------------------------------------------------------
/routing filter rule
# Graceful Shutdown (RFC 8326): turunkan local-pref menjadi 0
add chain=IIX-SUMBAR-IN rule="if (bgp-communities includes 65535:0) { set bgp-local-pref 0; }"

# Terima rute RTBH /32 (IPv4) dan /128 (IPv6) dari RS dengan community 65535:666
add chain=IIX-SUMBAR-IN rule="if (afi ipv4 && dst-len == 32 && bgp-communities includes 65535:666) { set bgp-local-pref 200; append bgp-communities no-export; accept; }"
add chain=IIX-SUMBAR-IN rule="if (afi ipv6 && dst-len == 128 && bgp-communities includes 65535:666) { set bgp-local-pref 200; append bgp-communities no-export; accept; }"

# Terima rute peering normal (IPv4 /8-/24, IPv6 /12-/48)
add chain=IIX-SUMBAR-IN rule="if (afi ipv4 && dst-len >= 8 && dst-len <= 24) { accept; }"
add chain=IIX-SUMBAR-IN rule="if (afi ipv6 && dst-len >= 12 && dst-len <= 48) { accept; }"
add chain=IIX-SUMBAR-IN rule="reject;"

# ----------------------------------------------------------------------------
# 4. Routing Filter Outbound ke RS1 & RS2 (Large Communities & RTBH)
# ----------------------------------------------------------------------------
/routing filter rule
# Contoh kirim RTBH /32 & /128 milik sendiri
add chain=IIX-SUMBAR-OUT rule="if (afi ipv4 && dst-len == 32 && dst in MY-RTBH-V4) { append bgp-communities 65535:666; accept; }"
add chain=IIX-SUMBAR-OUT rule="if (afi ipv6 && dst-len == 128 && dst in MY-RTBH-V6) { append bgp-communities 65535:666; accept; }"

# Contoh umumkan prefix normal + Large Community (prepend 1x ke AS64513, blokir ke AS64514)
add chain=IIX-SUMBAR-OUT rule="if (afi ipv4 && dst in MY-PREFIX-V4 && dst-len == 24) { append bgp-large-communities 65530:101:64513,65530:0:64514; accept; }"
add chain=IIX-SUMBAR-OUT rule="if (afi ipv6 && dst in MY-PREFIX-V6 && dst-len == 48) { append bgp-large-communities 65530:101:64513,65530:0:64514; accept; }"
add chain=IIX-SUMBAR-OUT rule="reject;"

# ----------------------------------------------------------------------------
# 5. Sesi eBGP ke RS1 (Payakumbuh) & RS2 (Padang)
# ----------------------------------------------------------------------------
/routing bgp template
add name=IIX-SUMBAR as=64512 router-id=198.51.100.1 \
    input.filter=IIX-SUMBAR-IN output.filter-chain=IIX-SUMBAR-OUT \
    output.keep-sent-attributes=yes

/routing bgp connection
add name=iix-sumbar-rs1-v4 templates=IIX-SUMBAR remote.address=192.0.2.253 remote.as=65530 local.role=ebgp-peer
add name=iix-sumbar-rs2-v4 templates=IIX-SUMBAR remote.address=192.0.2.254 remote.as=65530 local.role=ebgp-peer
add name=iix-sumbar-rs1-v6 templates=IIX-SUMBAR remote.address=2001:db8:100::253 remote.as=65530 local.role=ebgp-peer
add name=iix-sumbar-rs2-v6 templates=IIX-SUMBAR remote.address=2001:db8:100::254 remote.as=65530 local.role=ebgp-peer
```

### 3.2 Cisco IOS-XR

```text
! 1. Static ARP/ND RTBH Blackhole Next-Hop
arp 192.0.2.250 0200.dead.beef ARPA
ipv6 neighbors
 TenGigE0/0/0/0 2001:db8:100::250 0200.dead.beef
!

! 2. Prefix-set & Community-set
prefix-set MY-PREFIX-V4
  198.51.100.0/24
end-set

prefix-set MY-PREFIX-V6
  2001:db8:200::/48
end-set

prefix-set MY-RTBH-V4
  198.51.100.10/32
end-set

community-set COMM-GSHUT
  65535:0
end-set

community-set COMM-RTBH
  65535:666
end-set

large-community-set IIX-SUMBAR-OUT-LC
  65530:101:64513,
  65530:0:64514
end-set

! 3. Route-Policy Inbound & Outbound
route-policy IIX-SUMBAR-IN-V4
  if community matches-any COMM-GSHUT then
    set local-preference 0
  endif
  if destination in (0.0.0.0/0 ge 32 le 32) and community matches-any COMM-RTBH then
    set community (no-export) additive
    set local-preference 200
    pass
  elseif destination in (0.0.0.0/0 ge 8 le 24) then
    pass
  else
    drop
  endif
end-policy

route-policy IIX-SUMBAR-IN-V6
  if community matches-any COMM-GSHUT then
    set local-preference 0
  endif
  if destination in (::/0 ge 128 le 128) and community matches-any COMM-RTBH then
    set community (no-export) additive
    set local-preference 200
    pass
  elseif destination in (::/0 ge 12 le 48) then
    pass
  else
    drop
  endif
end-policy

route-policy IIX-SUMBAR-OUT-V4
  if destination in MY-RTBH-V4 then
    set community (65535:666) additive
    pass
  elseif destination in MY-PREFIX-V4 then
    set large-community IIX-SUMBAR-OUT-LC additive
    pass
  else
    drop
  endif
end-policy

route-policy IIX-SUMBAR-OUT-V6
  if destination in MY-PREFIX-V6 then
    set large-community IIX-SUMBAR-OUT-LC additive
    pass
  else
    drop
  endif
end-policy

! 4. Konfigurasi BGP (nonaktifkan enforce-first-as untuk Transparent RS)
router bgp 64512
 bgp router-id 198.51.100.1
 no bgp enforce-first-as
 neighbor-group IIX-SUMBAR-RS-V4
  remote-as 65530
  address-family ipv4 unicast
   route-policy IIX-SUMBAR-IN-V4 in
   route-policy IIX-SUMBAR-OUT-V4 out
  !
 !
 neighbor-group IIX-SUMBAR-RS-V6
  remote-as 65530
  address-family ipv6 unicast
   route-policy IIX-SUMBAR-IN-V6 in
   route-policy IIX-SUMBAR-OUT-V6 out
  !
 !
 neighbor 192.0.2.253
  use neighbor-group IIX-SUMBAR-RS-V4
 !
 neighbor 192.0.2.254
  use neighbor-group IIX-SUMBAR-RS-V4
 !
 neighbor 2001:db8:100::253
  use neighbor-group IIX-SUMBAR-RS-V6
 !
 neighbor 2001:db8:100::254
  use neighbor-group IIX-SUMBAR-RS-V6
 !
!
```

### 3.3 Cisco IOS-XE

```text
! 1. Static ARP/ND RTBH Blackhole Next-Hop
arp 192.0.2.250 0200.dead.beef ARPA
ipv6 neighbor 2001:db8:100::250 TenGigabitEthernet0/0/0 0200.dead.beef

! 2. Community Lists & Prefix Lists
ip bgp-community new-format
ip community-list standard CL-GSHUT permit 65535:0
ip community-list standard CL-RTBH permit 65535:666

ip prefix-list PL-MY-V4 seq 10 permit 198.51.100.0/24
ip prefix-list PL-MY-RTBH-V4 seq 10 permit 198.51.100.10/32
ip prefix-list PL-HOST-V4 seq 10 permit 0.0.0.0/0 ge 32 le 32
ip prefix-list PL-PEERING-V4 seq 10 permit 0.0.0.0/0 ge 8 le 24

ipv6 prefix-list PL-MY-V6 seq 10 permit 2001:db8:200::/48
ipv6 prefix-list PL-HOST-V6 seq 10 permit ::/0 ge 128 le 128
ipv6 prefix-list PL-PEERING-V6 seq 10 permit ::/0 ge 12 le 48

! 3. Route-Map Inbound (Graceful Shutdown + RTBH)
route-map RM-IIX-SUMBAR-IN-V4 permit 10
 match ip address prefix-list PL-HOST-V4
 match community CL-RTBH
 set local-preference 200
 set community no-export additive
!
route-map RM-IIX-SUMBAR-IN-V4 permit 20
 match ip address prefix-list PL-PEERING-V4
 match community CL-GSHUT
 set local-preference 0
!
route-map RM-IIX-SUMBAR-IN-V4 permit 30
 match ip address prefix-list PL-PEERING-V4
!

! 4. Route-Map Outbound (RTBH + Large Communities)
route-map RM-IIX-SUMBAR-OUT-V4 permit 10
 match ip address prefix-list PL-MY-RTBH-V4
 set community 65535:666 additive
!
route-map RM-IIX-SUMBAR-OUT-V4 permit 20
 match ip address prefix-list PL-MY-V4
 set large-community 65530:101:64513 65530:0:64514 additive
!

! 5. BGP Session (pastikan no bgp enforce-first-as aktif)
router bgp 64512
 bgp router-id 198.51.100.1
 no bgp enforce-first-as
 neighbor 192.0.2.253 remote-as 65530
 neighbor 192.0.2.254 remote-as 65530
 neighbor 2001:db8:100::253 remote-as 65530
 neighbor 2001:db8:100::254 remote-as 65530
 !
 address-family ipv4 unicast
  neighbor 192.0.2.253 activate
  neighbor 192.0.2.253 send-community both
  neighbor 192.0.2.253 route-map RM-IIX-SUMBAR-IN-V4 in
  neighbor 192.0.2.253 route-map RM-IIX-SUMBAR-OUT-V4 out
  neighbor 192.0.2.254 activate
  neighbor 192.0.2.254 send-community both
  neighbor 192.0.2.254 route-map RM-IIX-SUMBAR-IN-V4 in
  neighbor 192.0.2.254 route-map RM-IIX-SUMBAR-OUT-V4 out
 exit-address-family
```

### 3.4 Juniper Junos

```junos
# 1. Static ARP/ND RTBH Blackhole Next-Hop pada antarmuka Peering LAN
set interfaces xe-0/0/0 unit 0 family inet address 192.0.2.10/24 arp 192.0.2.250 mac 02:00:de:ad:be:ef
set interfaces xe-0/0/0 unit 0 family inet6 address 2001:db8:100::10/64 ndp 2001:db8:100::250 mac 02:00:de:ad:be:ef

# 2. Definisi Community (RFC 8092 Large + Well-Known)
set policy-options community COMM-GSHUT members 65535:0
set policy-options community COMM-RTBH members 65535:666
set policy-options community COMM-NO-EXPORT members no-export
set policy-options community LC-PREPEND-1X-64513 members large:65530:101:64513
set policy-options community LC-NO-ANNOUNCE-64514 members large:65530:0:64514

# 3. Policy Inbound dari RS1 & RS2
set policy-options policy-statement IIX-SUMBAR-IN term GSHUT from community COMM-GSHUT
set policy-options policy-statement IIX-SUMBAR-IN term GSHUT then local-preference 0
set policy-options policy-statement IIX-SUMBAR-IN term GSHUT then next term

set policy-options policy-statement IIX-SUMBAR-IN term RTBH-V4 from family inet
set policy-options policy-statement IIX-SUMBAR-IN term RTBH-V4 from route-filter 0.0.0.0/0 prefix-length-range /32-/32
set policy-options policy-statement IIX-SUMBAR-IN term RTBH-V4 from community COMM-RTBH
set policy-options policy-statement IIX-SUMBAR-IN term RTBH-V4 then community add COMM-NO-EXPORT
set policy-options policy-statement IIX-SUMBAR-IN term RTBH-V4 then local-preference 200
set policy-options policy-statement IIX-SUMBAR-IN term RTBH-V4 then accept

set policy-options policy-statement IIX-SUMBAR-IN term RTBH-V6 from family inet6
set policy-options policy-statement IIX-SUMBAR-IN term RTBH-V6 from route-filter ::/0 prefix-length-range /128-/128
set policy-options policy-statement IIX-SUMBAR-IN term RTBH-V6 from community COMM-RTBH
set policy-options policy-statement IIX-SUMBAR-IN term RTBH-V6 then community add COMM-NO-EXPORT
set policy-options policy-statement IIX-SUMBAR-IN term RTBH-V6 then local-preference 200
set policy-options policy-statement IIX-SUMBAR-IN term RTBH-V6 then accept

set policy-options policy-statement IIX-SUMBAR-IN term NORMAL-V4 from family inet
set policy-options policy-statement IIX-SUMBAR-IN term NORMAL-V4 from route-filter 0.0.0.0/0 prefix-length-range /8-/24
set policy-options policy-statement IIX-SUMBAR-IN term NORMAL-V4 then accept

set policy-options policy-statement IIX-SUMBAR-IN term NORMAL-V6 from family inet6
set policy-options policy-statement IIX-SUMBAR-IN term NORMAL-V6 from route-filter ::/0 prefix-length-range /12-/48
set policy-options policy-statement IIX-SUMBAR-IN term NORMAL-V6 then accept

set policy-options policy-statement IIX-SUMBAR-IN term REJECT-ALL then reject

# 4. Policy Outbound ke RS1 & RS2
set policy-options policy-statement IIX-SUMBAR-OUT term MY-RTBH from route-filter 198.51.100.10/32 exact
set policy-options policy-statement IIX-SUMBAR-OUT term MY-RTBH then community add COMM-RTBH
set policy-options policy-statement IIX-SUMBAR-OUT term MY-RTBH then accept

set policy-options policy-statement IIX-SUMBAR-OUT term MY-V4 from route-filter 198.51.100.0/24 exact
set policy-options policy-statement IIX-SUMBAR-OUT term MY-V4 then community add LC-PREPEND-1X-64513
set policy-options policy-statement IIX-SUMBAR-OUT term MY-V4 then community add LC-NO-ANNOUNCE-64514
set policy-options policy-statement IIX-SUMBAR-OUT term MY-V4 then accept

set policy-options policy-statement IIX-SUMBAR-OUT term MY-V6 from route-filter 2001:db8:200::/48 exact
set policy-options policy-statement IIX-SUMBAR-OUT term MY-V6 then community add LC-PREPEND-1X-64513
set policy-options policy-statement IIX-SUMBAR-OUT term MY-V6 then accept

set policy-options policy-statement IIX-SUMBAR-OUT term REJECT-ALL then reject

# 5. BGP Group ke RS1 & RS2
set protocols bgp group IIX-SUMBAR-RS type external
set protocols bgp group IIX-SUMBAR-RS peer-as 65530
set protocols bgp group IIX-SUMBAR-RS import IIX-SUMBAR-IN
set protocols bgp group IIX-SUMBAR-RS export IIX-SUMBAR-OUT
set protocols bgp group IIX-SUMBAR-RS neighbor 192.0.2.253
set protocols bgp group IIX-SUMBAR-RS neighbor 192.0.2.254
set protocols bgp group IIX-SUMBAR-RS neighbor 2001:db8:100::253
set protocols bgp group IIX-SUMBAR-RS neighbor 2001:db8:100::254
```

### 3.5 FRR (FRRouting)

```text
! Catatan OS Linux: tambahkan static ARP/ND RTBH pada interface Peering LAN (mis. eth1):
!   ip neigh replace 192.0.2.250 lladdr 02:00:de:ad:be:ef dev eth1 nud permanent
!   ip -6 neigh replace 2001:db8:100::250 lladdr 02:00:de:ad:be:ef dev eth1 nud permanent

bgp community-list standard CL-GSHUT permit graceful-shutdown
bgp community-list standard CL-RTBH permit blackhole

ip prefix-list PL-MY-V4 seq 10 permit 198.51.100.0/24
ip prefix-list PL-MY-RTBH-V4 seq 10 permit 198.51.100.10/32
ip prefix-list PL-HOST-V4 seq 10 permit 0.0.0.0/0 ge 32 le 32
ip prefix-list PL-PEERING-V4 seq 10 permit 0.0.0.0/0 ge 8 le 24

ipv6 prefix-list PL-MY-V6 seq 10 permit 2001:db8:200::/48
ipv6 prefix-list PL-HOST-V6 seq 10 permit ::/0 ge 128 le 128
ipv6 prefix-list PL-PEERING-V6 seq 10 permit ::/0 ge 12 le 48

route-map RM-IIX-IN-V4 permit 10
 match ip address prefix-list PL-HOST-V4
 match community CL-RTBH
 set local-preference 200
 set community no-export additive
!
route-map RM-IIX-IN-V4 permit 20
 match ip address prefix-list PL-PEERING-V4
 match community CL-GSHUT
 set local-preference 0
!
route-map RM-IIX-IN-V4 permit 30
 match ip address prefix-list PL-PEERING-V4
!

route-map RM-IIX-IN-V6 permit 10
 match ipv6 address prefix-list PL-HOST-V6
 match community CL-RTBH
 set local-preference 200
 set community no-export additive
!
route-map RM-IIX-IN-V6 permit 20
 match ipv6 address prefix-list PL-PEERING-V6
 match community CL-GSHUT
 set local-preference 0
!
route-map RM-IIX-IN-V6 permit 30
 match ipv6 address prefix-list PL-PEERING-V6
!

route-map RM-IIX-OUT-V4 permit 10
 match ip address prefix-list PL-MY-RTBH-V4
 set community blackhole additive
!
route-map RM-IIX-OUT-V4 permit 20
 match ip address prefix-list PL-MY-V4
 set large-community 65530:101:64513 65530:0:64514 additive
!

route-map RM-IIX-OUT-V6 permit 10
 match ipv6 address prefix-list PL-MY-V6
 set large-community 65530:101:64513 additive
!

router bgp 64512
 bgp router-id 198.51.100.1
 no bgp enforce-first-as
 neighbor IIX-RS peer-group
 neighbor IIX-RS remote-as 65530
 neighbor 192.0.2.253 peer-group IIX-RS
 neighbor 192.0.2.254 peer-group IIX-RS
 neighbor 2001:db8:100::253 peer-group IIX-RS
 neighbor 2001:db8:100::254 peer-group IIX-RS
 !
 address-family ipv4 unicast
  neighbor 192.0.2.253 route-map RM-IIX-IN-V4 in
  neighbor 192.0.2.253 route-map RM-IIX-OUT-V4 out
  neighbor 192.0.2.254 route-map RM-IIX-IN-V4 in
  neighbor 192.0.2.254 route-map RM-IIX-OUT-V4 out
 exit-address-family
 !
 address-family ipv6 unicast
  neighbor 2001:db8:100::253 activate
  neighbor 2001:db8:100::253 route-map RM-IIX-IN-V6 in
  neighbor 2001:db8:100::253 route-map RM-IIX-OUT-V6 out
  neighbor 2001:db8:100::254 activate
  neighbor 2001:db8:100::254 route-map RM-IIX-IN-V6 in
  neighbor 2001:db8:100::254 route-map RM-IIX-OUT-V6 out
 exit-address-family
!
```

### 3.6 BIRD 2

```text
# Catatan OS Linux: tambahkan static ARP/ND RTBH pada interface Peering LAN (mis. eth1):
#   ip neigh replace 192.0.2.250 lladdr 02:00:de:ad:be:ef dev eth1 nud permanent
#   ip -6 neigh replace 2001:db8:100::250 lladdr 02:00:de:ad:be:ef dev eth1 nud permanent

define MY_ASN = 64512;
define RS_ASN = 65530;

filter iix_sumbar_in_v4 {
    if (65535, 0) ~ bgp_community then {
        bgp_local_pref = 0;
    }
    if net.len = 32 && (65535, 666) ~ bgp_community then {
        bgp_local_pref = 200;
        bgp_community.add((65535, 65281)); # no-export
        accept;
    }
    if net.len >= 8 && net.len <= 24 then accept;
    reject;
}

filter iix_sumbar_in_v6 {
    if (65535, 0) ~ bgp_community then {
        bgp_local_pref = 0;
    }
    if net.len = 128 && (65535, 666) ~ bgp_community then {
        bgp_local_pref = 200;
        bgp_community.add((65535, 65281)); # no-export
        accept;
    }
    if net.len >= 12 && net.len <= 48 then accept;
    reject;
}

filter iix_sumbar_out_v4 {
    if net = 198.51.100.10/32 then {
        bgp_community.add((65535, 666));
        accept;
    }
    if net = 198.51.100.0/24 then {
        bgp_large_community.add((RS_ASN, 101, 64513));
        bgp_large_community.add((RS_ASN, 0, 64514));
        accept;
    }
    reject;
}

filter iix_sumbar_out_v6 {
    if net = 2001:db8:200::/48 then {
        bgp_large_community.add((RS_ASN, 101, 64513));
        accept;
    }
    reject;
}

template bgp iix_sumbar_rs {
    local as MY_ASN;
    enforce first off;
    ipv4 {
        import filter iix_sumbar_in_v4;
        export filter iix_sumbar_out_v4;
    };
}

template bgp iix_sumbar_rs6 {
    local as MY_ASN;
    enforce first off;
    ipv6 {
        import filter iix_sumbar_in_v6;
        export filter iix_sumbar_out_v6;
    };
}

protocol bgp rs1_pyk_v4 from iix_sumbar_rs {
    neighbor 192.0.2.253 as RS_ASN;
}

protocol bgp rs2_pdg_v4 from iix_sumbar_rs {
    neighbor 192.0.2.254 as RS_ASN;
}

protocol bgp rs1_pyk_v6 from iix_sumbar_rs6 {
    neighbor 2001:db8:100::253 as RS_ASN;
}

protocol bgp rs2_pdg_v6 from iix_sumbar_rs6 {
    neighbor 2001:db8:100::254 as RS_ASN;
}
```
