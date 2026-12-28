#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Verifies outputs for Cell Ranger, classic Visium, OR Visium HD,
# archives compact permanent results + metadata into results/,
# and (ONLY with --confirm) deletes raw FASTQs, raw images, and temp run dir.
# ==============================================================================

if [ $# -lt 1 ]; then
  echo "Usage: bash $0 <config/*.env> [--confirm]"
  exit 1
fi

CONFIG_FILE="$1"
CONFIRM="${2:-}"
# shellcheck source=/dev/null
source "$CONFIG_FILE"

RUN_ID="${ORGAN}_${SAMPLE_ID}"
RUN_DIR="${RUNS_DIR}/${RUN_ID}"
OUTS_DIR="${RUN_DIR}/outs"
DEST_DIR="${RESULTS_DIR}/${RUN_ID}/${PIPELINE}"

echo "=== Verifying required outputs in ${OUTS_DIR} ==="
REQUIRED=(
  "web_summary.html"
  "metrics_summary.csv"
)
for f in "${REQUIRED[@]}"; do
  if [ ! -s "${OUTS_DIR}/${f}" ]; then
    echo "ABORT: Missing or empty required file: ${OUTS_DIR}/${f}"
    echo "Nothing was deleted."
    exit 1
  fi
done

# Support both standard Cell Ranger/Visium AND Visium HD output layouts
IS_VISIUM_HD="false"
if [ -d "${OUTS_DIR}/binned_outputs" ]; then
  IS_VISIUM_HD="true"
  if [ ! -s "${OUTS_DIR}/binned_outputs/square_008um/filtered_feature_bc_matrix.h5" ]; then
    echo "ABORT: Missing or empty Visium HD matrix: ${OUTS_DIR}/binned_outputs/square_008um/filtered_feature_bc_matrix.h5"
    echo "Nothing was deleted."
    exit 1
  fi
else
  if [ ! -s "${OUTS_DIR}/filtered_feature_bc_matrix.h5" ]; then
    echo "ABORT: Missing or empty matrix: ${OUTS_DIR}/filtered_feature_bc_matrix.h5"
    echo "Nothing was deleted."
    exit 1
  fi
fi

echo "All required files verified non-empty (Visium HD mode: ${IS_VISIUM_HD})."
echo ""
echo "Will ARCHIVE outputs + run metadata to: ${DEST_DIR}"
echo "  - outs/ (QC, counts, spatial, cloupe; Visium HD binned_outputs & segmented_outputs)"
echo "  - _cmdline, _versions, _log (if present)"
echo ""
echo "Will DELETE large raw/temp data:"
echo "  - ${FASTQ_DIR}"
if [ -n "${IMAGE_PATH:-}" ]; then
  echo "  - ${IMAGE_PATH}"
fi
if [ -n "${CYTAIMAGE_PATH:-}" ]; then
  echo "  - ${CYTAIMAGE_PATH}"
fi
echo "  - ${RUN_DIR}"
echo ""
echo "Will KEEP permanently:"
echo "  - ${REF_DIR} (shared reference genome)"
echo "  - ${DEST_DIR}"
echo "  - ${LOGS_DIR}"

if [ "$CONFIRM" != "--confirm" ]; then
  echo ""
  echo "[DRY-RUN] Nothing was moved or deleted."
  echo "To execute, run:"
  echo "  bash $0 ${CONFIG_FILE} --confirm"
  exit 0
fi

mkdir -p "$DEST_DIR"
mv "$OUTS_DIR" "${DEST_DIR}/outs"
for meta in _cmdline _versions _log _timestamp _invocation; do
  [ -f "${RUN_DIR}/${meta}" ] && mv "${RUN_DIR}/${meta}" "${DEST_DIR}/"
done

{
  echo "Archived at: $(date -Iseconds)"
  echo "Pipeline:    ${PIPELINE}"
  echo "Visium HD:   ${IS_VISIUM_HD}"
  echo "Organ:       ${ORGAN}"
  echo "Sample ID:   ${SAMPLE_ID}"
  echo "Source URL:  ${SOURCE_URL:-unknown}"
  echo "Reference:   ${REF_DIR}"
  echo "Size kept:"
  du -sh "$DEST_DIR"
} > "${DEST_DIR}/archive_info.txt"

# Final safety check before deleting anything
if [ ! -s "${DEST_DIR}/outs/web_summary.html" ]; then
  echo "ABORT: Archive verification failed! Raw data NOT deleted."
  exit 1
fi

echo ""
echo "Archive verified. Removing raw/temp files..."
rm -rf "$FASTQ_DIR"
if [ -n "${IMAGE_PATH:-}" ] && [ -f "$IMAGE_PATH" ]; then
  rm -f "$IMAGE_PATH"
fi
if [ -n "${CYTAIMAGE_PATH:-}" ] && [ -f "$CYTAIMAGE_PATH" ]; then
  rm -f "$CYTAIMAGE_PATH"
fi
rm -rf "$RUN_DIR"

echo "Cleanup complete! Saved disk status:"
df -h .
du -sh "$DEST_DIR"
