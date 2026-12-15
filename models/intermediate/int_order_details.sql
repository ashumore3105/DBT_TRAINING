
WITH orders AS (

    SELECT *
    FROM {{ ref('stg_orders') }}

),

order_items AS (

    SELECT *
    FROM {{ ref('stg_order_items') }}

),

products AS (

    SELECT *
    FROM {{ ref('stg_products') }}

),

customers AS (

    SELECT *
    FROM {{ ref('stg_customers') }}

),

order_details AS (

    SELECT
        -- Order information
        o.order_id,
        o.order_date,
        o.status,

        -- Customer information
        c.customer_id,
        CONCAT(
            c.first_name,
            ' ',
            c.last_name
        ) AS customer_name,
        c.email,

        -- Order item information
        oi.order_item_id,
        oi.product_id,
        p.product_name,
        p.category AS product_category,

        -- Pricing information
        oi.quantity,
        oi.item_price,

        -- Line-level order amount
        (oi.quantity * oi.item_price) AS order_amount

    FROM orders o

    INNER JOIN order_items oi
        ON o.order_id = oi.order_id

    INNER JOIN products p
        ON oi.product_id = p.product_id

    INNER JOIN customers c
        ON o.customer_id = c.customer_id

)

SELECT *
FROM order_details
