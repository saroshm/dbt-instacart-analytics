with order_products as (

    select * from {{ ref('int_order_products_users') }}

),

products as (

    select * from {{ ref('dim_products') }}

),

joined as (

    select
        order_products.order_id,
        order_products.product_id,
        order_products.reordered,
        products.product_name,
        products.department_id,
        products.department_name
    from order_products
    left join products
        on order_products.product_id = products.product_id

),

final as (

    select
        department_id,
        department_name,
        count(*) as dept_line_count,
        sum(reordered) / nullif(count(*), 0) as dept_reorder_rate
    from joined
    group by department_id, department_name

)

select * from final