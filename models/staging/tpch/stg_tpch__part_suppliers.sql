with source as (
    select * from {{ source('tpch', 'partsupp') }}
),

renamed as (
    select
PS_PARTKEY                      as part_id,
PS_SUPPKEY                      as supplier_id,
PS_AVAILQTY::integer            as available_quantity,
PS_SUPPLYCOST::number(18,2)     as supply_cost

    from source
)

select * from renamed



