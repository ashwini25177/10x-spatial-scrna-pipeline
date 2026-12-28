# Software, Reference & Public Dataset Links

All links below are **official, permanent URLs** (no expiring signed tokens).  
For `Cell Ranger` and `Space Ranger` binaries, visit the official Downloads page in your browser, accept the license, and copy your fresh Linux `curl` link directly to the server.

---

## 1. Software & Pipelines

| Tool | Version Used | Purpose | Official Page | Archive md5sum (Linux x86_64) |
| :--- | :--- | :--- | :--- | :--- |
| **Space Ranger** | `4.1.0` (Apr 7, 2026) | Visium / Visium HD spatial alignment, binning, cell segmentation, `.cloupe` | https://www.10xgenomics.com/support/software/space-ranger/downloads | `e71e010e47e8b0b4d1a7afc851b01f6d` (`962 MB`) |
| **Cell Ranger** | `11.0.0` | Chromium single-cell / single-nucleus RNA-seq alignment & counting | https://www.10xgenomics.com/support/software/cell-ranger/downloads | `ae2eda52cdb15d9ae782306f759249c8` (`1.1 GB`) |
| **Loupe Browser** | `v9.1` | Free desktop app (Windows / macOS) to visually inspect `.cloupe` files | https://www.10xgenomics.com/support/software/loupe-browser/downloads | — |
| **Space Ranger Docs** | `latest` | Tutorials & output format guide | https://www.10xgenomics.com/support/software/space-ranger/latest/analysis/outputs/output-overview | — |
| **Cell Ranger Docs** | `latest` | Tutorials & output format guide | https://www.10xgenomics.com/support/software/cell-ranger/latest/tutorials | — |
| **10x Spatial Portal** | — | Spatial transcriptomics overview & data analysis guide | https://www.10xgenomics.com/spatial-transcriptomics#data-analysis | — |

---

## 2. Reference Genomes (Shared Between Cell Ranger & Space Ranger)

| Reference | Size | md5sum | Direct Download URL | Notes |
| :--- | :--- | :--- | :--- | :--- |
| **Human (`GRCh38-2024-A`)** | `11 GB` | `a7b5b7ceefe10e435719edc1a8b8b2fa` | https://cf.10xgenomics.com/supp/cell-exp/refdata-gex-GRCh38-2024-A.tar.gz | **Download ONCE.** Used by both Cell Ranger & Space Ranger. |
| **Mouse (`GRCm39-2024-A`)** *(optional)* | `9.7 GB` | `37c51137ccaeabd4d151f80dc86ce0b3` | https://cf.10xgenomics.com/supp/cell-exp/refdata-gex-GRCm39-2024-A.tar.gz | Only needed for mouse datasets. |

### Probe Set Used for Visium HD Human Heart FFPE
Bundled **inside** `spaceranger-4.1.0` (0 extra download):
```text
spaceranger-4.1.0/external/tenx_feature_references/targeted_panels/Visium_Human_Transcriptome_Probe_Set_v2.1.0_GRCh38-2024-A.csv
```
> Why `v2.1.0_GRCh38-2024-A` instead of the dataset page's `v2.0_GRCh38-2020-A`?  
> Same Visium Human Probe Kit v2 chemistry, remapped to **`GRCh38-2024-A`** so Space Ranger and Cell Ranger share the **exact same genome annotation build** for downstream integration.

---

## 3. Phase 1 Dataset — Human Heart Visium HD (CC BY 4.0)

- **Dataset page:** https://www.10xgenomics.com/datasets/visium-hd-spatial-gene-expression-library-human-heart-ffpe-6-5-mm-capture-area
- **Sample:** Adult human heart (FFPE, 5 µm section, Donor Network West)
- **Slide / Area:** `H1-ZX2RP3Y` / `A1` (Visium CytAssist, Olympus VS200 20X H&E)
- **Sequencing:** Illumina NovaSeq X, `199 M` read pairs (43 bp R1, 50 bp R2)
- **License:** [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)
- **10x Published QC Summary:** https://cf.10xgenomics.com/samples/spatial-exp/4.1.0/Visium_HD_6p5mm_Human_Heart/Visium_HD_6p5mm_Human_Heart_web_summary.html

| File | Size | md5sum | Direct Download URL |
| :--- | :--- | :--- | :--- |
| CytAssist image (`image.tif`) | `27.2 MB` | `8abbb9b44952fec8db73690c6c8829b4` | https://cf.10xgenomics.com/samples/spatial-exp/4.1.0/Visium_HD_6p5mm_Human_Heart/Visium_HD_6p5mm_Human_Heart_image.tif |
| H&E Microscope image (`tissue_image.btf`) | `5.81 GB` | `239d2d3ad84d06dec1340297d8eae21d` | https://cf.10xgenomics.com/samples/spatial-exp/4.1.0/Visium_HD_6p5mm_Human_Heart/Visium_HD_6p5mm_Human_Heart_tissue_image.btf |
| Raw FASTQs (`fastqs.tar`) | `14.1 GB` | `2be9395b5215664c6c5d9932fb06b383` | https://cf.10xgenomics.com/samples/spatial-exp/4.1.0/Visium_HD_6p5mm_Human_Heart/Visium_HD_6p5mm_Human_Heart_fastqs.tar |
| Probe Set CSV (`v2.0 / 2020-A`) *(optional)* | `6.13 MB` | `a74f1583689de3c9f95164b2fc090194` | https://cf.10xgenomics.com/samples/spatial-exp/4.1.0/Visium_HD_6p5mm_Human_Heart/Visium_HD_6p5mm_Human_Heart_probe_set.csv |

*(Pre-computed Loupe files `cloupe_008um.cloupe` 3.86 GB and `cloupe_cell.cloupe` 3.73 GB are skipped when running Space Ranger from raw FASTQs.)*

---

## 4. Phase 2 Reference Datasets — Human Heart Single-Cell / Single-Nucleus (Next)

| Resource | Accession / Portal | Notes |
| :--- | :--- | :--- |
| **10x Datasets Portal** (filter: Human + Heart + Cell Ranger) | https://www.10xgenomics.com/datasets | Check if raw FASTQs are open on your chosen release. |
| **Human Cell Atlas — Adult Human Heart** (Litvinuková et al., *Nature* 2020) | `ERP123138` / `PRJEB39602` | Open raw 10x Chromium FASTQs via ENA: https://www.ebi.ac.uk/ena/browser/view/ERP123138 |
| **Heart Cell Atlas v2 — Cardiac Niches** (Kanemaru et al., *Nature* 2023) | `E-MTAB-12975` | Multi-region spatial + multiomics reference |
| **Cell Ranger Quick Sanity Test (`pbmc_1k_v3`)** | `5.17 GB` | https://cf.10xgenomics.com/samples/cell-exp/3.0.0/pbmc_1k_v3/pbmc_1k_v3_fastqs.tar |

---

## 5. Additional Human Brain / Heart Datasets (Future Organs)

- **Visium HD Human Brain Cancer (FFPE):** https://www.10xgenomics.com/datasets/visium-hd-spatial-gene-expression-library-human-brain-cancer-ffpe-6-5-mm-capture-area
- **Visium Human Brain Cancer (11 mm, FFPE):** https://www.10xgenomics.com/datasets/human-brain-cancer-11-mm-capture-area-ffpe-2-standard
- **Adult Human Brain — Cerebral Cortex (IF):** https://www.10xgenomics.com/datasets/adult-human-brain-2-cerebral-cortex-unknown-orientation-stains-anti-snap25-anti-nfh-1-1-0
