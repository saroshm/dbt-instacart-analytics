
{{ config(materialized='incremental', unique_key='order_id') }}

with orders as (
    select * from 
     {{ ref('stg_tpch__orders') }} 
),

incremental_load as (
    select *
    from orders
    where order_date <=  '{{ var('cutoff_date', '9999-12-31') }}'
    {% if is_incremental() %}
      and order_date > (select max(order_date) from {{ this }})
    {% endif %}
)

select * from incremental_load