with source as (
    select * from {{ source('tpch', 'lineitem') }}
),

renamed as (
    select
        L_ORDERKEY                              as order_id,
        L_PARTKEY                               as part_id,
        L_SUPPKEY                               as supplier_id,
        L_LINENUMBER                            as line_number,
        L_QUANTITY::integer                     as quantity,
        L_EXTENDEDPRICE::number(18,2)           as extended_price,
        L_DISCOUNT::number(18,2)                as discount,
        L_TAX::number(18,2)                     as tax,
        L_RETURNFLAG::varchar                   as return_flag,
        L_LINESTATUS::varchar                   as line_status,
        L_SHIPDATE::date                        as ship_date,
        L_COMMITDATE::date                      as commit_date,
        L_RECEIPTDATE::date                     as receipt_date,
        L_SHIPINSTRUCT::varchar                 as ship_instruction,
        L_SHIPMODE::varchar                     as ship_mode
    from source
)

select * from renamed


