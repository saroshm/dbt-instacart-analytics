with source as (
    select * from {{ source('instacart', 'departments') }}
),

renamed as (
    select
        department_id::integer   as department_id,
        department::varchar      as department_name
    from source
)

select * from renamed