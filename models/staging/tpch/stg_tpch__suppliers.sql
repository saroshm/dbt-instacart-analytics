with source as (
    select * from {{ source('tpch', 'supplier') }}
),

renamed as (
    select
S_SUPPKEY               as supplier_id,
S_NAME::varchar         as supplier_name,
S_ADDRESS::varchar      as supplier_address,
S_NATIONKEY             as nation_id,
S_PHONE::varchar         as supplier_phone,
S_ACCTBAL::number(18,2) as supplier_account_balance
    from source
)

select * from renamed

