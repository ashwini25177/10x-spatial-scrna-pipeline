#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "Usage: bash $0 <config/cellranger_*.env>"
  exit 1
fi

CONFIG_FILE="$1"
# shellcheck source=/dev/null
source "$CONFIG_FILE"

[ "$PIPELINE" = "cellranger" ] || { echo "Error: PIPELINE must be 'cellranger' in $CONFIG_FILE"; exit 1; }
[ -d "$FASTQ_DIR" ] || { echo "Error: FASTQ_DIR not found: $FASTQ_DIR"; exit 1; }
[ -d "$REF_DIR" ]   || { echo "Error: REF_DIR not found: $REF_DIR"; exit 1; }
command -v "$PIPELINE_BIN" >/dev/null || { echo "Error: '$PIPELINE_BIN' not found (check PATH or PIPELINE_BIN in $CONFIG_FILE)"; exit 1; }

# Allow running on older supported-transition Linux OS (e.g., Ubuntu 16.04) when set in config
if [ -n "${TENX_IGNORE_DEPRECATED_OS:-}" ]; then
  export TENX_IGNORE_DEPRECATED_OS
fi

mkdir -p "$RUNS_DIR" "$LOGS_DIR"
RUN_ID="${ORGAN}_${SAMPLE_ID}"
LOG_FILE="${LOGS_DIR}/${RUN_ID}_cellranger_$(date +%Y%m%d_%H%M%S).log"

echo "Starting Cell Ranger count for ${RUN_ID}..."
echo "Log: ${LOG_FILE}"

{
  echo "=== Cell Ranger Run Metadata ==="
  echo "Timestamp: $(date -Iseconds)"
  echo "Config:    ${CONFIG_FILE}"
  echo "Organ:     ${ORGAN}"
  echo "Sample ID: ${SAMPLE_ID}"
  echo "Source:    ${SOURCE_URL:-unknown}"
  echo "Version:   $("$PIPELINE_BIN" --version)"
  echo "FASTQs:    ${FASTQ_DIR}"
  echo "Ref:       ${REF_DIR}"
  echo "================================="
} | tee "$LOG_FILE"

ABS_REF="$(realpath "$REF_DIR")"
ABS_FASTQ="$(realpath "$FASTQ_DIR")"
ABS_LOG="$(realpath "$LOG_FILE")"

cd "$RUNS_DIR"
"$PIPELINE_BIN" count \
  --id="$RUN_ID" \
  --transcriptome="$ABS_REF" \
  --fastqs="$ABS_FASTQ" \
  --sample="$SAMPLE_NAME" \
  --create-bam="$CREATE_BAM" \
  --localcores="$LOCAL_CORES" \
  --localmem="$LOCAL_MEM_GB" \
  2>&1 | tee -a "$ABS_LOG"

echo ""
echo "Done! Check QC report at: ${RUNS_DIR}/${RUN_ID}/outs/web_summary.html"
echo "Next step (dry-run): bash scripts/03_archive_cleanup.sh ${CONFIG_FILE}"
