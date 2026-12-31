-- Practice UNION 1: Two counts, one table
-- Show 2 rows with 2 columns: a label and a number.
--   Row 1: 'Total orders'    and how many rows are in stg.orders
--   Row 2: 'Total customers' and how many rows are in stg.customers

select top 10 * from stg.orders 
select top 10 * from stg.customers

select 
'total orders' as metric,
count(order_id) as row_count
from stg.orders

UNION ALL

select 
'Real customers' as metric,
count (distinct customer_unique_id) as total_realcustomers
from stg.customers



-- Scorecard step 1: Stack the DQ rules into one table
-- One row per rule, 3 columns: rule_type, rule_name, failed_count
--   Completeness | Missing category        | (count)
--   Completeness | Missing weight          | (count)
--   Validity     | Weight is 0 g           | (count)
--   Validity     | Weight exactly 30,000 g | (count)
-- Use UNION ALL between each query. Start with the first 2 rows.


--select top 20 * from stg.products 
Go 
Create View dq.vw_product_scorecard as 
select 
'Completeness' as rule_type,
'Missing Category' as rule_name,
sum(case when product_category_name is NULL then 1 else 0 end ) as failed_count
from stg.products

Union ALL 
select 
'Completeness' as rule_type,
'Missing weight' as rule_name,
sum(case when product_weight_g is NULL then 1 else 0 end ) as failed_count
from stg.products

Union ALL 
select 
'Validity' as rule_type,
'Weight is 0 g' as rule_name,
sum(case when try_cast(product_weight_g as decimal(10,2)) = 0 then 1 else 0 end ) as failed_count
from stg.products

Union ALL 
select 
'Validity' as rule_type,
'Weight exactly 30,000 g' as rule_name,
sum(case when try_cast(product_weight_g as decimal(10,2)) =30000 then 1 else 0 end ) as failed_count
from stg.products


-- Scorecard row 5: Consistency
--   Consistency | Untranslated category | (count of products)
-- Add it with another UNION ALL.

union all 

select 
'Consistency' as rule_type,
'Untranslated category' as rule_name,
count(product_id) as products
from stg.products as p 
left join stg.category_translation as ct
on p.product_category_name =ct.product_category_name
where p.product_category_name is not null 
and ct.product_category_name is null

-- Scorecard row 6: Uniqueness
--   Uniqueness | Duplicate product IDs | (count)
-- Add it with one more UNION ALL.

Union ALL 

select 
'Uniqueness' as rule_type,
'Duplicate product IDs' as rule_name,
Count(*) - count(distinct product_id)
 from stg.products
 go

 ------------------------------
 select * from dq.vw_product_scorecard