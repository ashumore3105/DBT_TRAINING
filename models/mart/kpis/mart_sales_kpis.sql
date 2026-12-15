
WITH orders AS (

    SELECT *
    FROM {{ ref('fct_orders') }}

),

dates AS (

    SELECT *
    FROM {{ ref('dim_date') }}

),

monthly_sales AS (

    SELECT

        d.year,
        d.month,
        d.month_name,

        COUNT(DISTINCT o.order_id) AS total_orders,

        SUM(o.order_amount) AS revenue

    FROM orders o

    INNER JOIN dates d
        ON o.date_key = d.date_key

    WHERE o.status = 'completed'

    GROUP BY
        d.year,
        d.month,
        d.month_name

),

final AS (

    SELECT

        year,
        month,
        month_name,

        revenue,

        total_orders,

        ROUND(
            revenue / NULLIF(total_orders, 0),
            2
        ) AS average_order_value

    FROM monthly_sales

)

SELECT *
FROM final
