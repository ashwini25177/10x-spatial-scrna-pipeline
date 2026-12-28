# 10x Spatial + Single-Cell Reusable Pipeline (`Space Ranger` + `Cell Ranger`)

A **server-ready, disk-safe, config-driven** workflow to process **10x Genomics Visium / Visium HD spatial transcriptomics** and **Chromium single-cell RNA-seq** from raw `FASTQ` files to final counts (`.h5`), segmented cell boundaries (`.geojson`), QC reports (`web_summary.html`), and Loupe Browser files (`.cloupe`).

> **Designed for reuse:** To switch from **Human Heart** to **Human Brain** (or any other organ/tissue), copy one `.env` file inside `config/`, change the sample inputs, and run the exact same scripts.

- **Interactive 3D Presentation:** Open [`presentation/index.html`](presentation/index.html) in any browser (keyboard `←` / `→` or click to navigate).
- **All Software, Reference & Dataset Links:** See [`SOFTWARE_AND_DATA_LINKS.md`](SOFTWARE_AND_DATA_LINKS.md).

---

## Why This Pipeline Exists

| Modality | Pipeline | What It Tells You | Limitation Alone |
| :--- | :--- | :--- | :--- |
| **Single-cell RNA-seq** | **Cell Ranger** (`11.0.0`) | **WHO** is there (exact cardiac cell types & marker genes) | Tissue is dissociated → loses physical location |
| **Spatial transcriptomics** | **Space Ranger** (`4.1.0`) | **WHERE** genes are expressed on the H&E tissue slice | Finer cell-type resolution benefits from matched scRNA-seq |
| **Together (shared `GRCh38-2024-A`)** | **Both + `Scanpy` / `Squidpy`** | **WHO + WHERE + cell–cell neighborhoods** | Complete spatial tissue atlas |

Starting from raw `FASTQ` files guarantees **both pipelines use the exact same `GRCh38-2024-A` reference build** and teaches full end-to-end QC before downstream integration.

---

## Verified First Run (Phase 1 — Complete ✅)

- **Dataset:** `Visium_HD_6p5mm_Human_Heart` (Adult Human Heart, FFPE, 6.5 mm, CC BY 4.0)
- **Server:** Linux `x86_64`, 40 CPU cores (`AVX2`), 187 GB RAM, Ubuntu 16.04.7 LTS (`GLIBC 2.23`)
- **Software:** `Space Ranger 4.1.0` + `Cell Ranger 11.0.0` (both run **natively** with `TENX_IGNORE_DEPRECATED_OS=1`)
- **Reference:** `refdata-gex-GRCh38-2024-A` + bundled `Visium_Human_Transcriptome_Probe_Set_v2.1.0_GRCh38-2024-A.csv`
- **Status:** `Pipestance completed successfully!`
  - Compact `outs/`: **~11 GB** (includes `2 µm`, `8 µm`, `16 µm` bins, nuclei/cell segmentation, Azimuth annotations, `web_summary.html`, `metrics_summary.csv`, and both `.cloupe` files)
  - Raw inputs + internal temp files safely cleaned up: **~23.5 GB reclaimed** on shared storage

---

## Repository Structure

```text
10x-spatial-scrna-pipeline/
├── config/
│   ├── spaceranger_heart.env     # Real Visium HD Human Heart config (copy per organ!)
│   └── cellranger_heart.env      # Phase 2 scRNA-seq config template
├── scripts/
│   ├── 00_check_server.sh        # Check OS, CPU (AVX2), RAM, disk, installed tools
│   ├── 01_setup_workspace.sh     # Create refs/, data/, runs/, results/, logs/, tmp/
│   ├── 01b_create_conda_env.sh   # Fast Ubuntu 16.04-safe 'spatial10x' env setup
│   ├── 02_download_data.sh       # Config-driven download + md5 verify + extract + .tar cleanup
│   ├── 02_run_cellranger.sh      # Reusable cellranger count runner
│   ├── 03_archive_cleanup.sh     # Verify + instant mv archive + safe dry-run cleanup (Cell Ranger, Visium, Visium HD)
│   └── 04_run_spaceranger.sh     # Reusable spaceranger count runner (--cytaimage, --probe-set)
├── presentation/
│   └── index.html                # Interactive 3D slide deck explaining the full workflow
├── environment.yml               # Conda/pip dependency list
├── SOFTWARE_AND_DATA_LINKS.md    # Permanent links & md5 checksums (zero expiring URLs)
└── .gitignore                    # Blocks all raw data, refs, binaries, outputs, secrets
```

