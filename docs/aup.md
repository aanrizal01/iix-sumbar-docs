# Acceptable Use Policy (AUP) `IIX-Sumbar`

Kebijakan Penggunaan yang Dapat Diterima (*Acceptable Use Policy* / AUP) ini berlaku mengikat bagi seluruh calon anggota dan anggota aktif **`IIX-Sumbar`** — mencakup **Anggota APJII Sumatera Barat**, **Direct Member** (Kampus/Lembaga Riset/Pemerintah Daerah), dan **Peserta *Open Interconnect*** (ISP Nasional, operator lintas-wilayah di Sumatera Barat, serta penyedia konten/CDN).

---

## 1. Prinsip Tata Kelola Netral & Kepatuhan Regulasi

1. **Aset Bersama Netral:** Seluruh infrastruktur `IIX-Sumbar` dikelola secara netral oleh Pengurus Wilayah APJII Sumatera Barat. Tidak ada peserta yang memperoleh prioritas trafik, hak kendali sepihak atas Peering LAN, atau pengecualian dari standar teknis.
2. **100% Pertukaran Trafik Domestik RI:** Sesuai ketentuan regulasi Kementerian Komunikasi dan Digital (Komdigi) untuk penyelenggara non-NAP, port `IIX-Sumbar` hanya boleh digunakan untuk pertukaran trafik domestik Republik Indonesia. Peserta dilarang keras men-transit-kan trafik internasional melalui `IIX-Sumbar`.
3. **Larangan Menjembatani Antar-IXP:** Anggota yang terhubung ke lebih dari satu *Internet Exchange Point* (IXP) dilarang meneruskan (*re-announce* atau *transit*) prefix dari IXP lain ke `IIX-Sumbar`, maupun sebaliknya, tanpa izin tertulis dan kepatuhan regulasi yang berlaku.
4. **Transport Jartup Berizin (`MTU 1500`):** Seluruh sambungan *last-mile* menuju node `IIX-Sumbar` wajib melalui penyelenggara **Jaringan Tetap Tertutup (Jartup) berizin** yang menyalurkan `MTU 1500` byte murni end-to-end sesuai standar Layer 2 Peering LAN.
5. **Netralitas Pengukuran Jaringan Lokal:** Pertukaran trafik menuju server pengukuran (**Ookla Speedtest** dan **nPerf**) melalui `IIX-Sumbar` bersifat terbuka dan setara bagi seluruh server milik ISP lokal APJII Sumatera Barat, ISP nasional, maupun operator lintas-wilayah di Sumatera Barat.

---

## 2. Kewajiban Administratif & Kesiapan Routing

Setiap peserta wajib memenuhi dan memelihara syarat berikut selama terhubung ke `IIX-Sumbar`:

1. **Perjanjian Kerja Sama Resmi:** Memiliki Perjanjian Kerja Sama (PKS) atau *Multilateral Peering Agreement* (MLPA) aktif yang disetujui oleh Pengurus Wilayah APJII Sumatera Barat / APJII Pusat.
2. **ASN & Sumber Daya IP Sah:** Memiliki nomor *Autonomous System Number* (ASN) publik yang sah serta blok alamat IPv4 dan/atau IPv6 terdaftar secara resmi pada APNIC/IDNIC (atau RIR yang diakui).
3. **Objek IRR & ROA RPKI Akurat:**
   - Memelihara objek **IRR (`AS-SET`, `route`, `route6`)** yang mutakhir pada database APNIC, IDNIC, atau RADB.
   - Menerbitkan **ROA RPKI** yang valid untuk seluruh prefix yang diumumkan ke `IIX-Sumbar`.
4. **Profil PeeringDB Mutakhir:** Memelihara profil jaringan aktif di **PeeringDB**, minimal mencakup `irr_as_set`, estimasi batas prefix (`info_prefixes4` dan `info_prefixes6`), serta kontak POC/NOC teknis yang dapat dihubungi.
5. **Kontak NOC Responsif:** Menyediakan alamat email dan jalur eskalasi operasional yang aktif agar tim NOC `IIX-Sumbar` dapat berkoordinasi cepat pada saat terjadi gangguan, pemeliharaan, atau insiden keamanan.
6. **Penamaan & Pengurutan Objektif:** Identitas anggota pada direktori publik dan ekspor IX-F menggunakan **nama PT/institusi legal** sesuai data resmi PeeringDB/APNIC/IDNIC dan diurutkan menaik berdasarkan nomor ASN.

---

## 3. Larangan Keras pada Layer 2

