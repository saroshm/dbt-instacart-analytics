
{{ config(materialized='incremental', unique_key=['order_id','product_id']) }}

with order_lines as (
    select * from 
     {{ ref('int_order_products_users') }} 
),

incremental_load as (
    select 
        order_id,
        product_id,
        add_to_cart_order,
        reordered,
        user_id,
        order_number,
        eval_set,
        is_first_order,
        basket_size
    from order_lines
    {% if is_incremental() %}
      where order_id > (select max(order_id) from {{ this }})
    {% endif %}
)

select * from incremental_load