-- Warm-up 1: Late deliveries by state
-- For delivered orders, how many arrived AFTER the estimated
-- delivery date, per customer state? Show the state, total
-- delivered orders, late orders, and sort by late orders, biggest first.
-- Columns: order_delivered_customer_date, order_estimated_delivery_date



select top 10 * from stg.orders
select top 10 * from stg.customers


select 
c.customer_state,
COUNT(*) as delivered_orders ,
SUM(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date Then 1 else 0 END) as delayed_orders,
100.0 * SUM(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date Then 1 else 0 END) /count(*) as late_pct
from stg.orders as o 
inner join stg.customers c 
on o.customer_id =c.customer_id
where order_status = 'delivered'
group by c.customer_state
order by late_pct desc






-- Warm-up 2: Do late deliveries get worse reviews?
-- For delivered orders, show each review score (1 to 5), how many
-- reviews have that score, and what % of them were late deliveries.
-- Sort by review score.
-- Tables: orders + order_reviews (review_score)

select top 10 * from stg.orders 
select top 10 * from stg.order_reviews

select 
review_score,
count (*) oreder_reviews,
SUM(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 ELSE 0 END) as delayed_orders ,
100.0 * SUM(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 ELSE 0 END) / count (*) as late_pt
from 
stg.orders as o 
inner join stg.order_reviews  as ore
on o.order_id = ore.order_id
where o.order_status = 'delivered'
group by review_score 
order by review_score


-- Warm-up 3: Busiest month
-- For delivered orders, count how many were purchased in each
-- year-month (like 2017-11). Show the month and the order count,
-- and keep only months with more than 5,000 orders.
-- Sort by order count, biggest first.

select
LEFT(order_purchase_timestamp,7) AS Order_purchased,
count (*) as orders
from stg.orders 
where order_status ='delivered'
group by LEFT(order_purchase_timestamp,7)
Having count(*) > 5000
order by orders desc