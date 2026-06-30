# Data Dictionary

Field-level reference for the two most important tables. Data types reflect the actual
DDL in [`../sql/schema.sql`](../sql/schema.sql); definitions and samples are sourced from
the project report.

> **Naming note** — most columns are in Vietnamese. `*_truocsapnhap` = *before merger*,
> `*_sausapnhap` = *after merger*. The fact table mixes pre- and post-merger attributes
> in a single row, distinguished by `cap_diachinh` (administrative level) and `source`.

---

## `fact_administrative_profile`

Central fact table. One row per administrative unit, unified from all three sources
(`source` = `pcotinh` / `ptracuu` / `gis` / `tra_cuu_thanh_pho` / `tra_cuu_phuong_xa`).

### Identity & source

| Column | Type | Definition | Sample |
|--------|------|------------|--------|
| `id` | serial4 (PK) | Surrogate primary key | `1` |
| `source` | text | Origin of the record | `pcotinh` |
| `cap_diachinh` | int4 (NOT NULL) | Administrative level: 1 = province, 2 = district, 3 = commune | `2` |
| `ma_hanhchinh` | text (NOT NULL) | Administrative code | `7` |
| `ma_diachinh` | text | Administrative division code | `27316` |
| `ma_phuongxa` | text | Ward/commune-level administrative code | `7` |
| `ma_buudien` | text | Postal code | `10000` |
| `ma_biensoxe` | text | License-plate codes registered to the province | `29, 30, 31, 32, 33` |

### Names — current / post-merger

| Column | Type | Definition | Sample |
|--------|------|------------|--------|
| `ten_hanhchinh` | text | New province/city name after the merger | `Hà Nội` |
| `ten_hanhchinh_2` | text | Ward/commune name per the latest list | `Bảo Lộc` |
| `ten_hanhchinh_sausapnhap` | int4 | Administrative code of the ward/commune (unique id) | `1071` |
| `donvi_hanhchinh` | text | Administrative unit type | `Tỉnh` / `Thành phố` |
| `donvi_hanhchinh_2` | text | Ward-level unit type | `Phường` |
| `ten_diachinh_captren` | text | Parent administrative division name | `TP. Hồ Chí Minh` |
| `trungtam_hanhchinh` | text | Administrative center | `Tuyên Quang` |
| `diachi_trungtam_hanhchinh` | text | Address of the administrative center | `Số 2, phố Trúc Bạch, phường Ba Đình` |
| `diachi_trungtam_hanhchinh_flg` | bool | Whether the center address is valid/parseable | `true` |

### Names — pre-merger

| Column | Type | Definition | Sample |
|--------|------|------------|--------|
| `ten_hanhchinh_truocsapnhap` | text | Old province name before the merger | `Kiên Giang` |
| `ten_hanhchinh_truocsapnhap_1` | text | Old district the ward belonged to | `Kiên Hải` |
| `ten_hanhchinh_truocsapnhap_2` | text | Old ward name before the merger | `Huyện Kiên Hải` |
| `ten_hienthi_truocsapnhap` | text | Ward name as displayed in the old data | `Huyện Kiên Hải` |
| `ten_diachinh_cu` | text | Old administrative division name (HTML-formatted) | `Phường 5 (Quận 5), Phường 7 (Quận 5)` |
| `donvi_hanhchinh_truocsapnhap` | text | Province merged into the current unit | `Hưng Yên` |
| `donvi_hanhchinh_truocsapnhap_2` | text | Ward/commune merged into the current unit | `Phường Xuân Hòa` |
| `sap_nhap_flag` | bool | Marks pre-merger provinces | `true` |

### Demographics & economics

