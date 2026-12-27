# Onboarding Member & *Quarantine VLAN* (`IIX-Sumbar`)

Setiap anggota baru, penambahan atau perubahan port fisik, penggantian perangkat router BGP, maupun pemulihan pasca-insiden **wajib melalui tahapan *Quarantine VLAN* (`VLAN 999` lokal node)** sebelum dihubungkan ke Peering LAN produksi (`VLAN 100`).

---

## 1. Alur Onboarding Langkah demi Langkah

| Tahap | Deskripsi | Pelaksana |
| :---: | --- | --- |
| **1** | Pengajuan keanggotaan (Anggota APJII Sumbar, *Direct Member*, atau *Open Interconnect*) dan penandatanganan PKS / MLPA. | Calon Anggota & Bidang IX Pengwil APJII Sumbar |
| **2** | Verifikasi kelengkapan data routing publik: objek **IRR (`AS-SET`, `route`/`route6`)**, **ROA RPKI**, dan profil **PeeringDB**. | Calon Anggota & NOC `IIX-Sumbar` |
| **3** | Instalasi *cross-connect* atau circuit **Jartup berizin** (`MTU 1500`) menuju node terkait dan verifikasi daya optik SFP/SFP+ (`Rx/Tx dBm`). | Calon Anggota, Co-Host/Jartup & NOC |
| **4** | Penempatan port di **`VLAN 999` (*Quarantine VLAN* lokal node)** selama `24–72` jam untuk audit paket `tcpdump`, uji MTU, dan uji sesi BGP. | NOC `IIX-Sumbar` & Engineer Member |
| **5** | Penguncian `1` MAC address statis, pemindahan port ke **`VLAN 100` (Produksi)**, aktivasi sesi BGP Dual-Stack ke `RS1` & `RS2`, dan verifikasi di Looking Glass. | NOC `IIX-Sumbar` & Engineer Member |

---

## 2. Prasyarat Administrasi, IRR, RPKI & PeeringDB

Sebelum mengajukan jadwal terminasi port ke `peering@sumbar.apjii.or.id`, pastikan seluruh persyaratan berikut sudah selesai:

### 2.1 Administrasi & Identitas
- Nama PT/institusi legal sesuai akta/registrasi APNIC/IDNIC.
- Nomor ASN publik sah dan daftar kontak NOC teknis (email grup NOC & PIC).
- PKS / MLPA ditandatangani dan disetujui Ketua Bidang IX dan Data Center Pengwil APJII Sumatera Barat.

### 2.2 Objek IRR (`AS-SET`, `route`, `route6`)
- Buat dan pelihara objek `as-set` (contoh: `AS-CONTOH-SUMBAR`) di database APNIC, IDNIC, atau RADB yang mencakup ASN anggota serta ASN pelanggan downstream yang sah.
- Pastikan setiap prefix IPv4 (`/8`–`/24`) dan IPv6 (`/12`–`/48`) yang akan diumumkan memiliki objek `route` / `route6` yang cocok dengan origin ASN-nya.
- Uji dari komputer/server Linux sebelum onboarding dengan `bgpq4`:
  ```bash
  bgpq4 -4 -l test-v4 AS-CONTOH-SUMBAR
  bgpq4 -6 -l test-v6 AS-CONTOH-SUMBAR
  ```

### 2.3 Validasi RPKI (ROA)
- Terbitkan **Route Origin Authorization (ROA)** melalui portal MyAPNIC / IDNIC untuk seluruh prefix yang akan diumumkan ke `IIX-Sumbar`.
- Pastikan *MaxLength* pada ROA mencakup panjang prefix yang diiklankan agar tidak berstatus **`RPKI Invalid`** (yang akan langsung ditolak oleh `RS1` & `RS2`).

