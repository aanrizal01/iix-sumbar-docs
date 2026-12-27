# Dokumentasi Teknis Publik `IIX-Sumbar`

**`IIX-Sumbar` (Indonesia Internet Exchange — Pengurus Wilayah APJII Sumatera Barat)** adalah fasilitas pertukaran trafik internet (*Internet Exchange Point*) netral yang dibangun dan dioperasikan sebagai aset bersama **Pengurus Wilayah APJII Sumatera Barat**.

<div class="spec-strip" role="region" aria-label="Ringkasan Spesifikasi IIX-Sumbar">
  <div class="spec-item">
    <span class="spec-label">Arsitektur</span>
    <span class="spec-value">Multi-Node / 1 Peering LAN</span>
  </div>
  <div class="spec-item">
    <span class="spec-label">Cakupan Node</span>
    <span class="spec-value">Pekanbaru (Pilot) &middot; Padang &middot; Sumbar</span>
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

## Arsitektur Multi-Node (`1 Peering LAN Bersama`)

`IIX-Sumbar` dirancang dengan model **Multi-Node dalam satu Peering LAN bersama** dengan dukungan penuh **Dual-Stack IPv4/IPv6** dan **Route Server Active-Active High Availability**:

- **Node 1 (Fase 1 *Pilot Project*):** `neuCentrIX Pekanbaru` ([PeeringDB fac/11842](https://www.peeringdb.com/fac/11842)) — lokasi *pilot project* tahap awal (bukan komitmen node permanen) bagi ISP anggota APJII Sumatera Barat yang telah memiliki akses transport Metro-E ke Pekanbaru serta peserta *Open Interconnect*.
- **Node 2 (Fase 2 Ekspansi):** `Kota Padang` — titik interkoneksi langsung bagi ISP yang beroperasi di Kota Padang, perguruan tinggi/kampus, dan instansi Pemerintah Daerah (*Direct Member*).
- **Ekspansi Regional Sumatera Barat (Fase Lanjutan):** Terbuka untuk penambahan node pada kota-kota strategis di wilayah tengah Sumatera Barat — seperti **`Bukittinggi`** dan **`Payakumbuh`** — guna menghadirkan titik interkoneksi yang lebih netral secara geografis, memangkas jarak *last-mile* Jartup anggota di seluruh Sumatera Barat, dan memperkuat ketahanan topologi regional melalui evolusi fabric **EVPN-VXLAN dengan *ARP/ND suppression***.
- **Ketahanan Operasional (*Provincial Islanding*):** Setiap node utama menjalankan instance Route Server (`RS1`, `RS2`, dan seterusnya) beserta validator RPKI lokal secara independen. Apabila jalur trunk antar-kota mengalami gangguan sementara, pertukaran trafik lokal di masing-masing node tetap berlangsung normal.

## Kepatuhan Regulasi Komdigi & Prinsip Netralitas

1. **100% Pertukaran Trafik Domestik RI:** `IIX-Sumbar` hanya melayani pertukaran trafik domestik Republik Indonesia sesuai batasan izin ISP non-NAP. Anggota dilarang men-transit-kan trafik internasional maupun menjembatani trafik antar-IXP melalui port `IIX-Sumbar`.
2. **Jartup Berizin & `MTU 1500` Murni:** Seluruh sambungan *last-mile* anggota dan trunk Layer 2 antar-node (`Pekanbaru <-> Padang`) wajib melalui penyelenggara **Jaringan Tetap Tertutup (Jartup) berizin** yang mendukung `MTU 1500` byte murni end-to-end.
3. **Tata Kelola Netral & Inklusif:** Netralitas `IIX-Sumbar` mengacu pada tata kelola IXP oleh Pengwil APJII Sumatera Barat tanpa hak istimewa bagi satu operator mana pun serta kesetaraan akses *cross-connect* lintas penyelenggara Jartup (bukan afiliasi pemilik gedung *colocation*). Penempatan Fase 1 pada `neuCentrIX Pekanbaru` (`fac/11842`) bersifat sebagai **lokasi *pilot project* awal** berdasarkan kesiapan titik kumpul fiber Metro-E anggota eksisting (bukan komitmen lokasi permanen); penetapan node produksi jangka panjang dan ekspansi di Kota Padang maupun wilayah lain terbuka bagi fasilitas data center mana pun yang mendukung akses *cross-connect* terbuka lintas operator. Seluruh daftar resmi anggota diurutkan menaik berdasarkan nomor ASN dengan nama PT/institusi legal. Layanan pengujian jaringan lokal (**Ookla Speedtest** dan **nPerf**) di `IIX-Sumbar` bersifat netral dan terbuka setara bagi seluruh server pengukuran milik ISP lokal APJII Sumatera Barat, ISP nasional, maupun operator lintas-wilayah yang beroperasi di Sumatera Barat.

## Keanggotaan & Skema *Open Interconnect*

`IIX-Sumbar` terbuka bagi:

| Kategori | Lingkup Peserta |
| --- | --- |
| **Anggota APJII Sumatera Barat** | Penyelenggara Jasa Internet (ISP) anggota resmi APJII Pengurus Wilayah Sumatera Barat. |
| **Direct Member** | Perguruan tinggi/kampus, lembaga riset, dan Pemerintah Daerah di Sumatera Barat yang memiliki ASN publik dan blok IP terdaftar APNIC/IDNIC. |
| **Peserta *Open Interconnect*** | ISP Nasional, operator lintas-wilayah yang beroperasi di Sumatera Barat, dan penyedia konten/CDN melalui skema kontribusi port berjenjang (`1G` / `10G` / `100G`) untuk keberlanjutan operasional mandiri Pengwil APJII Sumatera Barat. |

Daftar anggota aktif produksi dipublikasikan otomatis dalam format **IX-F Member Export JSON** dan disinkronkan dengan **PeeringDB**.

## Panduan Teknis & Operasional

| Dokumen | Cakupan Utama |
| --- | --- |
| [Acceptable Use Policy (AUP)](aup.md) | Kewajiban administratif, larangan Layer 2 & Layer 3, kepatuhan MANRS/BCP 38, dan sanksi pelanggaran. |
| [Standar Teknis L2 & L3](technical-standards.md) | Port hygiene, `MTU 1500`, `1 port = 1 MAC`, protokol yang wajib dimatikan, Dual-Stack, RPKI ROV Strict, IRR, dan `max-prefix`. |
| [Panduan BGP Communities](bgp-communities.md) | Tabel BGP Large Communities (`RFC 8092`), RTBH Blackhole (`65535:666`), Graceful Shutdown (`65535:0`), dan contoh konfigurasi router member. |
| [Onboarding & Quarantine VLAN](onboarding-quarantine.md) | Alur pendaftaran, prasyarat IRR/RPKI/PeeringDB, checklist audit *Quarantine VLAN*, dan uji mandiri memakai `audit-quarantine.sh`. |
| [NOC, Maintenance & SLA](noc-and-sla.md) | Kontak NOC publik, jendela maintenance `00:00-04:00 WIB`, prosedur *Graceful Shutdown*, *Emergency Disconnect*, dan target SLA `>= 99,9%`. |

## Tautan Layanan Publik

- **Portal & Looking Glass (`Birdseye` Read-Only):** [https://portal.iix-sumbar.id/lg](https://portal.iix-sumbar.id/lg)
- **IX-F Member Export JSON:** [https://portal.iix-sumbar.id/api/v4/member-export/ixf/1.0](https://portal.iix-sumbar.id/api/v4/member-export/ixf/1.0)
- **PeeringDB — Fasilitas Pilot Fase 1 (`neuCentrIX Pekanbaru`):** [https://www.peeringdb.com/fac/11842](https://www.peeringdb.com/fac/11842)
- **Repositori Dokumentasi Publik:** [https://github.com/aanrizal01/iix-sumbar-docs](https://github.com/aanrizal01/iix-sumbar-docs)

## Struktur Pengurus & Kontak Resmi

- **Ketua Pengurus Wilayah APJII Sumatera Barat:** Darmawi (`PT. Marawa Transmisi Media`)
- **Ketua Bidang IX dan Data Center:** Amirullah (`PT Gnet Biaro Data`)
- **Bendahara Pengurus Wilayah APJII Sumatera Barat / Tim Teknis:** Aan Rizal (`aan@sumbar.apjii.or.id`)
- **NOC Operasional:** `noc@sumbar.apjii.or.id`
- **Peering & Onboarding:** `peering@sumbar.apjii.or.id`
