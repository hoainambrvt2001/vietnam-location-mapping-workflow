-- =============================================================================
-- Vietnam Location Mapping Workflow — PostgreSQL schema
-- =============================================================================
-- Reference copy of the DDL executed by workflows/setup/00-init-tables.json.
-- Tables are ordered so that foreign keys resolve when run top to bottom.
--
-- Naming convention:
--   *_pre   = administrative units BEFORE the 2025 merger
--   *_post  = administrative units AFTER the 2025 merger
--   map_*   = mapping tables linking pre <-> post units
-- =============================================================================


-- -----------------------------------------------------------------------------
-- Province / city (tỉnh, thành phố)
-- -----------------------------------------------------------------------------
CREATE TABLE public.tinh_thanh_pre (
    tinh_thanh_pre_id serial4       NOT NULL,
    ma_tinh_thanh     varchar(20)   NOT NULL,
    ten_tinh_thanh    varchar(100)  NOT NULL,
    ghi_chu           varchar(500)  NULL,
    CONSTRAINT tinh_thanh_pre_ma_tinh_thanh_key UNIQUE (ma_tinh_thanh),
    CONSTRAINT tinh_thanh_pre_pkey PRIMARY KEY (tinh_thanh_pre_id)
);
CREATE INDEX idx_tinh_thanh_pre_code ON public.tinh_thanh_pre USING btree (ma_tinh_thanh);

CREATE TABLE public.tinh_thanh_post (
    tinh_thanh_post_id serial4      NOT NULL,
    ma_tinh_thanh      varchar(20)  NOT NULL,
    ten_tinh_thanh     varchar(100) NOT NULL,
    ghi_chu            varchar(500) NULL,
    CONSTRAINT tinh_thanh_post_ma_tinh_thanh_key UNIQUE (ma_tinh_thanh),
    CONSTRAINT tinh_thanh_post_pkey PRIMARY KEY (tinh_thanh_post_id)
);
CREATE INDEX idx_tinh_thanh_post_code ON public.tinh_thanh_post USING btree (ma_tinh_thanh);


-- -----------------------------------------------------------------------------
-- District (quận, huyện, thị xã, thành phố thuộc tỉnh) — pre-merger only
-- -----------------------------------------------------------------------------
CREATE TABLE public.quan_huyen_tx_thanhpho_pre (
    quan_huyen_pre_id serial4      NOT NULL,
    tinh_thanh_pre_id int4         NOT NULL,
    ma_quan_huyen     varchar(20)  NOT NULL,
    ten_quan_huyen    varchar(100) NOT NULL,
    loai_donvi        varchar(50)  NOT NULL,
    ghi_chu           varchar(500) NULL,
    CONSTRAINT chk_loai_donvi_quan_huyen_pre CHECK (
        (loai_donvi)::text = ANY (ARRAY['Quận','Huyện','Thị xã','Thành phố']::text[])
    ),
    CONSTRAINT quan_huyen_tx_thanhpho_pre_ma_quan_huyen_key UNIQUE (ma_quan_huyen),
    CONSTRAINT quan_huyen_tx_thanhpho_pre_pkey PRIMARY KEY (quan_huyen_pre_id)
);
CREATE INDEX idx_quan_huyen_pre_tinh ON public.quan_huyen_tx_thanhpho_pre USING btree (tinh_thanh_pre_id);
ALTER TABLE public.quan_huyen_tx_thanhpho_pre
    ADD CONSTRAINT fk_qh_pre_tinh FOREIGN KEY (tinh_thanh_pre_id)
    REFERENCES public.tinh_thanh_pre (tinh_thanh_pre_id)
    ON DELETE RESTRICT ON UPDATE CASCADE;


