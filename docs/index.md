# Dokumentasi Teknis Publik `IIX-Sumbar`

**`IIX-Sumbar` (Indonesia Internet Exchange — Pengurus Wilayah APJII Sumatera Barat)** adalah fasilitas pertukaran trafik internet (*Internet Exchange Point*) netral yang dibangun dan dioperasikan **100% di dalam Provinsi Sumatera Barat** sebagai aset bersama **Pengurus Wilayah APJII Sumatera Barat**.

<div class="spec-strip" role="region" aria-label="Ringkasan Spesifikasi IIX-Sumbar">
  <div class="spec-item">
    <span class="spec-label">Arsitektur</span>
    <span class="spec-value">Multi-Node / 1 Peering LAN</span>
  </div>
  <div class="spec-item">
    <span class="spec-label">Cakupan Wilayah</span>
    <span class="spec-value">Payakumbuh (Pilot) &middot; Padang &middot; Bukittinggi</span>
  </div>
  <div class="spec-item">
    <span class="spec-label">MTU Peering LAN</span>
    <span class="spec-value"><code>1500</code> byte murni</span>
  </div>
  <div class="spec-item">
    <span class="spec-label">Target SLA</span>
    <span class="spec-value"><code>&gt;= 99,9%</code> / node</span>
  </div>
</div>

## Arsitektur Multi-Node (`1 Peering LAN Bersama` — 100% Intra-Sumatera Barat)

`IIX-Sumbar` dirancang dengan model **Multi-Node dalam satu Peering LAN bersama** di dalam wilayah Provinsi Sumatera Barat dengan dukungan penuh **Dual-Stack IPv4/IPv6**, **Dual-Path Ring**, dan **Route Server Active-Active High Availability**:

- **Node 1 (Fase 1 *Pilot Project*):** **`Kota Payakumbuh`** — lokasi *pilot project* tahap awal di dataran tinggi *inland* Sumatera Barat (`~500+ mdpl`, bebas risiko tsunami pesisir, pasangan *Geo-Redundant* / DRC bagi Kota Padang) dengan akses lintas penyelenggara Jartup berizin.
- **Node 2 (Fase 2 Ekspansi):** **`Kota Padang`** — titik interkoneksi langsung bagi ISP yang beroperasi di Kota Padang, perguruan tinggi/kampus, dan instansi Pemerintah Daerah (*Direct Member*), serta titik temu *Open Interconnect* dan penyedia konten/CDN.
- **Ekspansi Regional Sumatera Barat (Fase Lanjutan):** Opsi penambahan **Node 3 `Bukittinggi`** serta penguatan koridor **`Solok`** guna memperluas jangkauan di wilayah tengah Sumatera Barat dan mendukung **Dual-Path Ring Sumatera Barat** (Ring Utara via Bukittinggi/Padang Panjang `~3–5 ms` dan Ring Selatan via Batusangkar/Ombilin–Solok) melalui evolusi fabric **EVPN-VXLAN + BGP ECMP dengan *ARP/ND suppression***.
- **Ketahanan Operasional (*Provincial Islanding*):** Setiap node utama menjalankan instance Route Server (`RS1` Kota Payakumbuh, `RS2` Kota Padang, dan node ekspansi berikutnya) beserta validator RPKI lokal secara independen. Apabila jalur trunk antar-kota mengalami gangguan sementara, pertukaran trafik lokal di masing-masing node tetap berlangsung normal.

## Kepatuhan Regulasi Komdigi & Prinsip Netralitas

1. **100% Pertukaran Trafik Domestik RI:** `IIX-Sumbar` hanya melayani pertukaran trafik domestik Republik Indonesia sesuai batasan izin ISP non-NAP. Anggota dilarang men-transit-kan trafik internasional maupun menjembatani trafik antar-IXP melalui port `IIX-Sumbar`.
2. **Jartup Berizin & `MTU 1500` Murni:** Seluruh sambungan *last-mile* anggota dan trunk Layer 2 antar-node (`Payakumbuh <-> Kota Padang` serta node ekspansi regional) wajib melalui penyelenggara **Jaringan Tetap Tertutup (Jartup) berizin** yang mendukung `MTU 1500` byte murni end-to-end.
3. **Tata Kelola Netral & Inklusif:** Netralitas `IIX-Sumbar` dijamin melalui tata kelola bersama Pengwil APJII Sumatera Barat tanpa hak istimewa bagi satu operator mana pun, kendali operasional **Tim NOC Multi-Operator**, isolasi penuh perangkat IXP dari jaringan produksi co-host, serta kesetaraan akses *cross-connect* lintas penyelenggara Jartup. Penetapan lokasi node *pilot* maupun ekspansi bersifat kolektif dan terbuka bagi fasilitas data center mana pun di Sumatera Barat yang memenuhi standar teknis. Seluruh daftar resmi anggota diurutkan menaik berdasarkan nomor ASN dengan nama PT/institusi legal. Layanan pengujian jaringan lokal (**Ookla Speedtest** dan **nPerf**) di `IIX-Sumbar` bersifat netral dan terbuka setara bagi seluruh server pengukuran milik ISP lokal APJII Sumatera Barat, ISP nasional, maupun operator lintas-wilayah yang beroperasi di Sumatera Barat.