### 2.4 Profil PeeringDB
- Daftarkan atau perbarui objek jaringan (*Network*) pada [PeeringDB](https://www.peeringdb.com) dan pastikan kolom berikut terisi akurat:
  - `IRR as-set/route-set` (format `RIPE::AS-XXX` atau `APNIC::AS-XXX` / `RADB::AS-XXX`)
  - `IPv4 Prefixes` (`info_prefixes4`) dan `IPv6 Prefixes` (`info_prefixes6`) — digunakan otomatis untuk menentukan batas `max-prefix` sesi BGP
  - `NOC Contact` (email NOC aktif)

---

## 3. Checklist Audit *Quarantine VLAN* (`VLAN 999`)

Selama masa karantina (`24–72` jam; minimal `4` jam khusus re-koneksi darurat dengan persetujuan tertulis 2 personil NOC), host audit lokal akan menjalankan capture paket pada port anggota. Anggota dinyatakan **LULUS** hanya apabila seluruh butir di bawah menghasilkan **`0` pelanggaran**:

| Item Pemeriksaan | Indikator / Filter | Kriteria Lulus |
| --- | --- | --- |
| **Jumlah MAC Address** | Observasi `ether src` & tabel FDB | Tepat **`1` MAC address** unik (MAC router BGP member) |
| **Spanning Tree / BPDU** | `stp` (`01:80:c2:00:00:00`) | **`0` paket** |
| **LLDP** | EtherType `0x88cc` | **`0` paket** |
| **CDP / VTP / DTP** | Multicast `01:00:0c:cc:cc:cc` | **`0` paket** |
| **MNDP (MikroTik)** | `UDP port 5678` | **`0` paket** |
| **DHCPv4 & DHCPv6** | `UDP 67/68`, `UDP 546/547` | **`0` paket** |
| **IPv6 Router Advertisement** | `ICMPv6 Type 134` | **`0` paket** |
| **IGP & FHRP Multicast** | `OSPF (89)`, `VRRP (112)`, `PIM (103)`, `HSRP (UDP 1985)` | **`0` paket** |
| **EtherType Non-Whitelist** | Selain `0x0800`, `0x0806`, `0x86DD` | **`0` paket** |
| **Uji MTU Murni `1500`** | `ping -M do -s 1472` (IPv4) & `ping6 -s 1452` (IPv6) | `0%` packet loss, tanpa fragmentasi |
| **Uji Sesi BGP** | Pengumuman prefix ke host uji karantina | Sesuai IRR & RPKI Valid, `0` bogon, `0` default route |

> **Subnet Uji Karantina (Fase 0):** Node 1 (`Pekanbaru`) menggunakan ruang dokumentasi `198.51.100.0/24` & `2001:db8:999:1::/64`; Node 2 (`Kota Padang`) menggunakan `203.0.113.0/24` & `2001:db8:999:2::/64`. Alamat IP uji dan gateway karantina spesifik akan dikirimkan NOC saat tiket onboarding disetujui.

---

## 4. Uji Mandiri Kebersihan Port di Lab Member (`audit-quarantine.sh`)

Untuk mempercepat proses onboarding dan memastikan router Anda lulus audit pada percobaan pertama, `IIX-Sumbar` menyediakan skrip audit publik [`tools/audit-quarantine.sh`](https://github.com/aanrizal01/iix-sumbar-docs/blob/main/tools/audit-quarantine.sh) yang dapat dijalankan langsung oleh engineer anggota di lab mereka.

### 4.1 Persiapan Uji Lab
1. Hubungkan langsung antarmuka router BGP yang akan dipakai ke `IIX-Sumbar` ke sebuah PC/VM Linux (`Debian`/`Ubuntu`) yang memiliki paket `tcpdump`, `gawk`, dan `coreutils` terpasang.
2. Konfigurasikan IP uji pada router dan host Linux, lalu aktifkan seluruh hardening Layer 2 pada router sesuai [Standar Teknis L2 & L3](technical-standards.md).

### 4.2 Menjalankan Skrip *Self-Check*

```bash
# 1. Unduh dan beri izin eksekusi skrip audit publik
chmod +x tools/audit-quarantine.sh

# 2. Periksa dependensi (tcpdump, awk, sort, timeout)
./tools/audit-quarantine.sh --check-deps

# 3. Jalankan audit capture langsung selama 5 menit (300 detik)
#    Ganti eth1, AS64512, dan MAC address sesuai antarmuka router lab Anda
sudo ./tools/audit-quarantine.sh \
  --iface eth1 \
  --member-asn AS64512 \
  --expected-mac aa:bb:cc:dd:ee:ff \
  --duration 300 \
  --output-dir ./quarantine-selfcheck

# 4. Opsional: analisis ulang file PCAP offline
./tools/audit-quarantine.sh \
  --pcap ./quarantine-selfcheck/quarantine-AS64512-*.pcap \
  --member-asn AS64512 \
  --expected-mac aa:bb:cc:dd:ee:ff \
  --audit-mac 00:11:22:33:44:55 \
  --output-dir ./quarantine-selfcheck
```

### 4.3 Verifikasi Uji MTU `1500` Murni
Selama atau sesudah capture berjalan, pastikan uji paket tidak terfragmentasi ke gateway uji berhasil `0%` loss:

```bash
# Uji MTU 1500 IPv4 (1472 payload + 20 IP header + 8 ICMP header = 1500 byte)
ping -c 10 -M do -s 1472 <IP_GATEWAY_UJI_V4>

# Uji MTU 1500 IPv6 (1452 payload + 40 IPv6 header + 8 ICMPv6 header = 1500 byte)
ping6 -c 10 -M do -s 1452 <IP_GATEWAY_UJI_V6>
```

Apabila laporan `audit-quarantine.sh` menampilkan **`STATUS AKHIR : PASS`** dan uji MTU `1500` lulus tanpa fragmentasi, router Anda siap memasuki *Quarantine VLAN* `IIX-Sumbar` dan melanjutkan ke tahap *cutover* produksi.

---

## 5. Tahap Cutover ke Produksi (`VLAN 100`)

Setelah NOC menyatakan audit *Quarantine VLAN* lulus:
1. NOC mengunci `1` MAC address resmi router Anda pada *port-security* switch dan memindahkan port dari `VLAN 999` ke **`VLAN 100`**.
2. Engineer anggota mengganti alamat IP antarmuka ke alokasi Peering LAN produksi IPv4 & IPv6 dan mengaktifkan sesi eBGP ke **`RS1`** dan **`RS2`**.
3. NOC mengubah status port menjadi `Connected` sehingga konfigurasi `RS1` & `RS2` diperbarui otomatis pada siklus sinkronisasi berikutnya (atau dipicu segera pada jendela cutover).
4. Verifikasi akhir: kedua sesi BGP Dual-Stack `Established`, prefix tampil berstatus diterima di [Looking Glass `IIX-Sumbar`](https://portal.iix-sumbar.id/lg), dan data keanggotaan otomatis muncul pada **IX-F Member Export JSON**.
