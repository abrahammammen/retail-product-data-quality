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