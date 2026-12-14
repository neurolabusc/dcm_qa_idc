## About

dcm_qa_idc is a regression suite for [dcm2niix](https://github.com/rordenlab/dcm2niix), built from public [NCI Imaging Data Commons](https://imaging.datacommons.cancer.gov) (IDC) series that exercise scanners, modalities and encodings rarely seen in head MRI. Each case was found by surveying IDC v25 and checking dcm2niix against an independent pydicom decode.

## Running

`./batch.sh` (or `./batch.sh /path/to/dcm2niix`, or `exenam=/path/to/dcm2niix ./batch.sh`). `In/fetch.sh` first downloads the DICOMs listed in `In/manifest.tsv` from IDC's public buckets and verifies their SHA-256 (about 35 MB; cached in `In/<case>/`). Each case is converted with `-b y -ba y -z n -f '%m_%s_%r'` (`%r` keeps the two mammography views' names independent of file order) and must exit 0; NIfTI files must be byte-identical to the gzipped `Ref`, and JSON identical except `ConversionSoftwareVersion`.

## Cases

| Case | Feature | Expected |
|---|---|---|
| `hitachi_scenaria_view` | CT, BitsStored 13 signed, upper bits clear | sign-extended (air is negative), not 0..8191 |
| `fujifilm_scenaria_view` | Same scanner as FUJIFILM | as above |
| `hitachi_eclos` | CT, BitsStored 13 signed, already sign-extended | unchanged (control) |
| `siemens_xa` | XA with ImagerPixelSpacing (0018,1164) but no PixelSpacing | 0.308 mm voxels, not 1 mm |
| `ge_mammo_views` | MG For Processing, CC and ML views in one series, ImagerPixelSpacing only | two images, 0.094 mm voxels |
| `labelmap_deflate` | Label Map Segmentation (LABELMAP) in Deflated Explicit VR Little Endian | 3D label volume with Segments table |
| `siemens_gsp_original` | Siemens MR series whose one graphic slice position image (`ORIGINAL\SECONDARY\GSP`) is the only copy of its slice | GSP slice kept: equidistant 44-slice volume, no `_Eq` |
| `siemens_gsp_derived` | As above, `DERIVED\SECONDARY\GSP` | as above, 34 slices |
| `ge_ct_jpeg_extended` | NLST CT slice in 12-bit JPEG Extended (`1.2.840.10008.1.2.4.51`), as distributed | decoded with the built-in nanojpeg: within 1 of DCMTK `dcmdjpeg` (3% of voxels differ). TurboJPEG builds reject 12-bit JPEG, so they fail this case |

## Sources and licenses

All data are CC BY; cite the source collections when reusing them.

| Case | IDC collection | License | DOI | SeriesInstanceUID |
|---|---|---|---|---|
| `hitachi_scenaria_view` | cmb_crc | CC BY 4.0 | [10.7937/djg7-gz87](https://doi.org/10.7937/djg7-gz87) | 1.3.6.1.4.1.14519.5.2.1.102628559299839994362412635146672180757 |
| `fujifilm_scenaria_view` | cmb_brca | CC BY 4.0 | [10.7937/dx22-8j71](https://doi.org/10.7937/dx22-8j71) | 1.3.6.1.4.1.14519.5.2.1.36995526848894109099653981849373315400 |
| `hitachi_eclos` | cptac_lscc | CC BY 4.0 | [10.7937/k9/tcia.2018.6emub5l2](https://doi.org/10.7937/k9/tcia.2018.6emub5l2) | 1.3.6.1.4.1.14519.5.2.1.3320.3273.134762037963118072419115920407 |
| `siemens_xa` | cmb_mml | CC BY 4.0 | [10.7937/szkb-sw39](https://doi.org/10.7937/szkb-sw39) | 1.3.6.1.4.1.14519.5.2.1.42832551279901706221289907793622253532 |
| `ge_mammo_views` | tcga_brca | CC BY 3.0 | [10.7937/k9/tcia.2016.ab2nazrp](https://doi.org/10.7937/k9/tcia.2016.ab2nazrp) | 1.3.6.1.4.1.14519.5.2.1.9203.4002.660868224266283365432726865200 |
| `labelmap_deflate` | tcga_kirc | CC BY 4.0 | [10.5281/zenodo.22284133](https://doi.org/10.5281/zenodo.22284133) | 1.2.276.0.7230010.3.1.3.0.60199.1787705794.903270 |
| `siemens_gsp_original` | eay131 | CC BY 4.0 | [10.7937/c5ke-yx42](https://doi.org/10.7937/c5ke-yx42) | 1.3.6.1.4.1.14519.5.2.1.1620.1226.272860975084032170642349638800 |
| `siemens_gsp_derived` | eay131 | CC BY 4.0 | [10.7937/c5ke-yx42](https://doi.org/10.7937/c5ke-yx42) | 1.3.6.1.4.1.14519.5.2.1.1620.1226.273233183681625735714292854459 |
| `ge_ct_jpeg_extended` | nlst | CC BY 4.0 | [10.7937/tcia.hmq8-j677](https://doi.org/10.7937/tcia.hmq8-j677) | 1.3.6.1.4.1.14519.5.2.1.7009.9004.300915470453119236782416009817 |

Fedorov A, et al. National Cancer Institute Imaging Data Commons: Toward Transparency, Reproducibility, and Scalability in Imaging Artificial Intelligence. RadioGraphics 2023; 43(12): e230180. https://doi.org/10.1148/rg.230180
