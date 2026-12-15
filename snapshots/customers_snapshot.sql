
{% snapshot customers_snapshot %}

{{
    config(
        target_schema='SNAPSHOTS',
        unique_key='customer_id',
        strategy='check',
        check_cols=['city', 'state', 'email']
    )
}}

SELECT
    customer_id,
    city,
    state,
    email
FROM {{ ref('stg_customers') }}

{% endsnapshot %}
