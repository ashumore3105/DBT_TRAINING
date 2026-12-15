
{% macro format_currency(column_name, currency_symbol='$', decimal_places=2) %}

    CONCAT(
        '{{ currency_symbol }}',
        TO_VARCHAR(
            ROUND({{ column_name }}, {{ decimal_places }}),
            'FM999,999,999,999,990.00'
        )
    )

{% endmacro %}
