#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Reusable, config-driven downloader + md5sum verifier + archive extractor.
# Automatically deletes large .tar / .tar.gz archives AFTER checksum passes
# and extraction completes — keeping shared server storage lean.
#
# Usage:
#   bash scripts/02_download_data.sh config/spaceranger_heart.env
#   bash scripts/02_download_data.sh config/cellranger_heart.env
# ==============================================================================

if [ $# -lt 1 ]; then
  echo "Usage: bash $0 <config/*.env>"
  exit 1
fi

CONFIG_FILE="$1"
# shellcheck source=/dev/null
source "$CONFIG_FILE"

download_and_verify() {
  local url="$1"
  local dest="$2"
  local expected_md5="${3:-}"

  if [ -z "$url" ] || [[ "$url" == PUT_* ]]; then
    echo "Skipping empty/placeholder URL for ${dest}"
    return 0
  fi

  mkdir -p "$(dirname "$dest")"
  echo ""
  echo ">>> Downloading: $(basename "$dest")"
  echo "    URL:  ${url}"
  echo "    Dest: ${dest}"
  curl -L --fail --retry 3 -C - -o "$dest" "$url"

  if [ -n "$expected_md5" ]; then
    echo ">>> Verifying md5sum..."
    local actual_md5
    actual_md5="$(md5sum "$dest" | awk '{print $1}')"
    if [ "$actual_md5" != "$expected_md5" ]; then
      echo "ERROR: md5sum mismatch for ${dest}!"
      echo "  Expected: ${expected_md5}"
      echo "  Got:      ${actual_md5}"
      exit 1
    fi
    echo "    md5sum OK: ${actual_md5}"
  else
    echo "    (No expected md5sum configured — saved checksum:)"
    md5sum "$dest"
  fi
}

echo "=== Free disk space before downloads ==="
df -h .

# 1. Optional shared reference genome (only downloaded if REF_DIR does not already exist)
if [ -n "${REF_URL:-}" ] && [ ! -d "${REF_DIR}" ]; then
  REF_ARCHIVE="${REF_DIR}.tar.gz"
  download_and_verify "$REF_URL" "$REF_ARCHIVE" "${REF_MD5:-}"
  echo ">>> Extracting reference into $(dirname "$REF_DIR")..."
  tar -xzf "$REF_ARCHIVE" -C "$(dirname "$REF_DIR")"
  rm -f "$REF_ARCHIVE"
  echo "    Reference ready; deleted .tar.gz archive to save space."
elif [ -d "${REF_DIR}" ]; then
  echo ">>> Reference already exists at ${REF_DIR} — skipping download."
fi

# 2. Raw FASTQs (.tar or .tar.gz)
if [ -n "${FASTQ_TAR_URL:-}" ] && [[ "${FASTQ_TAR_URL}" != PUT_* ]]; then
  FASTQ_PARENT="$(dirname "$FASTQ_DIR")"
  FASTQ_ARCHIVE="${FASTQ_PARENT}/$(basename "$FASTQ_TAR_URL")"
  download_and_verify "$FASTQ_TAR_URL" "$FASTQ_ARCHIVE" "${FASTQ_TAR_MD5:-}"
  echo ">>> Extracting FASTQs into ${FASTQ_PARENT}..."
  case "$FASTQ_ARCHIVE" in
    *.tar.gz|*.tgz) tar -xzf "$FASTQ_ARCHIVE" -C "$FASTQ_PARENT" ;;
    *.tar)          tar -xf  "$FASTQ_ARCHIVE" -C "$FASTQ_PARENT" ;;
    *) echo "Unknown archive format: ${FASTQ_ARCHIVE}"; exit 1 ;;
  esac
  rm -f "$FASTQ_ARCHIVE"
  echo "    FASTQs extracted; deleted archive to save space."
  ls -lh "$FASTQ_DIR"
fi

# 3. Spatial-only files (H&E image, CytAssist image, optional probe set CSV)
if [ "${PIPELINE}" = "spaceranger" ]; then
  [ -n "${IMAGE_URL:-}" ]     && download_and_verify "$IMAGE_URL"     "$IMAGE_PATH"     "${IMAGE_MD5:-}"
  [ -n "${CYTAIMAGE_URL:-}" ] && download_and_verify "$CYTAIMAGE_URL" "$CYTAIMAGE_PATH" "${CYTAIMAGE_MD5:-}"
  if [ -n "${PROBE_SET_URL:-}" ] && [ -n "${PROBE_SET_DOWNLOAD_PATH:-}" ]; then
    download_and_verify "$PROBE_SET_URL" "$PROBE_SET_DOWNLOAD_PATH" "${PROBE_SET_MD5:-}"
  fi
fi

echo ""
echo "=== Downloads complete! Free disk space now: ==="
df -h .
