/* =====================================================================
   Project 1 - Week 1, Day 3: Window functions, part 1
   ROW_NUMBER, RANK, DENSE_RANK, and PARTITION BY

   Run each block on its own: highlight it in SSMS and press F5.

   Note: stg tables hold text, so numbers are converted with
   TRY_CAST(NULLIF(col, '') AS ...). NULLIF turns blanks into NULL first,
   because TRY_CAST('' AS INT) quietly returns 0, which would hide a
   missing weight behind a fake zero.
   ===================================================================== */
USE olist_dq;
GO

/* ---------------------------------------------------------------------
   1. The three ranking functions side by side
   Rank categories by how many products they have.
   Look for ties: rows with the same product_count.
     ROW_NUMBER  always 1,2,3,4...       ties get different numbers
     RANK        1,2,2,4...              ties share, then it skips
     DENSE_RANK  1,2,2,3...              ties share, no gap
   --------------------------------------------------------------------- */
WITH cat AS (
    SELECT COALESCE(t.product_category_name_english, '(missing)') AS category,
           COUNT(*) AS product_count
    FROM stg.products p
    LEFT JOIN stg.category_translation t
           ON t.product_category_name = p.product_category_name
    GROUP BY COALESCE(t.product_category_name_english, '(missing)')
)
SELECT category,
       product_count,
       ROW_NUMBER() OVER (ORDER BY product_count DESC) AS row_num,
       RANK()       OVER (ORDER BY product_count DESC) AS rnk,
       DENSE_RANK() OVER (ORDER BY product_count DESC) AS dense_rnk
FROM cat
ORDER BY product_count DESC;
-- Look at: where is '(missing)' in the list? That is your first data
-- quality finding: products with no usable category.


/* ---------------------------------------------------------------------
   2. PARTITION BY: restart the numbering for each group
   The 3 heaviest products in every category.
   PARTITION BY = "do this separately per category" (like GROUP BY,
   but every row stays in the result).
   --------------------------------------------------------------------- */
WITH ranked AS (
    SELECT p.product_id,
           p.product_category_name,
           TRY_CAST(NULLIF(p.product_weight_g, '') AS INT) AS weight_g,
           ROW_NUMBER() OVER (
               PARTITION BY p.product_category_name
               ORDER BY TRY_CAST(NULLIF(p.product_weight_g, '') AS INT) DESC
           ) AS rn
    FROM stg.products p
)
SELECT product_category_name, product_id, weight_g, rn
FROM ranked
WHERE rn <= 3
ORDER BY product_category_name, rn;
-- Why the CTE? You cannot use a window function in WHERE directly,
-- so you compute rn first, then filter on it outside.

-- YOUR TURN 2a: change it to the 3 LIGHTEST products per category.
-- YOUR TURN 2b: do any categories have products with weight 0?
--               Is 0 grams a believable weight? (data quality rule!)


/* ---------------------------------------------------------------------
   3. Suspect duplicates: the classic MDM use of ROW_NUMBER
   Different product_id, but identical attributes.
   Number the rows inside each group of identical attributes.
   Any rn > 1 is a possible duplicate of the rn = 1 row.
   --------------------------------------------------------------------- */
WITH grouped AS (
    SELECT product_id,
           product_category_name,
           product_weight_g, product_length_cm, product_height_cm, product_width_cm,
           product_name_lenght, product_description_lenght, product_photos_qty,
           ROW_NUMBER() OVER (
               PARTITION BY product_category_name,
                            product_weight_g, product_length_cm,
                            product_height_cm, product_width_cm,
                            product_name_lenght, product_description_lenght,
                            product_photos_qty
               ORDER BY product_id
           ) AS rn,
           COUNT(*) OVER (
               PARTITION BY product_category_name,
                            product_weight_g, product_length_cm,
                            product_height_cm, product_width_cm,
                            product_name_lenght, product_description_lenght,
                            product_photos_qty
           ) AS group_size
    FROM stg.products
)
SELECT *
FROM grouped
WHERE group_size > 1
ORDER BY group_size DESC, product_category_name, product_weight_g, rn;
-- COUNT(*) OVER (PARTITION BY ...) = how many rows share this group,
-- shown on every row. A window function, not a GROUP BY.

-- YOUR TURN 3: how many suspect duplicate groups are there in total?
-- Hint: count rows where rn = 1 AND group_size > 1.