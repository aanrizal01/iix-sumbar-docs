# NOC, Jendela Maintenance & SLA (`IIX-Sumbar`)

Dokumen ini menjelaskan kanal komunikasi resmi NOC publik, tata kelola operasional multi-operator yang netral, prosedur pemeliharaan terencana menggunakan *Graceful Shutdown*, kebijakan *Emergency Disconnect*, serta target ketersediaan layanan (*Service Level Agreement* / SLA) **`IIX-Sumbar`**.

---

## 1. Kontak NOC Publik & Tata Kelola Netral

Operasional harian `IIX-Sumbar` dijalankan oleh **Tim NOC Bersama** yang bersifat multi-operator dan netral (minimal `2–3` administrator teknis dari entitas anggota berbeda) di bawah mandat **Ketua Bidang IX dan Data Center Pengurus Wilayah APJII Sumatera Barat**, dengan prinsip *four-eyes change management* pada setiap perubahan konfigurasi inti.

| Keperluan | Alamat Email Resmi | Ruang Lingkup |
| --- | --- | --- |
| **Operasional & Insiden NOC** | `noc@sumbar.apjii.or.id` | Pelaporan gangguan, permintaan perubahan MAC terencana, notifikasi maintenance, dan koordinasi insiden |
| **Peering & Onboarding** | `peering@sumbar.apjii.or.id` | Pendaftaran anggota baru, jadwal *Quarantine VLAN*, pembaruan `AS-SET`/PeeringDB, dan *Open Interconnect* |
| **Bendahara Pengwil / Tim Teknis** | `aan@sumbar.apjii.or.id` | Koordinasi teknis, tata kelola, dan dokumentasi standar operasional |

- **Ketua Pengurus Wilayah APJII Sumatera Barat:** Darmawi (`PT. Marawa Transmisi Media`)
- **Ketua Bidang IX dan Data Center:** Amirullah (`PT Gnet Biaro Data`)
- **Bendahara Pengurus Wilayah APJII Sumatera Barat / Tim Teknis:** Aan Rizal (`aan@sumbar.apjii.or.id`)

> Untuk keamanan dan privasi, kanal komunikasi resmi publik `IIX-Sumbar` hanya menggunakan alamat email organisasi di atas. Jalur kontak eskalasi cepat antar-NOC anggota diberikan secara tertutup kepada PIC teknis anggota aktif setelah proses onboarding selesai.

---

## 2. Jendela Pemeliharaan (*Maintenance Window*)

### 2.1 Jadwal Standar & Pemberitahuan
- **Jendela Pemeliharaan Standar:** **`00:00 – 04:00 WIB`** (di luar jam sibuk trafik regional Sumatera Barat).
- **Maintenance Besar** *(upgrade sistem operasi switch, penggantian perangkat keras, migrasi arsitektur trunk)*: pemberitahuan resmi dikirim minimal **`H-7`** kalender sebelum eksekusi.
- **Maintenance Rutin** *(patching OS VM Route Server, pembaruan daemon BGP, validator RPKI, atau portal)*: pemberitahuan resmi dikirim minimal **`H-3`** kalender sebelum eksekusi.
- **Maintenance Keamanan Darurat** *(patching kerentanan zero-day kritis)*: pemberitahuan minimal **`2` jam** sebelum eksekusi dengan mengutamakan pengalihan trafik tanpa gangguan.

### 2.2 Prosedur Wajib *Graceful Shutdown* (`RFC 8326`)
Pemeliharaan pada **`RS1`** (Node 1 Kota Payakumbuh) dan **`RS2`** (Node 2 Kota Padang) **tidak pernah dilakukan secara bersamaan**. Urutan eksekusi standar NOC:

1. **Verifikasi Pra-Eksekusi:** Memastikan Route Server pasangan dalam kondisi sehat (`Established` dengan mayoritas anggota dan validasi RPKI tersinkronisasi) serta menyimpan *snapshot* konfigurasi untuk *rollback*.
2. **Aktivasi Community `65535:0`:** Route Server target menyematkan Well-Known Community **`65535:0` (`GRACEFUL_SHUTDOWN`)** pada seluruh rute keluar.
3. **Masa Tunggu Konvergensi (`5–10` menit):** Memberikan waktu bagi router seluruh anggota untuk menurunkan `LOCAL_PREF` rute dari RS target menjadi `0` dan mengalihkan preferensi ke RS pasangan tanpa *packet loss*.
4. **Eksekusi & Validasi:** Melakukan pemeliharaan, menguji validasi sintaks konfigurasi, memastikan sesi BGP dan validator RPKI kembali normal, lalu mencabut community `65535:0`.
5. **Laporan Selesai:** Mengirimkan *Post-Maintenance Notice* ke seluruh anggota. Apabila terjadi kendala melampaui `50%` durasi jendela, tim NOC menjalankan *rollback* segera ke konfigurasi valid terakhir.