## Keanggotaan & Skema *Open Interconnect*

`IIX-Sumbar` terbuka bagi:

| Kategori | Lingkup Peserta |
| --- | --- |
| **Anggota APJII Sumatera Barat** | Penyelenggara Jasa Internet (ISP) anggota resmi APJII Pengurus Wilayah Sumatera Barat. |
| **Direct Member** | Perguruan tinggi/kampus, lembaga riset, dan Pemerintah Daerah di Sumatera Barat yang memiliki ASN publik dan blok IP terdaftar APNIC/IDNIC. |
| **Peserta *Open Interconnect*** | ISP Nasional, operator lintas-wilayah yang beroperasi di Sumatera Barat, dan penyedia konten/CDN melalui skema kontribusi port berjenjang (`1G` / `10G` / `100G`) untuk keberlanjutan operasional mandiri Pengwil APJII Sumatera Barat. |

Daftar anggota aktif produksi akan dipublikasikan otomatis dalam format **IX-F Member Export JSON** dan disinkronkan dengan **PeeringDB** saat Fase 1 resmi *go-live*.

## Panduan Teknis & Operasional

| Dokumen | Cakupan Utama |
| --- | --- |
| [Acceptable Use Policy (AUP)](aup.md) | Kewajiban administratif, larangan Layer 2 & Layer 3, kepatuhan MANRS/BCP 38, dan sanksi pelanggaran. |
| [Standar Teknis L2 & L3](technical-standards.md) | Port hygiene, `MTU 1500`, `1 port = 1 MAC`, LACP, protokol yang wajib dimatikan, Dual-Stack, RPKI ROV Strict, IRR, dan `max-prefix`. |
| [Panduan BGP Communities](bgp-communities.md) | Tabel BGP Large Communities (`RFC 8092`), RTBH Blackhole (`65535:666`), Graceful Shutdown (`65535:0`), dan contoh konfigurasi router member. |
| [Onboarding & Quarantine VLAN](onboarding-quarantine.md) | Alur pendaftaran, prasyarat IRR/RPKI/PeeringDB, checklist audit *Quarantine VLAN*, dan uji mandiri memakai `audit-quarantine.sh`. |
| [NOC, Maintenance & SLA](noc-and-sla.md) | Kontak NOC publik, jendela maintenance `00:00-04:00 WIB`, prosedur *Graceful Shutdown*, *Emergency Disconnect*, dan target SLA `>= 99,9%`. |

## Tautan Layanan Publik

- **Repositori Dokumentasi Publik:** [https://github.com/aanrizal01/iix-sumbar-docs](https://github.com/aanrizal01/iix-sumbar-docs)
- **Skrip Uji Mandiri (`audit-quarantine.sh`):** [https://github.com/aanrizal01/iix-sumbar-docs/blob/main/tools/audit-quarantine.sh](https://github.com/aanrizal01/iix-sumbar-docs/blob/main/tools/audit-quarantine.sh)
- **Direktori PeeringDB:** [https://www.peeringdb.com](https://www.peeringdb.com) *(profil resmi `IIX-Sumbar` disinkronkan otomatis dari IX-F JSON saat Fase 1 go-live)*
- **Looking Glass (`Birdseye` Read-Only) & IX-F Member Export JSON:** URL resmi layanan produksi akan diumumkan melalui kanal resmi NOC Pengwil APJII Sumatera Barat saat Fase 1 aktif.

## Struktur Pengurus & Kontak Resmi

- **Ketua Pengurus Wilayah APJII Sumatera Barat:** Darmawi (`PT. Marawa Transmisi Media`)
- **Ketua Bidang IX dan Data Center:** Amirullah (`PT Gnet Biaro Data`)
- **Bendahara Pengurus Wilayah APJII Sumatera Barat / Tim Teknis:** Aan Rizal (`aan@sumbar.apjii.or.id`)
- **NOC Operasional:** `noc@sumbar.apjii.or.id`
- **Peering & Onboarding:** `peering@sumbar.apjii.or.id`
