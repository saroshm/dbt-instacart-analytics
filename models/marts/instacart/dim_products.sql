
with 
products as (
    select * from 
     {{ ref('stg_instacart__products') }} 
),

departments as (
    select * from 
     {{ ref('stg_instacart__departments') }} 
),

aisles as (
    select * from 
     {{ ref('stg_instacart__aisles') }} 
),

lines as (
    select * from 
     {{ ref('int_order_products_users') }} 
),

line_scores as (
    select
        product_id,
        reordered,
        case when basket_size > 1
             then (add_to_cart_order - 1) / (basket_size - 1)
        end as position_score
    from lines
),

product_lines as (
    select
        product_id,
        count(*) as order_line_count,
        {{ rate_with_min('sum(reordered)', 'count(*)', 100) }} as reorder_rate,
        case when count(position_score) >= 100 then avg(position_score) end as avg_add_to_cart_position
    from line_scores
    group by product_id
),

final as (
select 
    products.product_id, 
    products.product_name, 
    products.aisle_id, 
    products.department_id,
    departments.department_name,
    aisles.aisle_name,
    coalesce(product_lines.order_line_count, 0) as order_line_count,
    product_lines.reorder_rate,
    product_lines.avg_add_to_cart_position,
    case
        when product_lines.reorder_rate is null then null
        when product_lines.reorder_rate >= 0.6 then 'habitual'
        else 'one-off'
    end as segment
from products
left join departments on products.department_id = departments.department_id
left join aisles on products.aisle_id = aisles.aisle_id
left join product_lines on products.product_id = product_lines.product_id
)

select * from final 

