
WITH order_details AS (

    SELECT *
    FROM {{ ref('int_order_details') }}

),

customers AS (

    SELECT *
    FROM {{ ref('dim_customers') }}

),

products AS (

    SELECT *
    FROM {{ ref('dim_products') }}

),

dates AS (

    SELECT *
    FROM {{ ref('dim_date') }}

),

final AS (

    SELECT
        HASH(od.order_item_id) AS sales_key,

        od.order_item_id,

        od.order_id,

        c.customer_key,

        p.product_key,

        d.date_key,

        od.order_date,

        od.status,

        od.quantity,

        od.item_price,

        od.order_amount AS sales_amount

    FROM order_details od

    LEFT JOIN customers c
        ON od.customer_id = c.customer_id

    LEFT JOIN products p
        ON od.product_id = p.product_id

    LEFT JOIN dates d
        ON od.order_date = d.full_date

)

SELECT *
FROM final
