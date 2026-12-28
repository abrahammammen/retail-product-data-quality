-- Practice 8: Top spender per state
-- For each customer state, find the one customer who spent the
-- most in total (sum of payment values). Show the state, the
-- customer's unique ID and their total spent. Exactly one
-- customer per state. Sort by total spent, biggest first.


select top 10 * from stg.customers
select top 10 * from stg.orders
select top 10 * from stg.order_payments


;with customer_sales_perstate as (select 
c.customer_state as customerstate,
c.customer_unique_id as customerid, 
SUM(TRY_CAST(op.payment_value as decimal(10,2))) as total_spent
from 
stg.orders as o 
inner join stg.customers c 
on c.customer_id = o.customer_id
inner join stg.order_payments as op 
on op.order_id =o.order_id
group by c.customer_state , c.customer_unique_id),

ranked_sellers as (
select 
customerstate,
customerid,
total_spent,
ROW_NUMBER() OVER(partition by customerstate order by total_spent desc ) as salesrank
from customer_sales_perstate
)
select 
customerstate,
customerid,
total_spent
--salesrank
from ranked_sellers
where salesrank =1 
order by total_spent desc 



-- Practice 9: Most expensive item in each order
-- For each order, show the single most expensive item:
-- order ID, product ID and price. Exactly one item per order.
-- Ties: smallest product ID wins. Show only the top 10 orders
-- by that price.

;WITH Ranked_items as (
select 
order_id,
product_id,
TRY_CAST(price as decimal(10,2)) as price,
Row_number() OVER(Partition by order_id order by TRY_CAST(price as decimal(10,2)) desc) as item_rank
from  stg.order_items)
select top 10 
order_id,
product_id,
price
from Ranked_items 
where item_rank =1 
order by price,product_id desc

-- Practice 7: Heaviest product per category
-- For each product category, show the single heaviest product:
-- category, product ID and weight. Exactly one per category;
-- ties: smallest product ID wins. Skip products with no category.
-- Sort by weight, heaviest category winner first.


select * from stg.products



;With category_ranked_by_weight as (select 
product_category_name,
product_id,
TRY_CAST(product_weight_g as decimal (10,2)) as product_weight,
ROW_NUMBER() OVER (partition by product_category_name order by TRY_CAST(product_weight_g as decimal (10,2)) desc, product_id asc) as weightrank
from stg.products
where product_category_name IS NOT NULL)

select 
product_category_name,
product_id,
product_weight
from category_ranked_by_weight
where weightrank =1 
order by product_weight desc, product_id asc


-- Practice 10: Weight classes
-- Show 20 products with their weight and a weight_class label:
--   'heavy'  if over 10,000 g
--   'medium' if over 1,000 g
--   'light'  for everything else
-- Remember: product_weight_g is text.


select top 20 
product_id,
TRY_CAST(product_weight_g AS DECIMAL(10,2)) as productweight,
CASE
When TRY_CAST(product_weight_g AS DECIMAL(10,2)) > 10000 THEN 'heavy'
When TRY_CAST(product_weight_g AS DECIMAL(10,2)) > 1000 THEN 'Medium'
ELSE 'light'
END AS Weight_class
from stg.products 


-- Practice 11: Weight classes across the catalog
-- Count how many products fall in each weight class:
--   'unknown' if the weight is missing
--   'heavy'   over 10,000 g
--   'medium'  over 1,000 g
--   'light'   everything else
-- Show the class and the count, biggest first.


;with product_weight_classes as (
select 
product_id, 
TRY_CAST (product_weight_g AS DECIMAL(10,2)) as productweight,
case 
When  TRY_CAST (product_weight_g AS DECIMAL(10,2)) is NULL THEN 'No Weight'
When TRY_CAST(product_weight_g AS DECIMAL(10,2)) > 10000 THEN 'Heavy'
When TRY_CAST(product_weight_g AS DECIMAL(10,2)) > 1000 THEN 'Medium'
Else 'Light'
end as Weight_class
from stg.products )

select 
Weight_class ,
count (*)  as products_perclass
from product_weight_classes
group by Weight_class
order by products_perclass desc


-- Practice 12: Heavy products per category
-- For each product category, show:
--   total products, how many are Heavy (over 10,000 g),
--   and how many are at exactly 30,000 g.
-- Skip products with no category. Sort by the 30,000 g count, biggest first.

select top 20 * from stg.products

select 
product_category_name ,
count(*) as total_products,
SUM(CASE WHEN TRY_Cast(product_weight_g AS DECIMAL(10,2)) >10000 then 1 else 0 END) as heavy_products,
SUM (CASE WHEN TRY_Cast(product_weight_g AS DECIMAL(10,2)) = 30000 then 1 else 0 END) as exact30kg_products
from stg.products
where product_category_name is not null 
group by product_category_name
order by exact30kg_products desc 