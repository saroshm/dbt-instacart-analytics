with int_count as (
    select count(*) as int_line_count
    from {{ ref('int_order_products_users') }}
),

dept_count as (
    select sum(dept_line_count) as dept_line_total
    from {{ ref('agg_department_reorders') }}
),

final as (
    select *
    from int_count
    cross join dept_count
    where int_line_count <> dept_line_total
)

select * from final