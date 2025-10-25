CREATE OR REPLACE TABLE `rakamin-kimiafarma-476201.kimia_farma.tabel_analisa_kimia_farma` AS (
SELECT
    -- Kolom dari kf_final_transaction
    t.transaction_id,
    t.date,
    t.customer_name,
    t.discount_percentage,
    t.rating AS rating_transaksi,

    -- Kolom dari kf_product
    p.product_id,
    p.product_name,
    p.price AS actual_price,

    -- Kolom dari kf_kantor_cabang
    c.branch_id,
    c.branch_name,
    c.kota,
    c.provinsi,
    c.rating AS rating_cabang,

    -- ---- KOLOM KALKULASI ----

    -- 1. persentase_gross_laba (Sesuai aturan di PDF)
    CASE
        WHEN p.price <= 50000 THEN 0.10
        WHEN p.price > 50000 AND p.price <= 100000 THEN 0.15
        WHEN p.price > 100000 AND p.price <= 300000 THEN 0.20
        WHEN p.price > 300000 AND p.price <= 500000 THEN 0.25
        WHEN p.price > 500000 THEN 0.30
    END AS persentase_gross_laba,

    -- 2. nett_sales (Harga setelah diskon)
    (p.price * (1 - t.discount_percentage)) AS nett_sales,

    -- 3. nett_profit (Nett sales * persentase gross laba)
    (p.price * (1 - t.discount_percentage)) * (
        CASE
            WHEN p.price <= 50000 THEN 0.10
            WHEN p.price > 50000 AND p.price <= 100000 THEN 0.15
            WHEN p.price > 100000 AND p.price <= 300000 THEN 0.20
            WHEN p.price > 300000 AND p.price <= 500000 THEN 0.25
            WHEN p.price > 500000 THEN 0.30
        END
    ) AS nett_profit

FROM
    `rakamin-kimiafarma-476201.kimia_farma.kf_final_transaction` AS t
JOIN
    `rakamin-kimiafarma-476201.kimia_farma.kf_product` AS p
    ON t.product_id = p.product_id
JOIN
    `rakamin-kimiafarma-476201.kimia_farma.kf_kantor_cabang` AS c
    ON t.branch_id = c.branch_id
);