with source as (
    select * from {{ source('tpch', 'region') }}
),

renamed as (
    select
R_REGIONKEY                  as region_id,
R_NAME::varchar              as region_name
    from source
)

select * from renamed

