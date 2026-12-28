#!/usr/bin/env python3
"""
Automated Security, Neutrality & UI Guardrail Linter untuk repositori publik
`iix-sumbar-docs` (Pengurus Wilayah APJII Sumatera Barat).

Memeriksa secara ketat:
  1. Nol kredensial/secret (private key, token, password/API key asli).
  2. Nol nomor HP/WA pribadi Indonesia (+628..., 08...).
  3. Nol subnet/VLAN OOB Management internal (10.255.x.x, VLAN 900).
  4. Nol bocoran strategi B2B internal, koordinat GPS, surat internal,
     atau embel-embel brand terlarang pada struktur pengurus.
  5. Nol emoji Unicode pada seluruh berkas teks.
  6. Kepatuhan `linear-telco-ui-guard` (nol "SaaS", nol animasi pulse/ping,
     nol gradasi teks klise AI, nol ikon Sparkles/Wand2, nol backdrop-filter
     tanpa media query desktop).
  7. Kelengkapan struktur berkas wajib repositori publik.
"""

from __future__ import annotations

import pathlib
import re
import sys

REPO_ROOT = pathlib.Path(__file__).resolve().parent.parent

REQUIRED_FILES = [
    "README.md",
    "LICENSE",
    "mkdocs.yml",
    "docs/index.md",
    "docs/aup.md",
    "docs/technical-standards.md",
    "docs/bgp-communities.md",
    "docs/onboarding-quarantine.md",
    "docs/noc-and-sla.md",
    "docs/en/index.md",
    "docs/en/aup.md",
    "docs/en/technical-standards.md",
    "docs/en/bgp-communities.md",
    "docs/en/onboarding-quarantine.md",
    "docs/en/noc-and-sla.md",
    "tools/audit-quarantine.sh",
    "tools/lint-public-docs.py",
    "theme/main.html",
    "theme/assets/style.css",
    ".github/workflows/deploy-docs.yml",
]

SKIP_DIRS = {".git", "site", "_site", "__pycache__", ".venv", "venv", "node_modules"}
TEXT_SUFFIXES = {
    ".md",
    ".yml",
    ".yaml",
    ".sh",
    ".py",
    ".html",
    ".css",
    ".js",
    ".txt",
    ".json",
    "",
}

# Rentang Unicode emoji & pictograph yang dilarang
EMOJI_RE = re.compile(
    "["
    "\U0001F300-\U0001FAFF"
    "\U00002600-\U000027BF"
    "\U00002300-\U000023FF"
    "\U0000FE0F"
    "\U0001F1E6-\U0001F1FF"
    "]"
)

# Pola sensitif & batas keamanan publikasi (diterapkan ke semua berkas selain linter sendiri)
FORBIDDEN_PATTERNS: list[tuple[str, re.Pattern[str]]] = [
    (
        "Private key material",
        re.compile(r"BEGIN\s+(?:RSA|EC|DSA|OPENSSH|PGP)\s+PRIVATE\s+KEY"),
    ),
    (
        "Possible hardcoded API token/secret",
        re.compile(r"(?:ghp_[A-Za-z0-9]{20,}|AKIA[0-9A-Z]{16}|sk-[A-Za-z0-9]{20,})"),
    ),
    (
        "Hardcoded password/secret assignment",
        re.compile(
            r"(?i)\b(?:password|passwd|bgp[_-]?md5|snmp[_-]?community|api[_-]?secret)\s*[:=]\s*['\"]?(?!<)[A-Za-z0-9!@#$%^&*._-]{6,}"
        ),
    ),
    (
        "Personal Indonesian mobile phone number (+628/08)",
        re.compile(r"(?<!\w)(?:\+?62[\s-]?8\d{2}[\s-]?\d{3,4}[\s-]?\d{3,5}|08\d{2}[\s-]?\d{3,4}[\s-]?\d{3,5})(?!\w)"),
    ),
    (
        "Internal OOB Management subnet (10.255.x.x)",
        re.compile(r"\b10\.255\.\d{1,3}\.\d{1,3}(?:/\d{1,2})?\b"),
    ),
    (
        "Internal OOB Management VLAN reference (VLAN 900)",
        re.compile(r"(?i)\bVLAN\s*900\b|\bOOB_(?:PYK|PKU|PDG)_SUBNET\b"),
    ),
    (
        "Unowned/placeholder domain (iix-sumbar.id)",
        re.compile(r"(?i)\biix-sumbar\.id\b"),
    ),
    (
        "Deprecated out-of-province node reference (Pekanbaru / neuCentrIX / fac/11842)",
        re.compile(r"(?i)\b(?:Pekanbaru|neuCentrIX|PKU)\b|fac/11842"),
    ),
    (
        "Internal POP map link leak",
        re.compile(r"(?i)maps\.app\.goo\.gl"),
    ),
    (
        "Internal letters directory reference",
        re.compile(r"(?i)(?:^|[\s`'\"(])letters/"),
    ),
    (
        "Internal B2B negotiation / corridor consortium reference",
        re.compile(r"(?i)\b(?:Biznet|BigPOP|fac/17711|Telkom\s+TIF|BIX|konsorsium\s+koridor)\b"),
    ),
    (
        "Forbidden brand suffix near PT Gnet Biaro Data",
        re.compile(r"(?i)Golden\s+Fiber"),
    ),
    (
        "Possible GPS coordinates (West Sumatra / Riau lat-lon)",
        re.compile(r"(?:-\d\.\d{4,}\s*,\s*10[01]\.\d{4,}|10[01]\.\d{4,}\s*,\s*-\d\.\d{4,})"),
    ),
    (
        "Forbidden 'SaaS' buzzword (linear-telco-ui-guard #11)",
        re.compile(r"(?i)\bSaaS\b"),
    ),
    (
        "Forbidden AI-cliche UI pattern (linear-telco-ui-guard)",
        re.compile(
            r"\b(?:animate-pulse|animate-ping|dotpulse|bg-clip-text|WandSparkles|Wand2|Sparkles)\b"
        ),
    ),
    (
        "Local workstation absolute path leak",
        re.compile(r"(?i)(?:[A-Z]:\\Users\\|/Users/[A-Za-z0-9._-]+/)"),
    ),
]


