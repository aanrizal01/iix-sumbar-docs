#!/usr/bin/env bash
# ============================================================================
# IIX-Sumbar — Skrip Publik Audit Kebersihan Port Layer 2 (Quarantine VLAN)
# ============================================================================
# Acuan Dokumen : https://aanrizal01.github.io/iix-sumbar-docs/onboarding-quarantine/
# Tujuan        : Memungkinkan engineer member melakukan uji mandiri (self-check)
#                 di lab serta memverifikasi port menghasilkan 0 paket terlarang
#                 (STP/LLDP/CDP/MNDP/DHCP/DHCPv6/IPv6 RA/IGP/non-whitelist
#                 EtherType) dan tepat 1 MAC address unik sebelum cutover.
#
# Penggunaan:
#   Capture langsung pada antarmuka lab (memerlukan root / CAP_NET_RAW):
#     sudo ./audit-quarantine.sh --iface eth1 --member-asn AS64512 \
#          --expected-mac aa:bb:cc:dd:ee:ff --duration 300
#
#   Analisis file PCAP offline:
#     ./audit-quarantine.sh --pcap /path/to/sample.pcap --member-asn AS64512 \
#          --audit-mac 00:11:22:33:44:55
#
#   Periksa dependensi:
#     ./audit-quarantine.sh --check-deps
# ============================================================================

set -euo pipefail

IFACE=""
MEMBER_ASN="UNKNOWN"
EXPECTED_MAC=""
AUDIT_MAC=""
DURATION=300
PCAP_INPUT=""
OUTPUT_DIR="./quarantine-reports"
CHECK_DEPS=0

usage() {
  cat <<'EOF'
Penggunaan: audit-quarantine.sh [OPSI]

Opsi:
  --iface <nic>           Antarmuka jaringan lokal yang terhubung ke port router uji
  --member-asn <ASN>      ASN anggota yang diaudit (contoh: AS64512)
  --expected-mac <mac>    MAC address router member yang diharapkan (format xx:xx:xx:xx:xx:xx)
  --audit-mac <mac>       MAC host audit untuk dikecualikan (otomatis terdeteksi dari --iface)
  --duration <detik>      Durasi capture dalam detik (default: 300; penuh 24 jam: 86400)
  --pcap <file>           Mode analisis offline terhadap file .pcap eksisting
  --output-dir <dir>      Direktori output PCAP dan laporan (default: ./quarantine-reports)
  --check-deps            Periksa ketersediaan dependensi (tcpdump, awk, sort, timeout) lalu keluar
  -h, --help              Tampilkan bantuan ini
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --iface)        IFACE="${2:-}"; shift 2 ;;
    --member-asn)   MEMBER_ASN="${2:-}"; shift 2 ;;
    --expected-mac) EXPECTED_MAC="${2:-}"; shift 2 ;;
    --audit-mac)    AUDIT_MAC="${2:-}"; shift 2 ;;
    --duration)     DURATION="${2:-}"; shift 2 ;;
    --pcap)         PCAP_INPUT="${2:-}"; shift 2 ;;
    --output-dir)   OUTPUT_DIR="${2:-}"; shift 2 ;;
    --check-deps)   CHECK_DEPS=1; shift ;;
    -h|--help)      usage; exit 0 ;;
    *)              echo "ERROR: Argumen tidak dikenal: $1" >&2; usage; exit 2 ;;
  esac
done

check_dependencies() {
  local missing=0
  for bin in tcpdump awk sort timeout; do
    if ! command -v "$bin" >/dev/null 2>&1; then
      echo "MISSING: perintah '$bin' tidak ditemukan di PATH" >&2
      missing=1
    fi
  done
  if [[ "$missing" -ne 0 ]]; then
    echo "Instal paket yang diperlukan pada Debian/Ubuntu: sudo apt-get install -y tcpdump gawk coreutils" >&2
    return 1
  fi
  echo "OK: Semua dependensi tersedia (tcpdump, awk, sort, timeout)."
  return 0
}

