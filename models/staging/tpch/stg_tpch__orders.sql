with source as (
    select * from 
     {{ source('tpch','orders') }} 
),

renamed as (
    select
        o_orderkey                              as order_id,
        o_custkey                               as customer_id,
        o_orderstatus::varchar                  as order_status,
        o_totalprice::number(18,2)              as total_price,
        o_orderdate::date                       as order_date,
        o_orderpriority::varchar                as order_priority,
        o_clerk::varchar                        as clerk_name,
        o_shippriority::integer                 as ship_priority
    from source
)

select * from renamed