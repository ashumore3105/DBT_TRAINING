
{% macro generate_surrogate_key(column_list) %}

    MD5(
        CONCAT(
            {% for column in column_list %}
                COALESCE(
                    CAST({{ column }} AS VARCHAR),
                    '_dbt_utils_surrogate_key_null_'
                )
                {% if not loop.last %}
                    , '||',
                {% endif %}
            {% endfor %}
        )
    )

{% endmacro %}