if [[ "$CHECK_DEPS" -eq 1 ]]; then
  check_dependencies
  exit $?
fi

check_dependencies >/dev/null

if [[ -z "$PCAP_INPUT" && -z "$IFACE" ]]; then
  echo "ERROR: Wajib menentukan --iface <nic> untuk capture langsung atau --pcap <file> untuk analisis offline." >&2
  exit 2
fi

if ! [[ "$DURATION" =~ ^[0-9]+$ ]] || [[ "$DURATION" -le 0 ]]; then
  echo "ERROR: --duration harus berupa bilangan bulat positif (detik)." >&2
  exit 2
fi

normalize_mac() {
  echo "$1" | tr '[:upper:]' '[:lower:]'
}

if [[ -n "$EXPECTED_MAC" ]]; then
  EXPECTED_MAC="$(normalize_mac "$EXPECTED_MAC")"
fi

if [[ -z "$AUDIT_MAC" && -n "$IFACE" && -r "/sys/class/net/${IFACE}/address" ]]; then
  AUDIT_MAC="$(normalize_mac "$(cat "/sys/class/net/${IFACE}/address")")"
elif [[ -n "$AUDIT_MAC" ]]; then
  AUDIT_MAC="$(normalize_mac "$AUDIT_MAC")"
fi

TIMESTAMP="$(date -u +%Y%m%dT%H%M%SZ)"
mkdir -p "$OUTPUT_DIR"

if [[ -n "$PCAP_INPUT" ]]; then
  if [[ ! -r "$PCAP_INPUT" ]]; then
    echo "ERROR: File PCAP tidak dapat dibaca: $PCAP_INPUT" >&2
    exit 2
  fi
  PCAP_FILE="$PCAP_INPUT"
  MODE="OFFLINE"
else
  if [[ ! -d "/sys/class/net/${IFACE}" ]]; then
    echo "ERROR: Antarmuka jaringan tidak ditemukan: $IFACE" >&2
    exit 2
  fi
  PCAP_FILE="${OUTPUT_DIR}/quarantine-${MEMBER_ASN}-${TIMESTAMP}.pcap"
  MODE="LIVE"
  echo "Memulai capture Quarantine VLAN pada ${IFACE} untuk ${MEMBER_ASN} selama ${DURATION} detik..."
  echo "Output PCAP: ${PCAP_FILE}"
  # timeout mengembalikan kode 124 saat durasi selesai secara normal
  set +e
  timeout --signal=INT "${DURATION}" tcpdump -i "$IFACE" -p -e -n -s 256 -w "$PCAP_FILE" >/dev/null 2>&1
  rc=$?
  set -e
  if [[ "$rc" -ne 0 && "$rc" -ne 124 ]]; then
    echo "ERROR: tcpdump gagal dengan kode keluar ${rc}. Pastikan dijalankan dengan hak akses root/CAP_NET_RAW." >&2
    exit 2
  fi
fi

REPORT_FILE="${OUTPUT_DIR}/report-${MEMBER_ASN}-${TIMESTAMP}.txt"

# Kecualikan frame yang dikirim oleh host audit sendiri
SRC_EXCLUDE=""
if [[ -n "$AUDIT_MAC" ]]; then
  SRC_EXCLUDE="not ether src ${AUDIT_MAC}"
fi

count_packets() {
  local expr="$1"
  local full_expr="$expr"
  if [[ -n "$SRC_EXCLUDE" ]]; then
    full_expr="(${SRC_EXCLUDE}) and (${expr})"
  fi
  local out
  out="$(tcpdump -nn -r "$PCAP_FILE" "$full_expr" 2>/dev/null | wc -l | tr -d ' ')"
  echo "${out:-0}"
}

