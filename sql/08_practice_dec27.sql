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