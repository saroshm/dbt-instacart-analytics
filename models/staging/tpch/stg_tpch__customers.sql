with source as (
    select * from {{ source('tpch', 'customer') }}
),

renamed as (
    select
        c_custkey                     as customer_id,
        c_nationkey                   as nation_id,
        c_name::varchar               as customer_name,
        c_address::varchar            as address,
        c_phone::varchar              as phone,
        c_mktsegment::varchar         as market_segment,
        c_acctbal::number(18,2)       as account_balance
    from source
)

select * from renamed