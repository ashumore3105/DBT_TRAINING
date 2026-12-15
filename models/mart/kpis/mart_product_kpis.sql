
WITH sales AS (

    SELECT *
    FROM {{ ref('fct_sales') }}

),

products AS (

    SELECT *
    FROM {{ ref('dim_products') }}

),

product_metrics AS (

    SELECT

        product_key,

        SUM(quantity) AS total_quantity_sold,

        SUM(sales_amount) AS product_revenue,

        COUNT(DISTINCT order_id) AS total_orders

    FROM sales

    WHERE status = 'completed'

    GROUP BY product_key

),

category_metrics AS (

    SELECT

        p.category,

        SUM(s.sales_amount) AS category_revenue

    FROM sales s

    INNER JOIN products p
        ON s.product_key = p.product_key

    WHERE s.status = 'completed'

    GROUP BY p.category

),

ranked_products AS (

    SELECT

        p.product_key,
        p.product_id,
        p.product_name,
        p.category,
        p.price,

        COALESCE(m.total_quantity_sold, 0)
            AS total_quantity_sold,

        COALESCE(m.product_revenue, 0)
            AS product_revenue,

        COALESCE(m.total_orders, 0)
            AS total_orders,

        COALESCE(c.category_revenue, 0)
            AS category_revenue,

        RANK() OVER (
            ORDER BY COALESCE(m.total_quantity_sold, 0) DESC
        ) AS best_selling_rank

    FROM products p

    LEFT JOIN product_metrics m
        ON p.product_key = m.product_key

    LEFT JOIN category_metrics c
        ON p.category = c.category

)

SELECT *
FROM ranked_products
