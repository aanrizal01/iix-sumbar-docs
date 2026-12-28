# Dokumentasi Publik Resmi `IIX-Sumbar`

**`IIX-Sumbar` (Indonesia Internet Exchange — Pengurus Wilayah APJII Sumatera Barat)** adalah infrastruktur pertukaran trafik internet regional yang netral dan dikelola bersama oleh **Pengurus Wilayah APJII Sumatera Barat**, dengan arsitektur **100% Intra-Sumatera Barat**.

Portal dokumentasi ini (`https://aanrizal01.github.io/iix-sumbar-docs/`) menyediakan panduan teknis publik, kebijakan penggunaan (*Acceptable Use Policy*), standar konfigurasi Layer 2 & Layer 3, panduan BGP Communities, prosedur *onboarding* melalui *Quarantine VLAN*, serta informasi operasional NOC dan SLA bagi seluruh calon anggota maupun anggota aktif.

---

## Ringkasan Arsitektur Multi-Node (`1 Peering LAN Bersama` — 100% Sumatera Barat)

| Parameter | Spesifikasi Publik |
| --- | --- |
| **Pengelola** | Pengurus Wilayah APJII Sumatera Barat (aset bersama, tata kelola netral) |
| **Model Jaringan** | Multi-Node pada `1 Peering LAN Bersama` (Dual-Stack IPv4 & IPv6, 100% Intra-Sumatera Barat) |
| **Node 1 (Fase 1 *Pilot Project*)** | **`Kota Payakumbuh`** — lokasi *pilot* dataran tinggi *inland* Sumatera Barat (*geo-redundant* & bebas risiko tsunami pesisir) |
| **Node 2 (Fase 2 Ekspansi)** | **`Kota Padang`** — akses langsung ISP Kota Padang, Perguruan Tinggi/Kampus, dan Pemerintah Daerah (*Direct Member*) |
| **Ekspansi Regional Lanjutan** | Opsi Node 3 **`Bukittinggi`** serta penguatan koridor **`Solok`** (evolusi **EVPN-VXLAN + BGP ECMP + ARP/ND suppression** saat `>= 3` node aktif) |
| **Interkoneksi Antar-Node** | Rancangan **Dual-Path Ring Sumatera Barat** (`Payakumbuh <-> Kota Padang` via Ring Utara Padang Panjang/Bukittinggi `~3–5 ms` & Ring Selatan Solok/Ombilin) |
| **MTU Peering LAN** | `1500` byte murni end-to-end |
| **Route Server** | Active-Active High Availability (`RS1` Kota Payakumbuh & `RS2` Kota Padang), Transparent AS, RPKI ROV Strict, IRR Strict |
| **Standar Acuan** | Kebijakan Teknis IIX APJII Pusat, MANRS for IXPs, Euro-IX / IX-F BCP |
| **Target SLA Ketersediaan** | `>= 99,9%` per node per bulan kalender |

---

## Kepatuhan Regulasi Komdigi & Netralitas Ekosistem

1. **100% Pertukaran Trafik Domestik RI:** `IIX-Sumbar` secara ketat hanya memfasilitasi pertukaran trafik domestik Republik Indonesia sesuai batasan izin ISP non-NAP. Anggota dilarang men-transit-kan trafik internasional atau menjembatani trafik antar-IXP melalui port `IIX-Sumbar`.
2. **Transport Jartup Berizin (`MTU 1500`):** Seluruh sambungan *last-mile* anggota serta trunk Layer 2 antar-node (`Payakumbuh <-> Kota Padang` dan node ekspansi regional) wajib menggunakan penyelenggara **Jaringan Tetap Tertutup (Jartup) berizin** yang mendukung `MTU 1500` byte murni end-to-end.
3. **Tata Kelola Netral & Inklusif:** Netralitas `IIX-Sumbar` mengacu pada tata kelola IXP bersama oleh Pengwil APJII Sumatera Barat, kendali operasional oleh **Tim NOC Multi-Operator**, serta kesetaraan akses *cross-connect* lintas penyelenggara Jartup tanpa diskriminasi teknis maupun komersial. Penempatan lokasi *pilot* dan ekspansi di seluruh Sumatera Barat ditetapkan secara kolektif dan terbuka bagi fasilitas data center yang memenuhi standar teknis. Seluruh direktori keanggotaan resmi diurutkan secara objektif menaik berdasarkan nomor ASN dan menggunakan nama PT/institusi legal sesuai data PeeringDB/APNIC/IDNIC. Layanan pengukuran jaringan lokal (**Ookla Speedtest** dan **nPerf**) di `IIX-Sumbar` bersifat netral dan terbuka setara bagi seluruh server pengukuran milik ISP lokal APJII Sumatera Barat, ISP nasional, maupun operator lintas-wilayah yang beroperasi di Sumatera Barat.

---

## Kategori Keanggotaan & Skema *Open Interconnect*

`IIX-Sumbar` terbuka bagi tiga kategori peserta yang memenuhi syarat teknis dan administratif:

1. **Anggota APJII Sumatera Barat:** Penyelenggara Jasa Internet (ISP) anggota APJII wilayah Sumatera Barat.
2. **Direct Member:** Perguruan tinggi/kampus, lembaga riset, dan instansi Pemerintah Daerah di Sumatera Barat yang memiliki ASN publik serta blok IP terdaftar.
3. **Peserta *Open Interconnect*:** ISP Nasional, operator lintas-wilayah yang beroperasi di Sumatera Barat, serta penyedia konten/CDN melalui skema kontribusi port berjenjang (`1G` / `10G` / `100G`) guna mendukung kemandirian operasional infrastruktur bersama Pengwil APJII Sumatera Barat.

Daftar anggota aktif yang berstatus `Connected` pada Peering LAN produksi akan dipublikasikan otomatis dalam format **IX-F Member Export JSON** dan disinkronkan ke **PeeringDB** begitu Fase 1 resmi *go-live*.

---

## Tautan Layanan Publik

| Layanan | Tautan / Status | Keterangan |
| --- | --- | --- |
| **Portal Dokumentasi (ID)** | [https://aanrizal01.github.io/iix-sumbar-docs/](https://aanrizal01.github.io/iix-sumbar-docs/) | Dokumentasi teknis & SOP publik `IIX-Sumbar` (Bahasa Indonesia) |
| **Documentation Portal (EN)** | [https://aanrizal01.github.io/iix-sumbar-docs/en/](https://aanrizal01.github.io/iix-sumbar-docs/en/) | Official public technical documentation in English |
| **Repositori GitHub** | [https://github.com/aanrizal01/iix-sumbar-docs](https://github.com/aanrizal01/iix-sumbar-docs) | Sumber dokumentasi publik & skrip *self-check* |
| **PeeringDB** | [https://www.peeringdb.com](https://www.peeringdb.com) | Profil resmi `IIX-Sumbar` disinkronkan dari IX-F Member Export JSON saat Fase 1 *go-live* |
| **Looking Glass (`Birdseye`) & IX-F JSON** | *Disiapkan untuk Fase 1 Go-Live* | URL resmi Looking Glass read-only & endpoint IX-F JSON akan diumumkan NOC saat layanan produksi aktif |

---

## Indeks Dokumentasi

| Dokumen | Deskripsi |
| --- | --- |
| [Acceptable Use Policy (AUP)](./docs/aup.md) | Aturan penggunaan yang mengikat bagi seluruh calon dan anggota aktif `IIX-Sumbar` |
| [Standar Teknis Layer 2 & Layer 3](./docs/technical-standards.md) | Port hygiene, `MTU 1500`, `1 port = 1 MAC`, LACP, Dual-Stack, MANRS, RPKI ROV Strict, IRR, dan `max-prefix` |
| [Panduan BGP Communities](./docs/bgp-communities.md) | BGP Large Communities (`RFC 8092`), RTBH Blackhole (`RFC 7999`), Graceful Shutdown (`RFC 8326`), dan contoh konfigurasi router |
| [Onboarding & Quarantine VLAN](./docs/onboarding-quarantine.md) | Tahapan pendaftaran, syarat IRR/RPKI/PeeringDB, checklist *Quarantine VLAN*, dan uji mandiri lab |
| [Skrip Audit Mandiri (`audit-quarantine.sh`)](./tools/audit-quarantine.sh) | Skrip `tcpdump` publik untuk menguji kebersihan Layer 2 port router member di lab sebelum cutover |
| [NOC, Maintenance & SLA](./docs/noc-and-sla.md) | Kontak NOC resmi, jendela maintenance `00:00-04:00 WIB`, prosedur *Graceful Shutdown*, *Emergency Disconnect*, dan SLA `>= 99,9%` |
| [English Documentation (`docs/en/`)](./docs/en/index.md) | Versi lengkap Bahasa Inggris (Overview, AUP, Technical Standards, BGP Communities, Onboarding & Quarantine VLAN, NOC & SLA) |

---

## Pengurus & Kontak Resmi

- **Ketua Pengurus Wilayah APJII Sumatera Barat:** Darmawi (`PT. Marawa Transmisi Media`)
- **Ketua Bidang IX dan Data Center:** Amirullah (`PT Gnet Biaro Data`)
- **Bendahara Pengurus Wilayah APJII Sumatera Barat / Tim Teknis:** Aan Rizal (`aan@sumbar.apjii.or.id`)
- **Kontak NOC Operasional:** `noc@sumbar.apjii.or.id`
- **Kontak Peering & Onboarding:** `peering@sumbar.apjii.or.id`

---

## Pengembangan & Validasi Lokal

```bash
# Jalankan linter keamanan publik, netralitas, dan standar UI
python3 tools/lint-public-docs.py

# Validasi sintaks skrip audit Quarantine
bash -n tools/audit-quarantine.sh

# Build portal statis dalam mode strict (memerlukan MkDocs)
mkdocs build --strict
```