# Hitung total frame dan MAC unik dari arah router member
if [[ -n "$SRC_EXCLUDE" ]]; then
  TOTAL_MEMBER_PKTS="$(tcpdump -nn -r "$PCAP_FILE" "$SRC_EXCLUDE" 2>/dev/null | wc -l | tr -d ' ')"
  OBSERVED_MACS="$(tcpdump -e -nn -r "$PCAP_FILE" "$SRC_EXCLUDE" 2>/dev/null | awk '{print tolower($2)}' | grep -E '^([0-9a-f]{2}:){5}[0-9a-f]{2}$' | sort -u || true)"
else
  TOTAL_MEMBER_PKTS="$(tcpdump -nn -r "$PCAP_FILE" 2>/dev/null | wc -l | tr -d ' ')"
  OBSERVED_MACS="$(tcpdump -e -nn -r "$PCAP_FILE" 2>/dev/null | awk '{print tolower($2)}' | grep -E '^([0-9a-f]{2}:){5}[0-9a-f]{2}$' | sort -u || true)"
fi

if [[ -z "$OBSERVED_MACS" ]]; then
  MAC_COUNT=0
else
  MAC_COUNT="$(printf '%s\n' "$OBSERVED_MACS" | wc -l | tr -d ' ')"
fi

# Hitung pelanggaran sesuai standar port hygiene Layer 2 IIX-Sumbar
CNT_STP="$(count_packets 'stp or ether dst 01:80:c2:00:00:00')"
CNT_LLDP="$(count_packets 'ether proto 0x88cc')"
CNT_CDP_VTP_DTP="$(count_packets 'ether dst 01:00:0c:cc:cc:cc')"
CNT_MNDP="$(count_packets 'udp port 5678')"
CNT_DHCP4="$(count_packets 'udp port 67 or udp port 68')"
CNT_DHCP6="$(count_packets 'udp port 546 or udp port 547')"
CNT_IPV6_RA="$(count_packets 'icmp6 and ip6[40] == 134')"
CNT_IGP_FHRP="$(count_packets 'ip proto 89 or ip6 proto 89 or ip proto 112 or ip6 proto 112 or ip proto 103 or ip6 proto 103 or udp port 1985')"
CNT_NON_WHITELIST="$(count_packets 'not ether proto 0x0800 and not ether proto 0x0806 and not ether proto 0x86dd and not vlan')"

FAIL_REASONS=()

if [[ "$MAC_COUNT" -ne 1 ]]; then
  FAIL_REASONS+=("Jumlah MAC address teramati = ${MAC_COUNT} (wajib tepat 1 MAC router member)")
elif [[ -n "$EXPECTED_MAC" && "$OBSERVED_MACS" != "$EXPECTED_MAC" ]]; then
  FAIL_REASONS+=("MAC teramati (${OBSERVED_MACS}) tidak cocok dengan --expected-mac (${EXPECTED_MAC})")
fi

[[ "$CNT_STP" -gt 0 ]]           && FAIL_REASONS+=("Terdeteksi ${CNT_STP} paket STP/BPDU")
[[ "$CNT_LLDP" -gt 0 ]]          && FAIL_REASONS+=("Terdeteksi ${CNT_LLDP} paket LLDP (0x88CC)")
[[ "$CNT_CDP_VTP_DTP" -gt 0 ]]   && FAIL_REASONS+=("Terdeteksi ${CNT_CDP_VTP_DTP} paket CDP/VTP/DTP")
[[ "$CNT_MNDP" -gt 0 ]]          && FAIL_REASONS+=("Terdeteksi ${CNT_MNDP} paket MNDP (UDP 5678)")
[[ "$CNT_DHCP4" -gt 0 ]]         && FAIL_REASONS+=("Terdeteksi ${CNT_DHCP4} paket DHCPv4 (UDP 67/68)")
[[ "$CNT_DHCP6" -gt 0 ]]         && FAIL_REASONS+=("Terdeteksi ${CNT_DHCP6} paket DHCPv6 (UDP 546/547)")
[[ "$CNT_IPV6_RA" -gt 0 ]]       && FAIL_REASONS+=("Terdeteksi ${CNT_IPV6_RA} paket IPv6 Router Advertisement (ICMPv6 Type 134)")
[[ "$CNT_IGP_FHRP" -gt 0 ]]      && FAIL_REASONS+=("Terdeteksi ${CNT_IGP_FHRP} paket IGP/FHRP (OSPF/VRRP/PIM/HSRP)")
[[ "$CNT_NON_WHITELIST" -gt 0 ]] && FAIL_REASONS+=("Terdeteksi ${CNT_NON_WHITELIST} frame dengan EtherType di luar 0x0800/0x0806/0x86DD")

