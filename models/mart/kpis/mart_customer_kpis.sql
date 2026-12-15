
WITH customers AS (

    SELECT *
    FROM {{ ref('dim_customers') }}

),

orders AS (

    SELECT *
    FROM {{ ref('fct_orders') }}

),

customer_metrics AS (

    SELECT
        customer_key,

        COUNT(DISTINCT CASE
            WHEN status = 'completed'
            THEN order_id
        END) AS total_orders,

        SUM(CASE
            WHEN status = 'completed'
            THEN order_amount
            ELSE 0
        END) AS lifetime_revenue

    FROM orders

    GROUP BY customer_key

),

final AS (

    SELECT

        c.customer_key,
        c.customer_id,
        c.customer_name,
        c.email,
        c.city,
        c.state,

        COALESCE(m.total_orders, 0) AS total_orders,

        CASE
            WHEN COALESCE(m.total_orders, 0) > 0
            THEN 1 ELSE 0
        END AS is_active_customer,

        CASE
            WHEN COALESCE(m.total_orders, 0) > 1
            THEN 1 ELSE 0
        END AS is_repeat_customer,

        COALESCE(m.lifetime_revenue, 0)
            AS customer_lifetime_value

    FROM customers c

    LEFT JOIN customer_metrics m
        ON c.customer_key = m.customer_key

)

SELECT
    *,

    COUNT(*) OVER () AS total_customers,

    SUM(is_active_customer) OVER ()
        AS active_customers,

    SUM(is_repeat_customer) OVER ()
        AS repeat_customers

FROM final