1. **Larangan Multi-MAC & Perangkat L2 Tidak Terkelola:** Setiap port akses `IIX-Sumbar` hanya boleh memancarkan **tepat `1` MAC address** milik antarmuka router BGP anggota. Pemasangan switch tidak terkelola, hub, atau *bridge* yang membocorkan MAC perangkat pelanggan/internal ke Peering LAN dilarang keras.
2. **Larangan *Control-Plane Noise*:** Anggota wajib menonaktifkan seluruh protokol L2/discovery/routing multicast pada antarmuka yang menghadap `IIX-Sumbar`, termasuk:
   - `STP / RSTP / MSTP` (BPDU)
   - `LLDP`, `CDP`, `MNDP`, `VTP`, `DTP`, `UDLD`
   - `DHCP` (`UDP 67/68`) dan `DHCPv6` (`UDP 546/547`)
   - `IPv6 Router Advertisement` (`ICMPv6 Type 134`)
   - `Proxy-ARP` dan protokol IGP/FHRP (`OSPF`, `IS-IS`, `EIGRP`, `RIP`, `PIM`, `VRRP`, `HSRP`)
3. **Larangan Frame Non-Whitelist:** Hanya frame dengan EtherType **IPv4 (`0x0800`)**, **ARP (`0x0806`)**, dan **IPv6 (`0x86DD`)** yang diperbolehkan memasuki Peering LAN.
4. **Larangan Koneksi Langsung ke Produksi Tanpa Karantina:** Anggota baru, perubahan perangkat/port fisik, maupun pemulihan pasca-insiden dilarang langsung dihubungkan ke Peering LAN produksi sebelum lulus audit pada *Quarantine VLAN*.

---

## 4. Larangan Keras pada Layer 3 & Keamanan Routing (MANRS)

1. **Larangan *Default Route* & Transit Ilegal:** Anggota dilarang mengumumkan *default route* (`0.0.0.0/0` atau `::/0`) ke Route Server atau peer lain, serta dilarang mengarahkan *static route* atau *default route* ke alamat IP Peering LAN milik anggota lain tanpa perjanjian bilateral tertulis.
2. **Larangan *Route Leak* & *BGP Hijack*:** Anggota hanya diperbolehkan mengumumkan prefix milik sendiri atau prefix pelanggan downstream yang sah dan tercatat pada `AS-SET` IRR serta memiliki otorisasi routing yang valid.
3. **Larangan *Bogon* & Prefix Tidak Sesuai Batas:** Dilarang mengumumkan ASN privat/bogon, alamat IP bogon/dokumentasi, maupun prefix lebih spesifik dari `/24` (IPv4) atau `/48` (IPv6) — pengecualian hanya berlaku untuk rute darurat **RTBH Blackhole (`65535:666`)** berukuran `/32` (IPv4) atau `/128` (IPv6) dari blok prefix milik sah anggota tersebut.
4. **Anti-Spoofing (`BCP 38` / MANRS):** Setiap anggota wajib menerapkan *Source Address Validation* (seperti *Unicast Reverse Path Forwarding* / uRPF atau ACL batas akses) pada jaringan aksesnya untuk mencegah trafik DDoS dengan alamat IP sumber palsu memasuki Peering LAN.
5. **Kepatuhan BGP *Next-Hop*:** Atribut `NEXT_HOP` pada pengumuman BGP ke Route Server wajib menunjuk ke alamat IP Peering LAN milik anggota sendiri (*strict next-hop*), kecuali pada skenario RTBH yang diolah oleh Route Server.

---

## 5. Kebijakan Penegakan & Sanksi

1. **Pelanggaran Administratif:** Keterlambatan pembaruan data PeeringDB, ketidaksesuaian objek IRR minor, atau kewajiban administratif lain akan diberikan pemberitahuan tertulis dari NOC/Pengwil dengan tenggat perbaikan **`7` hari kalender**.
2. **Tindakan *Emergency Disconnect*:** Apabila terjadi pelanggaran teknis yang mengancam stabilitas Peering LAN — antara lain *L2 loop*, *broadcast/multicast storm*, *MAC flapping* berulang, penyuntikan DHCP/IPv6 RA *rogue*, *route leak*/*BGP hijack*, atau serangan DDoS bersumber dari port anggota — NOC `IIX-Sumbar` berwenang penuh melakukan **pemutusan atau isolasi port ke *Quarantine VLAN* secara seketika tanpa menunggu persetujuan anggota**.
3. **Syarat Re-Koneksi:** Port yang diputus secara darurat hanya dapat diaktifkan kembali setelah anggota menyampaikan penjelasan akar masalah (*Root Cause Analysis* singkat), memperbaiki konfigurasi, dan dinyatakan lulus ulang audit *Quarantine VLAN* dengan hasil `0` paket terlarang. Prosedur lengkap tersedia pada halaman [NOC, Maintenance & SLA](noc-and-sla.md).

---

## 6. Perubahan Kebijakan

Pengurus Wilayah APJII Sumatera Barat melalui Bidang IX dan Data Center dapat memperbarui AUP ini mengikuti perkembangan standar **IIX APJII Pusat**, **MANRS for IXPs**, **Euro-IX / IX-F BCP**, serta regulasi **Komdigi**. Setiap pembaruan substansial diumumkan melalui kanal resmi NOC kepada seluruh anggota sebelum diberlakukan.
