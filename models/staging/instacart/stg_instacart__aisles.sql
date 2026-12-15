with source as (
    select * from {{ source('instacart', 'aisles') }}
),

renamed as (
    select
        aisle_id::integer   as aisle_id,
        aisle::varchar      as aisle_name
    from source
)

select * from renamed