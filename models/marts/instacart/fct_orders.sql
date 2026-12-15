
with 
orders as (
    select * from 
     {{ ref('stg_instacart__orders') }} 
),

final as (
select 
    order_id, 
    user_id, 
    order_number, 
    order_dow, 
    order_hour_of_day, 
    days_since_prior_order, 
    eval_set,
    dateadd(
        'day',
        sum(coalesce(days_since_prior_order, 0)) over (partition by user_id order by order_number),
        '2017-01-01'::date
    ) as order_date
from orders
where eval_set in ('train','prior')
)

select * from final 