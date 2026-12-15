with 
lines as (
    select * from 
     {{ ref('int_order_products_users') }} 
),

orders as (
    select * from 
     {{ ref('fct_orders') }} 
),

final as (
select 
    lines.order_id,
    lines.product_id,
    lines.add_to_cart_order,
    lines.reordered,
    lines.user_id,
    lines.order_number,
    lines.eval_set,
    lines.is_first_order,
    lines.basket_size, 
    orders.order_date 
from lines
left join orders 
on lines.order_id = orders.order_id
)

select * from final



