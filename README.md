# Vietnam Location Mapping Workflow

![n8n](https://img.shields.io/badge/built%20with-n8n-EA4B71)
![PostgreSQL](https://img.shields.io/badge/database-PostgreSQL-336791)
![License: MIT](https://img.shields.io/badge/license-MIT-green)

A **data enrichment pipeline** built with [n8n](https://n8n.io/) and PostgreSQL that
collects, standardizes, and maps Vietnam's administrative units (province → district →
ward/commune) **before and after the 2025 administrative merger**, then rewrites the
addresses in a Vietnamese real-estate (housing) dataset to the new standard.

After the nationwide merger, old addresses no longer match the current administrative
map, which breaks location-based analysis. This pipeline unifies three official sources
into a single normalized administrative dataset and uses it to update legacy addresses
automatically.

## Architecture

```mermaid
flowchart LR
    subgraph Sources
        V[VnExpress<br/>microservices]
        S[sapnhap.bando.com.vn]
        G[GIS.vn]
    end

    subgraph n8n["n8n workflows"]
        C[01 · Collect<br/>multi-source data]
        M[02 · Map reorganization<br/>relationships]
        U[03 · Update housing<br/>dataset references]
    end

    subgraph PG["PostgreSQL"]
        F[(fact_administrative_profile)]
        MAP[(pre / post + map_* tables)]
        H[(vietnam_housing_dataset)]
    end

    V --> C
    S --> C
    G --> C
    C --> F
    F --> M --> MAP
    MAP --> U --> H
```

## Data sources

| Source | Provides |
|--------|----------|
| **VnExpress** microservices | Population, area, GRDP, budget, merger status (province & ward level) |
| **sapnhap.bando.com.vn** | Administrative hierarchy, administrative centers, list of merged units |
| **GIS.vn** | Administrative / postal / license-plate codes, coordinates, spatial stats |

All crawled records are upserted into a central `fact_administrative_profile` table in
PostgreSQL.

## Repository structure

```
.
├── workflows/
│   ├── setup/
│   │   └── 00-init-tables.json                      # Create PostgreSQL tables
│   ├── data-collection/                             # Sub-workflows called by step 01
│   │   ├── crawl-vnexpress.json
│   │   ├── crawl-sapnhap-bando.json
│   │   └── crawl-gis.json
│   └── pipeline/                                    # Main pipeline (run in order)
│       ├── 01-collect-multi-source-data.json
│       ├── 02-map-reorganization-relationships.json
│       └── 03-update-housing-dataset-references.json
├── sql/
│   └── schema.sql                                   # Readable copy of the DDL
└── docs/
    ├── data-dictionary.md                           # Field-level reference
    ├── vietnam-location-mapping-workflow_presentation.pptx
    └── vietnam-location-mapping-workflow_report.pdf
```

## Pipeline

| Step | Workflow | Description |
|------|----------|-------------|
| Setup | `setup/00-init-tables.json` | Create the required PostgreSQL tables |
| 01 | `pipeline/01-collect-multi-source-data.json` | Orchestrates the three crawl sub-workflows (VnExpress → sapnhap.bando → GIS) and loads `fact_administrative_profile` |
| 02 | `pipeline/02-map-reorganization-relationships.json` | Normalizes unit names (strip "Tỉnh"/"Thành phố" prefixes, uppercase, remove diacritics) and maps pre-merger ↔ post-merger relationships |
| 03 | `pipeline/03-update-housing-dataset-references.json` | Resolves province/district/ward references for the housing dataset, builds the post-merger `address_post`, and flags mapped rows via `is_mapped` |

## Database schema

The full DDL lives in [`sql/schema.sql`](sql/schema.sql) — a readable copy of the
statements run by `setup/00-init-tables.json`. Key tables:

| Table | Role |
|-------|------|
| `fact_administrative_profile` | Central fact table; unified records from all three sources |
| `tinh_thanh_pre` / `tinh_thanh_post` | Provinces before / after the merger |
| `quan_huyen_tx_thanhpho_pre` | Districts (pre-merger only) |
| `phuong_xa_pre` / `phuong_xa_post` | Wards/communes before / after the merger |
| `map_tinh_thanh` / `map_phuong_xa` | Pre ↔ post mapping tables |
| `vietnam_housing_dataset` | Target real-estate dataset whose addresses get enriched |

See [`docs/data-dictionary.md`](docs/data-dictionary.md) for a field-level reference of
`fact_administrative_profile` and the enriched housing columns.

## Requirements

- [n8n](https://n8n.io/) (self-hosted or cloud)
- PostgreSQL (the original project used a managed PostgreSQL instance on DigitalOcean)

## Usage

1. In n8n, import each `.json` file under `workflows/` (Workflows → Import from File).
2. Create a PostgreSQL credential in n8n and assign it to the Postgres nodes. The exported
   files only reference a credential **id and name** — they contain no passwords.
3. Create the tables — either run `setup/00-init-tables.json` from n8n, or apply the
   DDL directly: `psql "$DATABASE_URL" -f sql/schema.sql`.
4. Run the pipeline in order: `01` → `02` → `03`.

## Security note

n8n exports store only the credential id and name, never the actual secrets. Always
configure credentials inside n8n and never commit passwords or connection strings.

## Authors

Group 02 — Data Enrichment, Ho Chi Minh City University of Technology (HCMUT):
Võ Phạm Hoài Nam, Lê Văn Cường, Nguyễn Tấn Quỳnh Như, Phạm Ánh Linh.