---

## 3. Kebijakan *Emergency Disconnect* & Syarat Re-Koneksi

### 3.1 Pemicu Pemutusan Darurat
Demi melindungi seluruh anggota lain yang terhubung ke Peering LAN bersama, tim NOC `IIX-Sumbar` berwenang dan wajib melakukan **isolasi atau pemutusan port secara sepihak tanpa menunggu persetujuan anggota** apabila terdeteksi salah satu kondisi objektif berikut:

1. **L2 Loop atau Broadcast/Multicast Storm** bersumber dari port anggota yang membahayakan stabilitas switch fabric atau trunk antar-node.
2. **Pelanggaran *Port-Security* / *MAC Flapping* Masif** yang berulang dan mengganggu tabel forwarding Peering LAN.
3. ***Route Leak* atau *BGP Hijack*** (termasuk pengumuman prefix pihak ketiga tanpa otorisasi atau penyalahgunaan transit antar-IXP).
4. **Serangan DDoS Masif / Trafik *Spoofed*** bersumber dari port anggota yang mengancam kapasitas fabric atau trunk antar-node.
5. **Pelanggaran AUP Berat**, seperti penyuntikan paket DHCP/IPv6 RA *rogue* atau *pointing default route* ilegal.

### 3.2 Proses Isolasi & Notifikasi
1. **Isolasi Seketika (target `< 5` menit sejak deteksi):** Port dipindahkan ke **`VLAN 999` (*Quarantine VLAN*)** atau di-*shutdown* secara administratif, disertai penonaktifan sementara sesi BGP pada `RS1` & `RS2`.
2. **Pengumpulan Bukti Teknis:** NOC menyimpan bukti forensik operasional berupa cuplikan log switch, *counter* pelanggaran, capture paket/sFlow, dan log BGP/RPKI.
3. **Notifikasi Resmi (target `<= 15` menit pasca-isolasi):** NOC mengirimkan *Emergency Disconnect Notice* lengkap dengan waktu kejadian, penyebab objektif, dan bukti teknis kepada PIC anggota terkait serta Ketua Bidang IX dan Data Center Pengwil APJII Sumatera Barat.

### 3.3 Syarat Wajib Re-Koneksi
Port yang terkena *Emergency Disconnect* **tidak dapat langsung diaktifkan kembali di `VLAN 100`**. Anggota wajib:
1. Menyampaikan penjelasan akar masalah (*Root Cause Analysis* singkat) dan tindakan korektif yang telah diterapkan pada router/jaringan internal.
2. Menjalani uji ulang pada **`VLAN 999` (*Quarantine VLAN*)** dan memperoleh hasil audit `0` paket terlarang sesuai [Onboarding & Quarantine VLAN](onboarding-quarantine.md).

---

## 4. Klasifikasi Insiden & Target Respon

| Tingkat | Definisi Insiden | Target Respon Awal (MTTA) | Target Pemulihan (MTTR) |
| :---: | --- | :---: | :---: |
| **P1 (Kritis)** | Gangguan total Peering LAN pada 1 node, switch utama down, kedua Route Server down, atau broadcast storm massal | `<= 15 menit` | `<= 2 jam` |
| **P2 (Tinggi)** | Gangguan trunk antar-node (`Payakumbuh <-> Padang`), salah satu Route Server (`RS1`/`RS2`) down, atau validator RPKI gagal sinkronisasi `> 2` jam | `<= 30 menit` | `<= 4 jam` |
| **P3 (Menengah)** | Gangguan 1 port anggota, degradasi daya optik SFP/SFP+, pelanggaran port-security tunggal, atau gangguan portal/grafik | `<= 2 jam` | `<= 8 jam` |
| **P4 (Rendah)** | Permintaan onboarding, perubahan MAC terencana, pembaruan data PeeringDB/IRR, atau permintaan informasi teknis | `<= 1 hari kerja` | `<= 3 hari kerja` |

---

## 5. Target SLA Ketersediaan (`>= 99,9%`)

- **Target Ketersediaan Per Node:** Minimal **`99,9%`** per bulan kalender.
- **Formula Perhitungan:**

```text
Ketersediaan (%) = ((Total Menit Bulan - Unplanned Downtime Menit) / Total Menit Bulan) * 100%
```

Pada bulan 30 hari (`43.200` menit), batas maksimum *unplanned downtime* per node adalah **`<= 43,2` menit per bulan**.

- **Pengecualian Perhitungan SLA:**
  1. Jendela *Planned Maintenance* yang diumumkan sesuai ketentuan Bagian 2.
  2. Kejadian keadaan kahar (*force majeure*), seperti bencana alam atau gangguan pasokan energi eksternal di luar kapasitas cadangan fasilitas colocation.
  3. Gangguan yang bersumber dari perangkat router, kesalahan konfigurasi, atau sambungan *last-mile* milik anggota.
