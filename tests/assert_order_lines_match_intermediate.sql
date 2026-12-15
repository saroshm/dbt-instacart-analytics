with int_count as (
select count(*) as int_line_count from {{ref('int_order_products_users')}} ),

fct_count as (
select count(*) as fct_line_count from {{ref('fct_order_products')}}),

final as (
select *,(int_line_count-fct_line_count) as difference 
from int_count a
cross join fct_count b
where int_line_count <> fct_line_count)

select * from final


