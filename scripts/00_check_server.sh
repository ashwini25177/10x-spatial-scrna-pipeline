#!/usr/bin/env bash
set -euo pipefail

echo "=== OS & Kernel ==="
uname -a
if [ -f /etc/os-release ]; then
  grep -E "^(NAME|VERSION)=" /etc/os-release || true
fi

echo ""
echo "=== CPU Cores & Instruction Sets (AVX / AVX2) ==="
echo "Cores: $(nproc)"
if grep -q avx2 /proc/cpuinfo 2>/dev/null; then
  echo "AVX2: YES"
else
  echo "AVX2: NO (check Cell Ranger/Space Ranger compatibility)"
fi

echo ""
echo "=== Memory (RAM) ==="
free -h

echo ""
echo "=== Disk Space ==="
df -h

echo ""
echo "=== Installed Pipeline Tools ==="
command -v cellranger  >/dev/null && cellranger  --version || echo "cellranger:  not in PATH yet"
command -v spaceranger >/dev/null && spaceranger --version || echo "spaceranger: not in PATH yet"
command -v fasterq-dump >/dev/null && echo "fasterq-dump: installed" || echo "fasterq-dump: not installed (optional, for NCBI SRA)"
