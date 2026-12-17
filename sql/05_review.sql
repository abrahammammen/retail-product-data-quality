SELECT o.order_id, r.review_score
FROM stg.orders o
LEFT JOIN stg.order_reviews r ON o.order_id = r.order_id;

select top 10 * from stg.orders
select top 10 * from stg.order_payments where order_id IS NULL

----------------------- q4 
select top 10  * from stg.order_payments

;WITH Order_payments as 
(
select  
op.order_id ,
count(*) as numberofpayments
from stg.order_payments as op 
group by order_id
)
select count(*) as ordershavingmorethan1
from Order_payments
where numberofpayments >1

------Review 3: GROUP BY, including multiple columns----

select top 10 * from stg.order_payments 

---- Single column group by 
select 
payment_type,
count (*) as payment_rows
from 
stg.order_payments 
group by payment_type
order by payment_rows desc 

---- multi column group by 

select
payment_type,
payment_installments,
count (*) as payment_rows
from 
stg.order_payments 
group by payment_type,payment_installments
order by payment_rows desc
