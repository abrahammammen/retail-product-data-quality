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