def iter_repo_files() -> list[pathlib.Path]:
    files: list[pathlib.Path] = []
    for path in REPO_ROOT.rglob("*"):
        if any(part in SKIP_DIRS for part in path.parts):
            continue
        if not path.is_file():
            continue
        if path.suffix.lower() in TEXT_SUFFIXES or path.name in {"CNAME", "LICENSE"}:
            files.append(path)
    return sorted(files)


def check_css_backdrop_guard(css_path: pathlib.Path, content: str) -> list[str]:
    """Pastikan tidak ada backdrop-filter di luar media query desktop >= 768px."""
    errors: list[str] = []
    if "backdrop-filter" in content or "-webkit-backdrop-filter" in content:
        # Kebijakan konservatif untuk portal docs: hindari backdrop-filter sepenuhnya
        errors.append(
            f"{css_path.relative_to(REPO_ROOT)}: hindari penggunaan backdrop-filter agar aman di mobile GPU"
        )
    return errors


def main() -> int:
    errors: list[str] = []

    for rel in REQUIRED_FILES:
        if not (REPO_ROOT / rel).is_file():
            errors.append(f"MISSING FILE: berkas wajib tidak ditemukan: {rel}")

    self_path = pathlib.Path(__file__).resolve()

    for path in iter_repo_files():
        rel_str = path.relative_to(REPO_ROOT).as_posix()
        try:
            content = path.read_text(encoding="utf-8")
        except UnicodeDecodeError:
            continue

        # 1. Cek emoji Unicode di SEMUA berkas teks (termasuk linter ini sendiri)
        for lineno, line in enumerate(content.splitlines(), start=1):
            m_emoji = EMOJI_RE.search(line)
            if m_emoji:
                errors.append(
                    f"{rel_str}:{lineno}: Emoji Unicode terlarang terdeteksi (U+{ord(m_emoji.group(0)):04X})"
                )

        # 2. Lewati self-match pola regex di definisi aturan linter sendiri
        if path.resolve() == self_path:
            continue

        for lineno, line in enumerate(content.splitlines(), start=1):
            for label, pattern in FORBIDDEN_PATTERNS:
                if pattern.search(line):
                    errors.append(f"{rel_str}:{lineno}: [{label}] -> {line.strip()[:120]}")

        if path.suffix.lower() == ".css":
            errors.extend(check_css_backdrop_guard(path, content))

    if errors:
        print("LINT FAILED — Ditemukan pelanggaran aturan keamanan/publikasi/UI:")
        for err in errors:
            print(f"  - {err}")
        return 1

    print(
        f"LINT PASSED — Seluruh {len(iter_repo_files())} berkas lolos audit keamanan publik, "
        "netralitas AGENTS.md, dan guardrail linear-telco-ui-guard."
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
