with orders as (
    select * from 
     {{ ref('stg_tpch__orders') }} 
),

orders_by_day as (
    select
    order_date,
    count(order_id) as total_orders,
    sum(total_price) as total_order_value
    from orders
    group by order_date

)

select * from orders_by_day