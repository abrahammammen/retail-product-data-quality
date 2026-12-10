/* =====================================================================
   Project 1 - Retail Product Data Quality
   Step 01: create the database, schemas and staging tables, then load
            the 9 Olist CSV files.

   Design choice (say this in interviews):
   Staging tables hold every column as text, exactly as it arrived.
   Nothing is rejected on load. Typing and validation happen later in
   the dq schema, so a bad value becomes a data quality finding instead
   of a failed load. Same idea as staging vs consumption schemas in MDM.

   Before running: unzip the Kaggle download into C:\olist\
   (outside OneDrive, so the SQL Server service account can read it).
   Run this file in SSMS connected to ABELAPTOP\MSSQLTEST.
   ===================================================================== */

-- 1. Database and schemas -------------------------------------------------
IF DB_ID('olist_dq') IS NULL
    CREATE DATABASE olist_dq;
GO
USE olist_dq;
GO
IF SCHEMA_ID('stg') IS NULL EXEC('CREATE SCHEMA stg');  -- raw, as delivered
IF SCHEMA_ID('dq')  IS NULL EXEC('CREATE SCHEMA dq');   -- rules and outputs
GO

-- 2. Staging tables (all text) -------------------------------------------
DROP TABLE IF EXISTS stg.customers, stg.geolocation, stg.order_items,
    stg.order_payments, stg.order_reviews, stg.orders, stg.products,
    stg.sellers, stg.category_translation;
GO
CREATE TABLE stg.customers (
    customer_id               NVARCHAR(50),
    customer_unique_id        NVARCHAR(50),
    customer_zip_code_prefix  NVARCHAR(10),
    customer_city             NVARCHAR(100),
    customer_state            NVARCHAR(5)
);
CREATE TABLE stg.geolocation (
    geolocation_zip_code_prefix NVARCHAR(10),
    geolocation_lat             NVARCHAR(30),
    geolocation_lng             NVARCHAR(30),
    geolocation_city            NVARCHAR(100),
    geolocation_state           NVARCHAR(5)
);
CREATE TABLE stg.order_items (
    order_id             NVARCHAR(50),
    order_item_id        NVARCHAR(10),
    product_id           NVARCHAR(50),
    seller_id            NVARCHAR(50),
    shipping_limit_date  NVARCHAR(30),
    price                NVARCHAR(20),
    freight_value        NVARCHAR(20)
);
CREATE TABLE stg.order_payments (
    order_id              NVARCHAR(50),
    payment_sequential    NVARCHAR(10),
    payment_type          NVARCHAR(30),
    payment_installments  NVARCHAR(10),
    payment_value         NVARCHAR(20)
);
CREATE TABLE stg.order_reviews (
    review_id                NVARCHAR(50),
    order_id                 NVARCHAR(50),
    review_score             NVARCHAR(5),
    review_comment_title     NVARCHAR(200),
    review_comment_message   NVARCHAR(MAX),
    review_creation_date     NVARCHAR(30),
    review_answer_timestamp  NVARCHAR(30)
);
CREATE TABLE stg.orders (
    order_id                       NVARCHAR(50),
    customer_id                    NVARCHAR(50),
    order_status                   NVARCHAR(30),
    order_purchase_timestamp       NVARCHAR(30),
    order_approved_at              NVARCHAR(30),
    order_delivered_carrier_date   NVARCHAR(30),
    order_delivered_customer_date  NVARCHAR(30),
    order_estimated_delivery_date  NVARCHAR(30)
);
CREATE TABLE stg.products (
    product_id                  NVARCHAR(50),
    product_category_name       NVARCHAR(100),
    product_name_lenght         NVARCHAR(10),   -- source spelling kept on purpose
    product_description_lenght  NVARCHAR(10),
    product_photos_qty          NVARCHAR(10),
    product_weight_g            NVARCHAR(20),
    product_length_cm           NVARCHAR(20),
    product_height_cm           NVARCHAR(20),
    product_width_cm            NVARCHAR(20)
);
CREATE TABLE stg.sellers (
    seller_id               NVARCHAR(50),
    seller_zip_code_prefix  NVARCHAR(10),
    seller_city             NVARCHAR(100),
    seller_state            NVARCHAR(5)
);
CREATE TABLE stg.category_translation (
    product_category_name          NVARCHAR(100),
    product_category_name_english  NVARCHAR(100)
);
GO

