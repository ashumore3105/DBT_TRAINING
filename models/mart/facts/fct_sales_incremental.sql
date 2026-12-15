
{{ config(
    materialized='incremental',
    incremental_strategy='merge',
    unique_key='sales_key'
) }}

SELECT
    sales_key,
    order_item_id,
    order_id,
    customer_key,
    product_key,
    date_key,
    order_date,
    status,
    quantity,
    item_price,
    sales_amount
FROM {{ ref('fct_sales') }}

{% if is_incremental() %}

WHERE order_date >= (
    SELECT COALESCE(
        MAX(order_date),
        '1900-01-01'::DATE
    )
    FROM {{ this }}
)

{% endif %}
