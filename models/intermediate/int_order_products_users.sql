
with order_products_prior as (
    select * from 
     {{ ref('stg_instacart__order_products__prior') }} 
),

order_products_train as (
    select * from 
     {{ ref('stg_instacart__order_products__train') }} 
),

orders as (
    select * from 
     {{ ref('stg_instacart__orders') }} 
),

order_products_combined as (
select 
    order_id,
    product_id,
    add_to_cart_order,
    reordered
from order_products_prior 
union all 
select 
    order_id,
    product_id,
    add_to_cart_order,
    reordered 
from order_products_train
),


order_products_users as (
select 
    lines.*,
    orders.user_id,
    orders.order_number,    
    orders.eval_set
from order_products_combined lines
left join orders 
on lines.order_id = orders.order_id
),

order_products_users_final as (
select 
    *,
    order_number = 1 as is_first_order,
    max(add_to_cart_order) over (partition by order_id) as basket_size 
from order_products_users
)

select * from order_products_users_final