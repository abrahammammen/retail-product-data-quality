---CTE

select count(*)from stg.customers
select count(*) from stg.orders

select top 10 * from stg.customers;
select top 10 * from stg.orders;

WITH orders_per_person as (
select 
customer_unique_id,
count (*) as order_count
from stg.customers  as c 
inner join stg.orders as o 
on c.customer_id=o.customer_id
group by customer_unique_id
)
select 
order_count,
count (*) as oreders_per_person
from orders_per_person
group by order_count



--------------12/15/
select top 10 * from stg.sellers

select top 10 * from stg.order_items;


with seller_sales as (
select
seller_id ,
sum(try_cast(price as decimal(10,2))) as totalsales
from stg.order_items
group by seller_id)

select 
count(*) as sellersover10k
from seller_sales 
where totalsales > 10000;

------------------------SQL Windows function ----------------------------


with seller_sales as (
select
seller_id ,
sum(try_cast(price as decimal(10,2))) as totalsales
from stg.order_items
group by seller_id)

SELECT seller_id,
       totalsales,
       RANK() OVER (ORDER BY totalsales DESC) AS sales_rank
FROM seller_sales
ORDER BY sales_rank;

---- P1 practice -- 
select  
product_id,
TRY_CAST (product_weight_g as decimal (10,2)),
RANK()OVER (order by TRY_CAST (product_weight_g as decimal (10,2)) desc) as weight_rank
from stg.products

---P2 practice----
select  top 10 
product_id,
TRY_CAST (product_weight_g as decimal (10,2)),
RANK()OVER (order by TRY_CAST (product_weight_g as decimal (10,2)) desc) as weight_rank
from stg.products
ORDER BY product_id;

---P2 mod practice----
select  top 10 
product_id,
TRY_CAST (product_weight_g as decimal (10,2)),
RANK()OVER (order by TRY_CAST (product_weight_g as decimal (10,2)) desc) as weight_rank
from stg.products
ORDER BY weight_rank;