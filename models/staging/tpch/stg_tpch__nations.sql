with source as (
    select * from {{ source('tpch', 'nation') }}
),

renamed as (
    select
N_NATIONKEY                 as nation_id,
N_NAME::varchar             as nation_name, 
N_REGIONKEY                 as region_id
    from source
)

select * from renamed

