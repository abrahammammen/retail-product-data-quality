
select * from stg.products
-- Rule 1: Completeness check on products
-- For the whole products table, show in ONE row:
--   total products,
--   how many have no category,
--   how many have no weight,
--   how many have no photos (product_photos_qty missing)
-- Each "missing" count is its own column.

select
count (product_id) total_products, 
SUM(Case When product_category_name is null then 1 else 0 END) as missing_categories,
SUM(CASE WHen product_weight_g is null then 1 else 0 END) AS missing_weight,
SUM(CASE when product_photos_qty is null then 1 else 0 end ) as missing_photos
from stg.products 

-- Rule 1b: Are the gaps the same products?
-- Add one more column to Rule 1:
--   how many products are missing BOTH category AND photos.
-- If it's 610, the two problems are really one problem.

select
count (product_id) total_products, 
SUM(Case When product_category_name is null then 1 else 0 END) as missing_categories,
SUM(CASE WHen product_weight_g is null then 1 else 0 END) AS missing_weight,
SUM(CASE when product_photos_qty is null then 1 else 0 end ) as missing_photos,
SUM(CASE WHEN product_category_name is null  and product_photos_qty is null then 1 else 0 end) as missingboth
from stg.products 


-- Rule 2: Validity check on product weight
-- In ONE row, show:
--   total products,
--   how many weigh exactly 0 g,
--   how many weigh exactly 30,000 g,
--   how many weigh over 30,000 g.
-- Remember: product_weight_g is text.

select 
count (product_id) total_products, 
Sum (Case When Try_cast(product_weight_g as Decimal(10,2))=0 then 1 else 0 end) as  zerogproducts,
Sum (Case When Try_cast(product_weight_g as Decimal(10,2))=30000 then 1 else 0 end) as products30k,
Sum (Case When Try_cast(product_weight_g as Decimal(10,2))>30000 then 1 else 0 end) as productsgt30k
from stg.products 

-- Rule 3: Consistency check on product categories
-- Which product categories have NO matching English translation?
-- Show each untranslated category and how many products are in it.
-- Ignore products with no category at all (Rule 1 already covers those).
-- Tables: products + category_translation

select top 10 * from stg.products 
select top 10 * from stg.category_translation  

select count (*) from stg.products 
select count (*) from stg.category_translation  

select 
p.product_category_name,
count(*) as product_count
from 
stg.products as p 
left join stg.category_translation as ct
on p.product_category_name =ct.product_category_name
where p.product_category_name is not null 
and ct.product_category_name is null 
group by p.product_category_name


-- Rule 4: Uniqueness check on products
-- Is product_id really unique in the products table?
-- In ONE row, show:
--   total rows,
--   number of distinct product_ids,
--   number of duplicate rows (the difference between the two).

select top 10 * from stg.products 


select
count(*) as total_rows,
count(distinct product_id) as distinctproducts,
count(*) - count(distinct product_id) as dups
 from stg.products 

