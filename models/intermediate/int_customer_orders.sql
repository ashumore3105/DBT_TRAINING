
WITH order_details AS (

    SELECT *
    FROM {{ ref('int_order_details') }}

),

completed_orders AS (

    SELECT *
    FROM order_details
    WHERE status = 'completed'

),

customer_orders AS (

    SELECT

        customer_id,

        customer_name,

        COUNT(DISTINCT order_id) AS total_orders,

        SUM(order_amount) AS total_spent,

        ROUND(
            SUM(order_amount) /
            NULLIF(COUNT(DISTINCT order_id), 0),
            2
        ) AS avg_order_value

    FROM completed_orders

    GROUP BY
        customer_id,
        customer_name

)

SELECT *
FROM customer_orders
