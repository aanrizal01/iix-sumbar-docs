# Dokumentasi Publik Resmi `IIX-Sumbar`

**`IIX-Sumbar` (Indonesia Internet Exchange — Pengurus Wilayah APJII Sumatera Barat)** adalah infrastruktur pertukaran trafik internet regional yang netral dan dikelola bersama oleh **Pengurus Wilayah APJII Sumatera Barat**.

Portal dokumentasi ini (`https://aanrizal01.github.io/iix-sumbar-docs/`) menyediakan panduan teknis publik, kebijakan penggunaan (*Acceptable Use Policy*), standar konfigurasi Layer 2 & Layer 3, panduan BGP Communities, prosedur *onboarding* melalui *Quarantine VLAN*, serta informasi operasional NOC dan SLA bagi seluruh calon anggota maupun anggota aktif.

---

## Ringkasan Arsitektur Multi-Node (`1 Peering LAN Bersama`)

| Parameter | Spesifikasi Publik |
| --- | --- |
| **Pengelola** | Pengurus Wilayah APJII Sumatera Barat (aset bersama, tata kelola netral) |
| **Model Jaringan** | Multi-Node pada `1 Peering LAN Bersama` (Dual-Stack IPv4 & IPv6) |
| **Node 1 (Fase 1 Pilot Project)** | `neuCentrIX Pekanbaru` ([PeeringDB fac/11842](https://www.peeringdb.com/fac/11842)) — lokasi *pilot project* awal (bukan node permanen) |
| **Node 2 (Fase 2 Ekspansi)** | `Kota Padang` (akses langsung ISP Kota Padang, Kampus, dan Pemerintah Daerah) |
| **Ekspansi Regional Lanjutan** | Terbuka untuk ekspansi node di wilayah tengah Sumatera Barat (seperti `Bukittinggi` dan `Payakumbuh`) serta kota lain sesuai kesiapan fasilitas lintas operator |
| **MTU Peering LAN** | `1500` byte murni end-to-end |
| **Route Server** | Active-Active High Availability (`RS1` Pekanbaru & `RS2` Padang), Transparent AS, RPKI ROV Strict, IRR Strict |
| **Standar Acuan** | Kebijakan Teknis IIX APJII Pusat, MANRS for IXPs, Euro-IX / IX-F BCP |
| **Target SLA Ketersediaan** | `>= 99,9%` per node per bulan kalender |

---

## Kepatuhan Regulasi Komdigi & Netralitas Ekosistem

1. **100% Pertukaran Trafik Domestik RI:** `IIX-Sumbar` secara ketat hanya memfasilitasi pertukaran trafik domestik Republik Indonesia sesuai batasan izin ISP non-NAP. Anggota dilarang men-transit-kan trafik internasional atau menjembatani trafik antar-IXP melalui port `IIX-Sumbar`.
2. **Transport Jartup Berizin (`MTU 1500`):** Seluruh sambungan *last-mile* anggota serta trunk Layer 2 antar-node (`Pekanbaru <-> Padang`) wajib menggunakan penyelenggara **Jaringan Tetap Tertutup (Jartup) berizin** yang mendukung `MTU 1500` byte murni end-to-end.
3. **Tata Kelola Netral & Inklusif:** Netralitas `IIX-Sumbar` mengacu pada tata kelola IXP bersama oleh Pengwil APJII Sumatera Barat serta kesetaraan akses *cross-connect* lintas penyelenggara Jartup (bukan afiliasi pemilik gedung *colocation*). Penempatan Fase 1 di `neuCentrIX Pekanbaru` (`fac/11842`) bersifat sebagai **lokasi *pilot project* awal** berdasarkan kesiapan ekosistem fiber Metro-E anggota eksisting (bukan komitmen node permanen); penetapan lokasi node permanen dan ekspansi di Kota Padang maupun fasilitas lain terbuka bagi data center mana pun yang memenuhi standar teknis serta akses lintas operator. Seluruh direktori keanggotaan resmi diurutkan secara objektif menaik berdasarkan nomor ASN dan menggunakan nama PT/institusi legal sesuai data PeeringDB/APNIC/IDNIC. Layanan pengukuran jaringan lokal (**Ookla Speedtest** dan **nPerf**) di `IIX-Sumbar` bersifat netral dan terbuka setara bagi seluruh server pengukuran milik ISP lokal APJII Sumatera Barat, ISP nasional, maupun operator lintas-wilayah yang beroperasi di Sumatera Barat.

---

## Kategori Keanggotaan & Skema *Open Interconnect*

`IIX-Sumbar` terbuka bagi tiga kategori peserta yang memenuhi syarat teknis dan administratif:

1. **Anggota APJII Sumatera Barat:** Penyelenggara Jasa Internet (ISP) anggota APJII wilayah Sumatera Barat.
2. **Direct Member:** Perguruan tinggi/kampus, lembaga riset, dan instansi Pemerintah Daerah di Sumatera Barat yang memiliki ASN publik serta blok IP terdaftar.
3. **Peserta *Open Interconnect*:** ISP Nasional, operator lintas-wilayah yang beroperasi di Sumatera Barat, serta penyedia konten/CDN melalui skema kontribusi port berjenjang (`1G` / `10G` / `100G`) guna mendukung kemandirian operasional infrastruktur bersama Pengwil APJII Sumatera Barat.

Daftar anggota aktif yang berstatus `Connected` pada Peering LAN produksi dipublikasikan secara otomatis dan transparan melalui **IX-F Member Export JSON** dan disinkronkan ke **PeeringDB**.

---

## Tautan Layanan Publik

| Layanan | URL | Keterangan |
| --- | --- | --- |
| **Portal Dokumentasi (ID)** | [https://aanrizal01.github.io/iix-sumbar-docs/](https://aanrizal01.github.io/iix-sumbar-docs/) | Dokumentasi teknis & SOP publik `IIX-Sumbar` (Bahasa Indonesia) |
| **Documentation Portal (EN)** | [https://aanrizal01.github.io/iix-sumbar-docs/en/](https://aanrizal01.github.io/iix-sumbar-docs/en/) | Official public technical documentation in English |
| **Repositori GitHub** | [https://github.com/aanrizal01/iix-sumbar-docs](https://github.com/aanrizal01/iix-sumbar-docs) | Sumber dokumentasi publik & skrip *self-check* |
| **Portal & Looking Glass** | [https://portal.iix-sumbar.id/lg](https://portal.iix-sumbar.id/lg) | Status sesi BGP, rute diterima, dan alasan penolakan RPKI/IRR (`Birdseye` read-only) |
| **IX-F Member Export JSON** | [https://portal.iix-sumbar.id/api/v4/member-export/ixf/1.0](https://portal.iix-sumbar.id/api/v4/member-export/ixf/1.0) | Daftar anggota aktif produksi berformat standar IX-F untuk automasi & PeeringDB |
| **PeeringDB — Fasilitas Pilot Fase 1** | [https://www.peeringdb.com/fac/11842](https://www.peeringdb.com/fac/11842) | Lokasi *pilot project* awal (`neuCentrIX Pekanbaru`) |
| **PeeringDB — Direktori IXP** | [https://www.peeringdb.com](https://www.peeringdb.com) | Profil IXP `IIX-Sumbar` (disinkronkan otomatis dari IX-F JSON saat go-live) |

---

## Indeks Dokumentasi

| Dokumen | Deskripsi |
| --- | --- |
| [Acceptable Use Policy (AUP)](./docs/aup.md) | Aturan penggunaan yang mengikat bagi seluruh calon dan anggota aktif `IIX-Sumbar` |
| [Standar Teknis Layer 2 & Layer 3](./docs/technical-standards.md) | Port hygiene, `MTU 1500`, `1 port = 1 MAC`, Dual-Stack, MANRS, RPKI ROV Strict, IRR, dan `max-prefix` |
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
