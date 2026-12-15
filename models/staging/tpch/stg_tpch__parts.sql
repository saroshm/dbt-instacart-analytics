with source as (
    select * from {{ source('tpch', 'part') }}
),

renamed as (
    select
P_PARTKEY                       as part_id,
P_NAME::varchar                 as part_name,
P_MFGR::varchar                 as part_manufacturer,
P_BRAND::varchar                as part_brand,
P_TYPE::varchar                 as part_type,
P_SIZE::integer                 as part_size,
P_CONTAINER::varchar            as part_container,
P_RETAILPRICE::number(18,2)    as part_retail_price
    from source
)

select * from renamed