-- 3. Load the files -------------------------------------------------------
-- FORMAT = 'CSV' handles quoted text with commas and line breaks.
-- CODEPAGE 65001 = UTF-8 for Portuguese characters. FIRSTROW = 2 skips the header.
--
-- The files do NOT all end their lines the same way (checked byte by byte):
--   7 files end lines with LF only (0x0a)            -> ROWTERMINATOR = '0x0a'
--   order_reviews and category_translation use CR+LF -> ROWTERMINATOR = '0x0d0a'
-- order_reviews also has ~5,500 line breaks inside quoted comment text,
-- which FORMAT = 'CSV' keeps inside the comment instead of starting a new row.
-- Each load has its own GO, so one failed file does not stop the others.

BULK INSERT stg.customers            FROM 'C:\olist\olist_customers_dataset.csv' WITH (FORMAT='CSV', FIRSTROW=2, CODEPAGE='65001', ROWTERMINATOR='0x0a', TABLOCK);
GO
BULK INSERT stg.geolocation          FROM 'C:\olist\olist_geolocation_dataset.csv' WITH (FORMAT='CSV', FIRSTROW=2, CODEPAGE='65001', ROWTERMINATOR='0x0a', TABLOCK);
GO
BULK INSERT stg.order_items          FROM 'C:\olist\olist_order_items_dataset.csv' WITH (FORMAT='CSV', FIRSTROW=2, CODEPAGE='65001', ROWTERMINATOR='0x0a', TABLOCK);
GO
BULK INSERT stg.order_payments       FROM 'C:\olist\olist_order_payments_dataset.csv' WITH (FORMAT='CSV', FIRSTROW=2, CODEPAGE='65001', ROWTERMINATOR='0x0a', TABLOCK);
GO
BULK INSERT stg.orders               FROM 'C:\olist\olist_orders_dataset.csv' WITH (FORMAT='CSV', FIRSTROW=2, CODEPAGE='65001', ROWTERMINATOR='0x0a', TABLOCK);
GO
BULK INSERT stg.products             FROM 'C:\olist\olist_products_dataset.csv' WITH (FORMAT='CSV', FIRSTROW=2, CODEPAGE='65001', ROWTERMINATOR='0x0a', TABLOCK);
GO
BULK INSERT stg.sellers              FROM 'C:\olist\olist_sellers_dataset.csv' WITH (FORMAT='CSV', FIRSTROW=2, CODEPAGE='65001', ROWTERMINATOR='0x0a', TABLOCK);
GO
BULK INSERT stg.order_reviews        FROM 'C:\olist\olist_order_reviews_dataset.csv' WITH (FORMAT='CSV', FIRSTROW=2, CODEPAGE='65001', ROWTERMINATOR='0x0d0a', TABLOCK);
GO
BULK INSERT stg.category_translation FROM 'C:\olist\product_category_name_translation.csv' WITH (FORMAT='CSV', FIRSTROW=2, CODEPAGE='65001', ROWTERMINATOR='0x0d0a', TABLOCK);
GO

-- 4. Row-count check ------------------------------------------------------
-- Expected counts are the published Kaggle numbers. Every row should say MATCH.
WITH loaded AS (
    SELECT 'customers' AS tbl, COUNT(*) AS loaded_rows FROM stg.customers
    UNION ALL SELECT 'geolocation',          COUNT(*) FROM stg.geolocation
    UNION ALL SELECT 'order_items',          COUNT(*) FROM stg.order_items
    UNION ALL SELECT 'order_payments',       COUNT(*) FROM stg.order_payments
    UNION ALL SELECT 'order_reviews',        COUNT(*) FROM stg.order_reviews
    UNION ALL SELECT 'orders',               COUNT(*) FROM stg.orders
    UNION ALL SELECT 'products',             COUNT(*) FROM stg.products
    UNION ALL SELECT 'sellers',              COUNT(*) FROM stg.sellers
    UNION ALL SELECT 'category_translation', COUNT(*) FROM stg.category_translation
), expected AS (
    SELECT * FROM (VALUES
        ('customers',              99441),
        ('geolocation',          1000163),
        ('order_items',           112650),
        ('order_payments',        103886),
        ('order_reviews',          99224),
        ('orders',                 99441),
        ('products',               32951),
        ('sellers',                 3095),
        ('category_translation',      71)
    ) v(tbl, expected_rows)
)
SELECT e.tbl, e.expected_rows, l.loaded_rows,
       CASE WHEN e.expected_rows = l.loaded_rows THEN 'MATCH' ELSE 'CHECK' END AS result
FROM expected e
LEFT JOIN loaded l ON l.tbl = e.tbl
ORDER BY e.tbl;
