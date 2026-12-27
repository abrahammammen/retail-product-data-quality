-- Test 1: Big customer states
-- Which states have more than 2,000 customers?
-- Count real people (not orders). Show the state and the
-- number of customers, biggest first.

select top 20 * from stg.customers

select 
customer_state,
count(distinct customer_unique_id) as customers_per_state
from stg.customers
group by customer_state
having count(distinct customer_unique_id) >2000
order by customers_per_state desc 


-- Test 2: Orders with nothing in them
-- How many orders have no items at all in order_items?
-- Break that number down by order status, biggest first.

select count(*) from stg.order_items
select count(*) from stg.orders

select top 20 * from stg.order_items
select top 20 * from stg.orders


select 
O.order_status,
COUNT(*) as orders_per_stat
from stg.orders as o  
left join stg.order_items as oi with (Nolock) 
on o.order_id = oi.order_id
where oi.order_id is null
group by order_status
order by orders_per_stat desc

-- Test 3: Top categories by revenue
-- Which 5 product categories brought in the most revenue?
-- Revenue = the sum of item prices. Show the category name
-- in ENGLISH and the revenue, biggest first.

select top 20 * from stg.category_translation
select top 20 * from stg.products
select top 20 * from stg.order_items


select top 5 
ct.product_category_name_english,
SUM(TRY_CAST(OI.PRICE AS decimal (10,2))) as tspp
from 
stg.order_items as oi 
inner join stg.products as p 
on p.product_id = oi.product_id
inner join stg.category_translation as ct
on ct.product_category_name =p.product_category_name
group by ct.product_category_name_english
order by tspp desc


-- Test 4: Repeat buyers
-- How many real customers placed more than one order?
-- Return a single number.

select top 20 * from stg.customers
select top 20 * from stg.orders

select count (*) from stg.customers
select count(*) from stg.orders

;with cust_gt1_order as (
select 
customer_unique_id, 
COUNT (*) as no_orders_per_cus
from 
stg.customers  as c 
inner join stg.orders  as o 
on c.customer_id = o.customer_id
group by customer_unique_id 
having COUNT (*)  > 1
)

select 
count (distinct customer_unique_id) 
from 
cust_gt1_order



-- Test 5: Top seller in each state
-- For each seller state, find the one seller with the most
-- revenue (sum of item prices). Show the state, seller ID and
-- revenue. Exactly one seller per state. Sort by revenue,
-- biggest first.

select top 10 * from stg.sellers
select top 10 * from stg.order_items

select count (*) from stg.sellers
select count (*) from stg.order_items

;with seller_revenue as (
select 
s.seller_state,
s.seller_id,
SUM(TRY_CAST(oi.price as decimal (10,2)) ) as sumprice
from 
stg.order_items as oi 
inner join 
stg.sellers as s 
on s.seller_id =oi.seller_id
group by seller_state ,s.seller_id),

ranked_sellers as (
select 
seller_state,
seller_id,
sumprice,
ROW_NUMBER () OVER(partition by seller_state order by sumprice desc ) as topseller
from seller_revenue 
)
select 
seller_state,
seller_id,
sumprice 
from ranked_sellers 
where topseller =1 
order by sumprice desc 