---

## Quick Start (Any Linux Server, Any Organ)

```bash
# 1. Clone repo on your server
git clone https://github.com/ashwini25177/10x-spatial-scrna-pipeline.git
cd 10x-spatial-scrna-pipeline
chmod +x scripts/*.sh

# 2. Check server hardware (recommended: >=8 cores AVX2, >=64 GB RAM)
bash scripts/00_check_server.sh

# 3. Create workspace directories & conda analysis environment
bash scripts/01_setup_workspace.sh
bash scripts/01b_create_conda_env.sh spatial10x
conda activate spatial10x

# 4. Download Cell Ranger & Space Ranger tarballs into software/
#    (copy fresh Linux curl links from SOFTWARE_AND_DATA_LINKS.md and verify md5sum)

# 5. PHASE 1 — Spatial (Visium HD Human Heart)
bash scripts/02_download_data.sh config/spaceranger_heart.env
bash scripts/04_run_spaceranger.sh config/spaceranger_heart.env
bash scripts/03_archive_cleanup.sh config/spaceranger_heart.env           # dry-run first!
bash scripts/03_archive_cleanup.sh config/spaceranger_heart.env --confirm # archive + clean raw data

# 6. PHASE 2 — Single-Cell (Cell Ranger, same GRCh38-2024-A reference)
#    Edit FASTQ_TAR_URL, FASTQ_TAR_MD5, SAMPLE_ID, SAMPLE_NAME in config/cellranger_heart.env
bash scripts/02_download_data.sh config/cellranger_heart.env
bash scripts/02_run_cellranger.sh config/cellranger_heart.env
bash scripts/03_archive_cleanup.sh config/cellranger_heart.env --confirm
```

> **Tip for long runs:** Wrap `04_run_spaceranger.sh` or `02_run_cellranger.sh` with `nohup ... > logs/run.log 2>&1 &` or run inside `tmux` / `screen` so SSH disconnects never stop your pipeline.

---

## Real-World Troubleshooting (Ubuntu 16.04 / `GLIBC 2.23`)

Every single issue below was hit and solved during setup:

| Problem | Root Cause | Solution (Built Into Our Scripts) |
| :--- | :--- | :--- |
| `conda env create` hung on `Solving environment:` for hours | Old Miniconda 23.1 classic solver mixing `defaults` + `conda-forge` + `bioconda` | Use `conda-forge --override-channels` for only `python=3.10 pip`, then `pip --no-cache-dir` (`01b_create_conda_env.sh`) |
| `pandas 2.3.3` failed compiling with `gcc 5.5.0` | No `manylinux_2_17` wheel for `pandas 2.3+` on `GLIBC 2.23` | Pin `"pandas<2.3"` and `"numpy<2.3"` with `--prefer-binary` |
| `leidenalg` failed: `igraph/igraph.h: No such file or directory` | Pip tried building C++ extension without headers | Install precompiled `python-igraph leidenalg` via `conda-forge --override-channels` |
| `ModuleNotFoundError: No module named 'pkg_resources'` | `setuptools 83` removed `pkg_resources` needed by `xarray-schema` (`squidpy`) | Pin `"setuptools<81"` |
| Dataset probe set says `2020-A` while reference is `2024-A` | Mismatched GENCODE builds drop/block probe mapping | Use Space Ranger `4.1.0`'s bundled `Visium_Human_Transcriptome_Probe_Set_v2.1.0_GRCh38-2024-A.csv` |
| `ERROR: This operating system version is unsupported (Ubuntu 16.04)` | 10x OS deprecation gate | Set `TENX_IGNORE_DEPRECATED_OS=1` in config |
| Disk space tight on shared `/data3` (`~141 GB` free) | Raw FASTQs + BAMs + temp files add up fast | Delete `.tar` right after extract, set `CREATE_BAM="false"`, archive `outs/` via `mv`, delete raw/temp after verifying |

---

## Security & Repo Hygiene
- **Never commit** expiring signed 10x download URLs (`?Expires=...&Signature=...`).
- **Never commit** raw FASTQs, `.btf`/`.tif` images, `.h5` matrices, `.cloupe` files, or genome references (enforced by `.gitignore`).

---

## License & Credits
- Pipeline scripts & presentation: maintained by [`@ashwini25177`](https://github.com/ashwini25177).
- Example dataset (`Visium_HD_6p5mm_Human_Heart`): © 10x Genomics, licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).
