#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "Usage: bash $0 <config/spaceranger_*.env>"
  exit 1
fi

CONFIG_FILE="$1"
# shellcheck source=/dev/null
source "$CONFIG_FILE"

[ "$PIPELINE" = "spaceranger" ] || { echo "Error: PIPELINE must be 'spaceranger' in $CONFIG_FILE"; exit 1; }
[ -d "$FASTQ_DIR" ]  || { echo "Error: FASTQ_DIR not found: $FASTQ_DIR"; exit 1; }
[ -f "$IMAGE_PATH" ] || { echo "Error: IMAGE_PATH not found: $IMAGE_PATH"; exit 1; }
[ -d "$REF_DIR" ]    || { echo "Error: REF_DIR not found: $REF_DIR"; exit 1; }
command -v "$PIPELINE_BIN" >/dev/null || { echo "Error: '$PIPELINE_BIN' not found (check PATH or PIPELINE_BIN in $CONFIG_FILE)"; exit 1; }

# Allow running on older Linux OS (e.g., Ubuntu 16.04) when explicitly enabled in config
if [ -n "${TENX_IGNORE_DEPRECATED_OS:-}" ]; then
  export TENX_IGNORE_DEPRECATED_OS
fi

mkdir -p "$RUNS_DIR" "$LOGS_DIR"
RUN_ID="${ORGAN}_${SAMPLE_ID}"
LOG_FILE="${LOGS_DIR}/${RUN_ID}_spaceranger_$(date +%Y%m%d_%H%M%S).log"

EXTRA_ARGS=()
if [ -n "${CYTAIMAGE_PATH:-}" ]; then
  [ -f "$CYTAIMAGE_PATH" ] || { echo "Error: CYTAIMAGE_PATH not found: $CYTAIMAGE_PATH"; exit 1; }
  EXTRA_ARGS+=(--cytaimage="$(realpath "$CYTAIMAGE_PATH")")
fi
if [ -n "${PROBE_SET:-}" ]; then
  [ -f "$PROBE_SET" ] || { echo "Error: PROBE_SET not found: $PROBE_SET"; exit 1; }
  EXTRA_ARGS+=(--probe-set="$(realpath "$PROBE_SET")")
fi
if [ -n "${SLIDE:-}" ] && [ -n "${AREA:-}" ]; then
  EXTRA_ARGS+=(--slide="$SLIDE" --area="$AREA")
else
  EXTRA_ARGS+=(--unknown-slide="visium-1")
fi

echo "Starting Space Ranger count for ${RUN_ID}..."
echo "Log: ${LOG_FILE}"

{
  echo "=== Space Ranger Run Metadata ==="
  echo "Timestamp: $(date -Iseconds)"
  echo "Config:    ${CONFIG_FILE}"
  echo "Organ:     ${ORGAN}"
  echo "Sample ID: ${SAMPLE_ID}"
  echo "Source:    ${SOURCE_URL:-unknown}"
  echo "Version:   $("$PIPELINE_BIN" --version)"
  echo "FASTQs:    ${FASTQ_DIR}"
  echo "Image:     ${IMAGE_PATH}"
  echo "CytaImage: ${CYTAIMAGE_PATH:-none}"
  echo "ProbeSet:  ${PROBE_SET:-none}"
  echo "Slide/Area:${SLIDE:-unknown}/${AREA:-unknown}"
  echo "Ref:       ${REF_DIR}"
  echo "================================="
} | tee "$LOG_FILE"

ABS_REF="$(realpath "$REF_DIR")"
ABS_FASTQ="$(realpath "$FASTQ_DIR")"
ABS_IMAGE="$(realpath "$IMAGE_PATH")"
ABS_LOG="$(realpath "$LOG_FILE")"

cd "$RUNS_DIR"
"$PIPELINE_BIN" count \
  --id="$RUN_ID" \
  --transcriptome="$ABS_REF" \
  --fastqs="$ABS_FASTQ" \
  --sample="$SAMPLE_NAME" \
  --image="$ABS_IMAGE" \
  --create-bam="$CREATE_BAM" \
  --localcores="$LOCAL_CORES" \
  --localmem="$LOCAL_MEM_GB" \
  "${EXTRA_ARGS[@]}" \
  2>&1 | tee -a "$ABS_LOG"

echo ""
echo "Done! Check QC report at: ${RUNS_DIR}/${RUN_ID}/outs/web_summary.html"
echo "Next step (dry-run): bash scripts/03_archive_cleanup.sh ${CONFIG_FILE}"
