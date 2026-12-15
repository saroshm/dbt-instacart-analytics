{% macro rate_with_min(numerator,denominator,min_count) %}
    case when {{denominator}} >= {{min_count}} then ({{ numerator }} / {{ denominator }}) else null end
{% endmacro %}