-- -----------------------------------------------------------------------------
-- Ward / commune (phường, xã, thị trấn, đặc khu)
-- -----------------------------------------------------------------------------
CREATE TABLE public.phuong_xa_pre (
    phuong_xa_pre_id  serial4      NOT NULL,
    quan_huyen_pre_id int4         NOT NULL,
    ma_phuong_xa      varchar(20)  NOT NULL,
    ten_phuong_xa     varchar(100) NOT NULL,
    loai_donvi        varchar(50)  NOT NULL,
    ghi_chu           varchar(500) NULL,
    CONSTRAINT chk_loai_donvi_phuong_xa_pre CHECK (
        (loai_donvi)::text = ANY (ARRAY['Phường','Xã','Thị trấn']::text[])
    ),
    CONSTRAINT phuong_xa_pre_ma_phuong_xa_key UNIQUE (ma_phuong_xa),
    CONSTRAINT phuong_xa_pre_pkey PRIMARY KEY (phuong_xa_pre_id)
);
CREATE INDEX idx_phuong_xa_pre_qh ON public.phuong_xa_pre USING btree (quan_huyen_pre_id);
ALTER TABLE public.phuong_xa_pre
    ADD CONSTRAINT fk_px_pre_qh FOREIGN KEY (quan_huyen_pre_id)
    REFERENCES public.quan_huyen_tx_thanhpho_pre (quan_huyen_pre_id)
    ON DELETE RESTRICT ON UPDATE CASCADE;

-- Post-merger wards attach directly to a province (no intermediate district level).
CREATE TABLE public.phuong_xa_post (
    phuong_xa_post_id  serial4      NOT NULL,
    tinh_thanh_post_id int4         NOT NULL,
    ma_phuong_xa       varchar(20)  NOT NULL,
    ten_phuong_xa      varchar(100) NOT NULL,
    loai_donvi         varchar(50)  NOT NULL,
    ghi_chu            varchar(500) NULL,
    CONSTRAINT chk_loai_donvi_phuong_xa_post CHECK (
        (loai_donvi)::text = ANY (ARRAY['Phường','Xã','Thị trấn','Đặc khu']::text[])
    ),
    CONSTRAINT phuong_xa_post_ma_phuong_xa_key UNIQUE (ma_phuong_xa),
    CONSTRAINT phuong_xa_post_pkey PRIMARY KEY (phuong_xa_post_id)
);
CREATE INDEX idx_phuong_xa_post_tinh ON public.phuong_xa_post USING btree (tinh_thanh_post_id);
ALTER TABLE public.phuong_xa_post
    ADD CONSTRAINT fk_px_post_tinh FOREIGN KEY (tinh_thanh_post_id)
    REFERENCES public.tinh_thanh_post (tinh_thanh_post_id)
    ON DELETE RESTRICT ON UPDATE CASCADE;


-- -----------------------------------------------------------------------------
-- Mapping tables: pre-merger unit  <->  post-merger unit
-- -----------------------------------------------------------------------------
CREATE TABLE public.map_tinh_thanh (
    map_tinh_thanh_id  serial4     NOT NULL,
    tinh_thanh_pre_id  int4        NOT NULL,
    tinh_thanh_post_id int4        NOT NULL,
    loai_sapnhap       varchar(50) NOT NULL,
    ngay_hieuluc       date        NULL,
    ghi_chu            varchar(500) NULL,
    CONSTRAINT map_tinh_thanh_pkey PRIMARY KEY (map_tinh_thanh_id)
);
CREATE INDEX idx_map_tinh_post ON public.map_tinh_thanh USING btree (tinh_thanh_post_id);
CREATE INDEX idx_map_tinh_pre  ON public.map_tinh_thanh USING btree (tinh_thanh_pre_id);
ALTER TABLE public.map_tinh_thanh
    ADD CONSTRAINT fk_map_tinh_post FOREIGN KEY (tinh_thanh_post_id)
    REFERENCES public.tinh_thanh_post (tinh_thanh_post_id)
    ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE public.map_tinh_thanh
    ADD CONSTRAINT fk_map_tinh_pre FOREIGN KEY (tinh_thanh_pre_id)
    REFERENCES public.tinh_thanh_pre (tinh_thanh_pre_id)
    ON DELETE RESTRICT ON UPDATE CASCADE;

