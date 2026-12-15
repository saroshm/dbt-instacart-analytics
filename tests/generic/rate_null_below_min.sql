{% test rate_null_below_min(model, column_name, count_column, min_count) %}

select * 
from {{ model }} 
where ({{column_name}} is not null and coalesce({{count_column}},0) < {{min_count}})
or ({{column_name}} is  null and coalesce({{count_column}}, 0) >= {{min_count}})

{% endtest %}