if [[ "${#FAIL_REASONS[@]}" -eq 0 ]]; then
  VERDICT="PASS"
  EXIT_CODE=0
else
  VERDICT="FAIL"
  EXIT_CODE=1
fi

{
  echo "============================================================================"
  echo "LAPORAN AUDIT QUARANTINE VLAN (VLAN 999) — IIX-SUMBAR"
  echo "============================================================================"
  echo "Timestamp UTC       : ${TIMESTAMP}"
  echo "Mode Audit          : ${MODE}"
  echo "Member ASN          : ${MEMBER_ASN}"
  echo "Antarmuka / PCAP    : ${IFACE:-N/A} | ${PCAP_FILE}"
  echo "MAC Host Audit      : ${AUDIT_MAC:-tidak dikecualikan}"
  echo "Expected Member MAC : ${EXPECTED_MAC:-tidak ditentukan}"
  echo "Total Frame Member  : ${TOTAL_MEMBER_PKTS}"
  echo "----------------------------------------------------------------------------"
  echo "HASIL PEMERIKSAAN STANDAR PORT HYGIENE LAYER 2 IIX-SUMBAR"
  echo "----------------------------------------------------------------------------"
  printf "  %-34s : %s\n" "Jumlah MAC Unik Teramati" "${MAC_COUNT} (target: 1)"
  printf "  %-34s : %s\n" "Daftar MAC Teramati" "${OBSERVED_MACS:-<tidak ada>}"
  printf "  %-34s : %s\n" "STP / BPDU" "${CNT_STP}"
  printf "  %-34s : %s\n" "LLDP (0x88CC)" "${CNT_LLDP}"
  printf "  %-34s : %s\n" "CDP / VTP / DTP" "${CNT_CDP_VTP_DTP}"
  printf "  %-34s : %s\n" "MNDP (UDP 5678)" "${CNT_MNDP}"
  printf "  %-34s : %s\n" "DHCPv4 (UDP 67/68)" "${CNT_DHCP4}"
  printf "  %-34s : %s\n" "DHCPv6 (UDP 546/547)" "${CNT_DHCP6}"
  printf "  %-34s : %s\n" "IPv6 Router Advertisement (T134)" "${CNT_IPV6_RA}"
  printf "  %-34s : %s\n" "IGP / FHRP (OSPF/VRRP/PIM/HSRP)" "${CNT_IGP_FHRP}"
  printf "  %-34s : %s\n" "EtherType Non-Whitelist" "${CNT_NON_WHITELIST}"
  echo "----------------------------------------------------------------------------"
  echo "STATUS AKHIR        : ${VERDICT}"
  if [[ "$VERDICT" == "FAIL" ]]; then
    echo "DETAIL PELANGGARAN  :"
    for reason in "${FAIL_REASONS[@]}"; do
      echo "  - ${reason}"
    done
    echo "TINDAKAN            : Perbaiki konfigurasi Layer 2 router dan ulangi pengujian hingga 0 pelanggaran."
  else
    echo "TINDAKAN            : Port bersih. Siap masuk tahapan Quarantine VLAN dan cutover ke VLAN 100."
  fi
  echo "============================================================================"
} | tee "$REPORT_FILE"

echo "Laporan tersimpan di: ${REPORT_FILE}"
exit "$EXIT_CODE"
