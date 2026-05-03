CREATE OR REPLACE TABLE `rakamin-494510.kf.kf_analisa` AS

SELECT
    transaksi.transaction_id,
    transaksi.date,
    transaksi.branch_id,
    cabang.branch_name,
    cabang.kota,
    cabang.provinsi,
    cabang.rating AS rating_cabang,
    transaksi.customer_name,
    transaksi.product_id,
    product.product_name,
    product.price AS actual_price,
    transaksi.discount_percentage,
    CASE
        WHEN product.price <= 50000   THEN 0.10
        WHEN product.price <= 100000  THEN 0.15
        WHEN product.price <= 300000  THEN 0.20
        WHEN product.price <= 500000  THEN 0.25
        ELSE 0.30
    END AS persentase_gross_laba,
    ROUND(product.price * (1 - transaksi.discount_percentage), 2) AS nett_sales,
    ROUND(
        product.price * (1 - transaksi.discount_percentage) *
        CASE
            WHEN product.price <= 50000   THEN 0.10
            WHEN product.price <= 100000  THEN 0.15
            WHEN product.price <= 300000  THEN 0.20
            WHEN product.price <= 500000  THEN 0.25
            ELSE 0.30
        END,
    2)  AS nett_profit,
    transaksi.rating AS rating_transaksi

FROM (
    SELECT *
    FROM `rakamin-494510.kf.transaksi-kf`
    QUALIFY ROW_NUMBER() OVER (PARTITION BY transaction_id ORDER BY date) = 1
) AS transaksi

LEFT JOIN (
    SELECT *
    FROM `rakamin-494510.kf.product-kf`
    QUALIFY ROW_NUMBER() OVER (PARTITION BY product_id ORDER BY product_id) = 1
) AS product ON transaksi.product_id = product.product_id

LEFT JOIN (
    SELECT *
    FROM `rakamin-494510.kf.kantor-cabang`
    QUALIFY ROW_NUMBER() OVER (PARTITION BY branch_id ORDER BY branch_id) = 1
) AS cabang ON transaksi.branch_id = cabang.branch_id;