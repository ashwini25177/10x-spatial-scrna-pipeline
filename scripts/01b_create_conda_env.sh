#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Fast, Ubuntu 16.04-safe creation of the 'spatial10x' conda environment.
# Avoids old Miniconda classic-solver hangs, gcc 5.5.0 compilation errors,
# and setuptools 81+ pkg_resources removal.
# ==============================================================================

ENV_NAME="${1:-spatial10x}"

if ! command -v conda >/dev/null 2>&1; then
  echo "Error: conda not found in PATH."
  echo "Load your miniconda3 first, e.g.: source ~/miniconda3/etc/profile.d/conda.sh"
  exit 1
fi

echo "=== Free disk space before creating '${ENV_NAME}' ==="
df -h .

echo ""
echo "=== Step 1/4: Create lightweight Python 3.10 env (conda-forge only, fast) ==="
conda create -n "$ENV_NAME" -c conda-forge --override-channels python=3.10 pip -y

echo ""
echo "=== Step 2/4: Install precompiled python-igraph & leidenalg (no C++ build needed) ==="
conda install -n "$ENV_NAME" -c conda-forge --override-channels python-igraph leidenalg -y

echo ""
echo "=== Step 3/4: Install scientific, scRNA-seq, spatial & notebook stack via pip ==="
# Note:
#   - pandas<2.3    => uses manylinux_2_17 wheel (works on Ubuntu 16.04 / GLIBC 2.23)
#   - setuptools<81 => keeps pkg_resources required by xarray-schema (squidpy dep)
#   - --no-cache-dir => saves disk space on shared storage
conda run -n "$ENV_NAME" pip install --no-cache-dir --prefer-binary \
  "setuptools<81" \
  "numpy<2.3" \
  "pandas<2.3" \
  scipy h5py scikit-learn statsmodels matplotlib seaborn \
  anndata scanpy squidpy harmonypy jupyterlab ipykernel

echo ""
echo "=== Step 4/4: Clean conda cache & verify imports ==="
conda clean --all -y
conda run -n "$ENV_NAME" python -c \
  "import pandas, scanpy, squidpy, anndata, h5py, igraph, leidenalg; print('ALL OK:', pandas.__version__, scanpy.__version__, squidpy.__version__)"

echo ""
echo "=== Done! Activate with: conda activate ${ENV_NAME} ==="
df -h .
