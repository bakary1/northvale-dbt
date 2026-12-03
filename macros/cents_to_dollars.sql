{#
Converts an integer amount in cents to dollars formatted with 2 decimal places.

Example:
{{ cents_to_dollars('price_cents') }} -> converts price_cents column to dollars with 2 decimals
{{ cents_to_dollars('price_cents', decimals=4) }} -> converts to dollars with 4 decimals
#}

{% macro cents_to_dollars(column_name, decimals=2) %}
    cast({{ column_name }} / 100.0 as decimal(16, {{decimal}}))
{% endmacro %}