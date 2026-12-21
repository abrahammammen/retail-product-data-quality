select 
order_status,
count(*) as ordersbystatus
from stg.orders
group by order_status 
order by ordersbystatus desc

-----------q2-----------

select  count(*) from stg.products 
select  count(*) from stg.order_items 


select  top 3 *  from stg.products 
select  top 3 *  from stg.order_items 

select count(*) as products_never_sold
from 
stg.products as p 
left join 
stg.order_items oi
on p.product_id = oi.product_id
where oi.product_id IS NULL


------------q3 ----------------
--What's the average number of items per order?

select top 20 * from stg.order_items

;with Items_per_order as (
select 
order_id ,
count(*) AS items_perorder
from 
stg.order_items as oi 
group by order_id )

select 
AVG(TRY_CAST(items_perorder as decimal (10,2)))
from Items_per_order

-----q4--

;WITH ten_payments AS (
    SELECT TOP 50
        order_id,
        payment_type,
        TRY_CAST(payment_value AS DECIMAL(10,2)) AS payment_value
    FROM stg.order_payments
)
SELECT 
order_id,
payment_type,
payment_value,
rank() over(partition by payment_type order by payment_value desc) as value_rank
FROM ten_payments
ORDER BY payment_type, value_rank;

--------
--Practice 1 & 2 :
--Take 20 products from stg.products and rank them by weight, heaviest first.

;with heaviestproducts as (
select top 20 
product_id,
product_category_name,
cast(product_weight_g as decimal (10,2)) as product_weight_g
from stg.products
)
select 
product_id,
product_category_name,
product_weight_g,
Rank() over(Partition by product_category_name order by product_weight_g desc) as weight_rank
from heaviestproducts
order by product_category_name , weight_rank

--Practice 3 : 
--Interview question: "For each payment type, show the single 
--largest payment: the payment type, the order ID and the amount."

select * from stg.order_payments

;with paymentinfoperorder as (
select order_id,
payment_type,
TRY_CAST(payment_value as decimal (10,2)) as payment_value,
RANK() OVER(partition by payment_type ORDER BY TRY_CAST(payment_value AS DECIMAL(10,2)) DESC)as largestpayment
from stg.order_payments
)

select 
order_id,
payment_type,
payment_value,
largestpayment
from paymentinfoperorder
where largestpayment = 1
order by payment_value desc


-- Practice 4: One payment per type
-- For each payment type, show exactly one row: the largest payment,
-- with its order ID and amount. If there's a tie, keep just one.

select * from stg.order_payments


;with paymentpertype as (
select
order_id,
payment_type,
try_cast(payment_value as decimal (10,2)) as payment_value,
ROW_NUMBER() over (partition by payment_type ORDER BY TRY_CAST(payment_value AS DECIMAL(10,2)) DESC)as largestpayment
from stg.order_payments
)
select 
order_id,
payment_type,
payment_value,
largestpayment
from paymentpertype
where largestpayment = 1
order by payment_value desc


-- Practice 5: Fixed tiebreaker
-- Same as Practice 4, but if two payments tie, always keep the one
-- with the smallest order ID, so the result is the same every run.



;with paymentpertype as (
select
order_id,
payment_type,
try_cast(payment_value as decimal (10,2)) as payment_value,
ROW_NUMBER() over (partition by payment_type ORDER BY TRY_CAST(payment_value AS DECIMAL(10,2)) desc , order_id asc)as largestpayment
from stg.order_payments
)
select 
order_id,
payment_type,
payment_value,
largestpayment
from paymentpertype
where largestpayment = 1
order by payment_value desc


-- Practice 6: Top 3 payments per type
-- For each payment type, show the 3 largest payments
-- (payment type, order ID, amount, and its position 1-3).
-- Ties: smallest order ID wins. Sort the result so each type's
-- top 3 sit together, biggest first.


;with paymentpertype as (
select 
payment_type, 
order_id,
try_cast(payment_value as decimal (10,2)) as payment_value,
ROW_NUMBER() over( partition by payment_type ORDER BY TRY_CAST(payment_value AS DECIMAL(10,2)) desc, order_id asc ) as largestpayments
from stg.order_payments
)
select 
order_id,
payment_type, 
payment_value,
largestpayments 
from paymentpertype
where largestpayments <=3 
order by payment_type, largestpayments
