
WITH orders AS (

    SELECT *
    FROM {{ ref('stg_orders') }}

),

order_details AS (

    SELECT
        order_id,
        SUM(order_amount) AS order_amount,
        SUM(quantity) AS total_items

    FROM {{ ref('int_order_details') }}

    GROUP BY order_id

),

payments AS (

    SELECT
        order_id,
        SUM(amount) AS payment_amount

    FROM {{ ref('stg_payments') }}

    GROUP BY order_id

),

customers AS (

    SELECT *
    FROM {{ ref('dim_customers') }}

),

dates AS (

    SELECT *
    FROM {{ ref('dim_date') }}

),

final AS (

    SELECT
        o.order_id,

        c.customer_key,

        d.date_key,

        o.order_date,

        o.status,

        COALESCE(od.order_amount, 0) AS order_amount,

        COALESCE(od.total_items, 0) AS total_items,

        COALESCE(p.payment_amount, 0) AS payment_amount

    FROM orders o

    LEFT JOIN order_details od
        ON o.order_id = od.order_id

    LEFT JOIN payments p
        ON o.order_id = p.order_id

    LEFT JOIN customers c
        ON o.customer_id = c.customer_id

    LEFT JOIN dates d
        ON o.order_date = d.full_date

)

SELECT *
FROM final
