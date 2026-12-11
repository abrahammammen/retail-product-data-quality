
----- GROUP BY practice, Dec 11 2026

SELECT TOP 10 * FROM stg.products;

select count(*) from stg.products where product_category_name is null 

select top 20 * from stg.orders 
-- going with order_id : e481f51cbdc54678b7cc49136f2d6af7

select * from stg.order_items where order_id = '00010242fe8c5a6d1ba2dd792cb16214'
select * from stg.products where PRODUCT_id = '4244733e06e7ecb4970a6e2683c13e61'

select top 1 * from stg.order_items
select top 1 * from stg.products


select
oi.order_id, oi.order_item_id, oi.price,
p.product_category_name, p.product_weight_g
from stg.order_items  oi with (nolock)
inner join  stg.products  p with (nolock) 
on oi.product_id =p.product_id
where oi.order_id = '00010242fe8c5a6d1ba2dd792cb16214'

select count (*) from stg.orders where order_status = 'delivered' 

SELECT COUNT(DISTINCT customer_state) AS state_count
FROM stg.customers;


select top 5 
order_id,
product_id,
TRY_CAST(price as decimal(10,2)) price_num	
from stg.order_items order by price_num desc


select top 10 * from STG.products

select 
product_category_name,
count(*) as category_count
from stg.products 
group by product_category_name
order by category_count desc


select order_id,
count(*) as itemsperorder
from stg.order_items
group by order_id
order by itemsperorder desc



select top 10 * from stg.sellers
select top 10 * from stg.order_items

select TOP 10 
seller_id,
count (*) as countofsale_perseller,
SUM(TRY_CAST(price as decimal(10,2))) AS SUMOFSALE
from stg.order_items
group by seller_id 
order by SUMOFSALE desc 

SELECT * FROM stg.order_payments


SELECT payment_type ,
COUNT (*) AS totalpayment_pertype,
AVG(TRY_CAST(payment_value AS decimal (10,2))) as avg_payment_amount
FROM STG.order_payments
group by payment_type
order by avg_payment_amount desc


select top 10 * from stg.orders

select 
order_status,
count(*) as total_orders
from stg.orders
where order_purchase_timestamp >= '2018-01-01' 
and order_purchase_timestamp <= '2019-01-01' 
group by order_status 
order by total_orders desc



select 
product_category_name,
count(*) as products_by_category
 from stg.products
 group by product_category_name 
 having  count(*) >1000
 order by products_by_category desc