CREATE TABLE public.map_phuong_xa (
    map_phuong_xa_id  serial4     NOT NULL,
    phuong_xa_pre_id  int4        NOT NULL,
    phuong_xa_post_id int4        NOT NULL,
    loai_sapnhap      varchar(50) NOT NULL,
    ngay_hieuluc      date        NULL,
    ghi_chu           varchar(500) NULL,
    CONSTRAINT map_phuong_xa_pkey PRIMARY KEY (map_phuong_xa_id)
);
CREATE INDEX idx_map_px_post ON public.map_phuong_xa USING btree (phuong_xa_post_id);
CREATE INDEX idx_map_px_pre  ON public.map_phuong_xa USING btree (phuong_xa_pre_id);
ALTER TABLE public.map_phuong_xa
    ADD CONSTRAINT fk_map_px_post FOREIGN KEY (phuong_xa_post_id)
    REFERENCES public.phuong_xa_post (phuong_xa_post_id)
    ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE public.map_phuong_xa
    ADD CONSTRAINT fk_map_px_pre FOREIGN KEY (phuong_xa_pre_id)
    REFERENCES public.phuong_xa_pre (phuong_xa_pre_id)
    ON DELETE RESTRICT ON UPDATE CASCADE;


-- -----------------------------------------------------------------------------
-- Central fact table — unified, normalized administrative profile
-- Loaded by the data-collection sub-workflows (source = vnexpress / sapnhap / gis).
-- -----------------------------------------------------------------------------
CREATE TABLE public.fact_administrative_profile (
    "source"                       text          NULL,
    cap_diachinh                   int4          NOT NULL,
    dackhu_cnt                     int4          NULL,
    dan_so                         int4          NULL,
    dan_so_bq                      int4          NULL,
    diachi_trungtam_hanhchinh      text          NULL,
    diachi_trungtam_hanhchinh_flg  bool          NULL,
    dien_tich                      numeric(20,2) NULL,
    dien_tich_bq                   int4          NULL,
    donvi_hanhchinh                text          NULL,
    donvi_hanhchinh_2              text          NULL,
    donvi_hanhchinh_truocsapnhap   text          NULL,
    donvi_hanhchinh_truocsapnhap_2 text          NULL,
    dvhc_cnt                       int4          NULL,
    grdp                           numeric(20,2) NULL,
    grdp2024                       numeric(20,2) NULL,
    hieu_luc                       bool          NULL,
    kinh_do                        numeric(10,6) NULL,
    ma_biensoxe                    text          NULL,
    ma_buudien                     text          NULL,
    ma_diachinh                    text          NULL,
    ma_hanhchinh                   text          NOT NULL,
    ma_phuongxa                    text          NULL,
    mien                           text          NULL,
    ngan_sach                      numeric(20,2) NULL,
    ngay_nhap                      timestamptz   NULL,
    ngay_tao                       timestamptz   NULL,
    phuong_cnt                     int4          NULL,
    pii2024                        numeric(20,2) NULL,
    rank_dan_so                    int4          NULL,
    rank_dien_tich                 int4          NULL,
    rank_grdp                      int4          NULL,
    rank_grdp2024                  int4          NULL,
    rank_ngan_sach                 int4          NULL,
    rank_pii2024                   int4          NULL,
    sap_nhap_flag                  bool          NULL,
    soluong_cang                   int4          NULL,
    soluong_dackhu                 int4          NULL,
    soluong_dvhc_capxa             int4          NULL,
    soluong_phuong                 int4          NULL,
    soluong_sanbay                 int4          NULL,
    soluong_trungtam_hanhchinh     int4          NULL,
    soluong_xa                     int4          NULL,
    ten_diachinh_captren           text          NULL,
    ten_diachinh_cu                text          NULL,
    ten_hanhchinh                  text          NULL,
    ten_hanhchinh_2                text          NULL,
    ten_hanhchinh_sausapnhap       int4          NULL,
    ten_hanhchinh_truocsapnhap     text          NULL,
    ten_hanhchinh_truocsapnhap_1   text          NULL,
    ten_hanhchinh_truocsapnhap_2   text          NULL,
    ten_hienthi_truocsapnhap       text          NULL,
    trungtam_hanhchinh             text          NULL,
    vi_do                          numeric(10,6) NULL,
    vung                           text          NULL,
    xa_cnt                         int4          NULL,
    id                             serial4       NOT NULL,
    CONSTRAINT fact_administrative_profile_pkey PRIMARY KEY (id)
);