| Column | Type | Definition | Sample |
|--------|------|------------|--------|
| `dan_so` | int4 | Population (most recent year) | `1865270` |
| `dan_so_bq` | int4 | Average population | `81229` |
| `dien_tich` | numeric(20,2) | Natural area (km²) | `13795.50` |
| `dien_tich_bq` | int4 | Average area | `1320` |
| `grdp` | numeric(20,2) | Gross Regional Domestic Product (billion VND) | `1778271` |
| `grdp2024` | numeric(20,2) | GRDP per capita 2024 (million VND/person) | `186.76` |
| `ngan_sach` | numeric(20,2) | Total state budget revenue (billion VND) | `507.42` |
| `pii2024` | numeric(20,2) | Provincial Competitiveness Index (PCI/PII) 2024 | `55.85` |

### Rankings (1–63 nationwide)

| Column | Type | Definition |
|--------|------|------------|
| `rank_dan_so` | int4 | Population rank |
| `rank_dien_tich` | int4 | Area rank |
| `rank_grdp` | int4 | GRDP rank |
| `rank_grdp2024` | int4 | GRDP-per-capita rank (2024) |
| `rank_ngan_sach` | int4 | Budget-revenue rank (2024) |
| `rank_pii2024` | int4 | PII rank (2024) |

### Geography

| Column | Type | Definition | Sample |
|--------|------|------------|--------|
| `kinh_do` | numeric(10,6) | Longitude | `105.099` |
| `vi_do` | numeric(10,6) | Latitude | `21.024` |
| `mien` | text | Region: Miền Bắc / Miền Trung / Miền Nam | `Miền Bắc` |
| `vung` | text | Geographic region | `Đồng bằng` |

### Sub-unit counts

| Column | Type | Definition | Sample |
|--------|------|------------|--------|
| `dvhc_cnt` | int4 | Number of lower-level administrative units | `126` |
| `soluong_trungtam_hanhchinh` | int4 | Total subordinate units (districts, towns, …) | `126` |
| `phuong_cnt` / `soluong_phuong` | int4 | Number of urban wards | `30` / `51` |
| `xa_cnt` / `soluong_xa` | int4 | Number of communes | `22` / `0` |
| `dackhu_cnt` / `soluong_dackhu` | int4 | Number of special zones (đặc khu) | `2` |
| `soluong_dvhc_capxa` | int4 | Number of commune-level units | `0` |
| `soluong_cang` | int4 | Number of seaports | `1` |
| `soluong_sanbay` | int4 | Number of civil airports | `1` |

### Status & audit

| Column | Type | Definition | Sample |
|--------|------|------------|--------|
| `hieu_luc` | bool | Validity status | `true` |
| `ngay_nhap` | timestamptz | Import date | `2025-07-14T08:16:41Z` |
| `ngay_tao` | timestamptz | Creation date | `2025-06-17T12:20:19Z` |

---

## `vietnam_housing_dataset`

The target real-estate dataset. Original listing fields (`address`, `area`, `price`, …)
are kept as-is; the columns below are **added by the enrichment pipeline** (step 03).

| Column | Type | Definition |
|--------|------|------------|
| `address` | text | Original full address (street, ward, district, province) |
| `address_clean` | text | Cleaned/normalized version of the original address |
| `province` / `ward` / `commune` | text | Parsed components of the original address |
| `tinh_thanh_pre_id` | int4 → `tinh_thanh_pre` | Resolved pre-merger province |
| `quan_huyen_pre_id` | int4 → `quan_huyen_tx_thanhpho_pre` | Resolved pre-merger district |
| `phuong_xa_pre_id` | int4 → `phuong_xa_pre` | Resolved pre-merger ward/commune |
| `province_post` | text | Province name under the post-merger standard |
| `commune_post` | text | Ward/commune name under the post-merger standard |
| `address_post` | text | Rebuilt full address (street → ward → province), post-merger |
| `is_mapped` | bool | `true` once the row has been successfully mapped to the new standard |

The `*_pre_id` foreign keys use `ON DELETE SET NULL` so a listing is never lost if a
referenced administrative unit is removed. Mapping queries only write when the target
column is empty, making step 03 safe to re-run (idempotent).
