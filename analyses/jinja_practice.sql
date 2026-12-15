--practise 1
{% set min_lines = 100 %}
{% set only_habitual = true %}


select count(*) 
from {{ ref('dim_products') }}
where order_line_count >= {{ min_lines }}
{% if only_habitual %}
and segment = 'habitual' 
{% endif %}

--practise 2
{% set thresholds = [30, 100,500] %}

select
    {% for a in thresholds %}
    count_if(order_line_count >= {{ a }}) as products_min_{{ a }}
    {% if not loop.last %},{% endif %}
    {% endfor %}
from  {{ ref('dim_products') }}


--practise 3
{% set days = [0, 1,2,3,4,5,6] %}

select
    {% for a in days %}
    count_if(order_dow = {{ a }}) as orders_dow_{{ a }}
    {% if not loop.last %},{% endif %}
    {% endfor %}
from  {{ ref('fct_orders') }}

select {{ rate_with_min('sum(reordered)', 'count(*)', 30) }} as reorder_rate
from {{ ref('fct_order_products') }}
where not is_first_order