-- -----------------------------------------------------------------------------
-- Target dataset: Vietnam real-estate listings whose addresses get enriched.
-- *_pre_id columns link a listing to its resolved pre-merger units;
-- *_post columns hold the rebuilt post-merger address; is_mapped flags success.
-- -----------------------------------------------------------------------------
CREATE TABLE public.vietnam_housing_dataset (
    id                serial4       NOT NULL,
    address           text          NULL,
    area              numeric(10,2) NULL,
    frontage          numeric(10,2) NULL,
    access_road       numeric(10,2) NULL,
    house_direction   varchar(50)   NULL,
    balcony_direction varchar(50)   NULL,
    floors            numeric(3,1)  NULL,
    bedrooms          int4          NULL,
    bathrooms         int4          NULL,
    legal_status      varchar(50)   NULL,
    furniture_state   varchar(50)   NULL,
    price             numeric(12,2) NULL,
    address_clean     text          NULL,
    commune           text          NULL,
    ward              text          NULL,
    province          text          NULL,
    created_at        timestamp DEFAULT CURRENT_TIMESTAMP NULL,
    province_post     text          NULL,
    commune_post      text          NULL,
    address_post      text          NULL,
    phuong_xa_pre_id  int4          NULL,
    quan_huyen_pre_id int4          NULL,
    tinh_thanh_pre_id int4          NULL,
    is_mapped         bool DEFAULT false NULL,
    CONSTRAINT vietnam_housing_dataset_pkey PRIMARY KEY (id)
);
CREATE INDEX idx_commune             ON public.vietnam_housing_dataset USING btree (commune);
CREATE INDEX idx_housing_tinh_thanh  ON public.vietnam_housing_dataset USING btree (tinh_thanh_pre_id);
CREATE INDEX idx_province            ON public.vietnam_housing_dataset USING btree (province);
CREATE INDEX idx_province_ward       ON public.vietnam_housing_dataset USING btree (province, ward);
CREATE INDEX idx_province_ward_commune ON public.vietnam_housing_dataset USING btree (province, ward, commune);
CREATE INDEX idx_ward                ON public.vietnam_housing_dataset USING btree (ward);

ALTER TABLE public.vietnam_housing_dataset
    ADD CONSTRAINT fk_housing_phuong_xa FOREIGN KEY (phuong_xa_pre_id)
    REFERENCES public.phuong_xa_pre (phuong_xa_pre_id)
    ON DELETE SET NULL ON UPDATE CASCADE;
ALTER TABLE public.vietnam_housing_dataset
    ADD CONSTRAINT fk_housing_quan_huyen FOREIGN KEY (quan_huyen_pre_id)
    REFERENCES public.quan_huyen_tx_thanhpho_pre (quan_huyen_pre_id)
    ON DELETE SET NULL ON UPDATE CASCADE;
ALTER TABLE public.vietnam_housing_dataset
    ADD CONSTRAINT fk_housing_tinh_thanh FOREIGN KEY (tinh_thanh_pre_id)
    REFERENCES public.tinh_thanh_pre (tinh_thanh_pre_id)
    ON DELETE SET NULL ON UPDATE CASCADE;
