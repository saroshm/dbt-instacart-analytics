
with 
lines as (
    select * from 
     {{ ref('int_order_products_users') }} 
),

orders as (
    select * from 
     {{ ref('stg_instacart__orders') }} 
),

user_orders as (
select 
    user_id,
    count(*) as order_count,
    median(case when days_since_prior_order > 0 then days_since_prior_order end) as median_days_between_orders
from orders
where eval_set in ('prior', 'train')
group by 1
),

user_dow_counts as (
    select 
    user_id, 
    order_dow,
    count(*) as dow_counts
    from orders
    where eval_set in ('prior', 'train')
    group by 1,2
),

user_preferred_dow as (
    select 
    user_id,
    order_dow as preferred_order_dow,
    row_number() over (partition by user_id order by dow_counts desc, order_dow asc) as rn
    from user_dow_counts
    qualify rn = 1
),

user_lines as (
select 
    user_id,
    count(*) as scored_line_count,
    {{ rate_with_min('sum(reordered)', 'count(*)', 30) }} as reorder_rate
from lines
where is_first_order = false
group by 1
),

final as (
select 
    user_orders.user_id, 
    user_orders.order_count, 
    user_orders.median_days_between_orders,
    user_preferred_dow.preferred_order_dow,
    case 
        when user_orders.median_days_between_orders is null then null
        when user_orders.median_days_between_orders <= 7 then '1_weekly'
        when user_orders.median_days_between_orders <= 14 then '2_fortnightly'
        when user_orders.median_days_between_orders <= 21 then '3_every_3_weeks'
        when user_orders.median_days_between_orders < 30 then '4_monthly'
        else '5_infrequent' 
    end as order_frequency_segment,
    user_lines.scored_line_count, 
    user_lines.reorder_rate, 
    case 
        when user_lines.reorder_rate is null then null 
        when user_lines.reorder_rate >= 0.70 then true 
        else false 
    end as is_habitual
from user_orders 
left join user_lines
on user_orders.user_id = user_lines.user_id
left join user_preferred_dow
on user_orders.user_id = user_preferred_dow.user_id
)

select * from final 

