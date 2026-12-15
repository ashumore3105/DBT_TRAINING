
{{ config(
    materialized='table',
    tags=['data_quality', 'audit']
) }}

WITH null_checks AS (

    SELECT
        'Null Check' AS audit_check,
        'CUSTOMERS' AS table_name,
        COUNT_IF(customer_id IS NULL
              OR email IS NULL
              OR first_name IS NULL
              OR last_name IS NULL) AS failed_records,
        COUNT(*) AS total_records
    FROM {{ source('raw', 'customers') }}

    UNION ALL

    SELECT
        'Null Check',
        'PRODUCTS',
        COUNT_IF(product_id IS NULL
              OR product_name IS NULL
              OR category IS NULL
              OR price IS NULL),
        COUNT(*)
    FROM {{ source('raw', 'products') }}

    UNION ALL

    SELECT
        'Null Check',
        'ORDERS',
        COUNT_IF(order_id IS NULL
              OR customer_id IS NULL
              OR order_date IS NULL
              OR status IS NULL),
        COUNT(*)
    FROM {{ source('raw', 'orders') }}

    UNION ALL

    SELECT
        'Null Check',
        'ORDER_ITEMS',
        COUNT_IF(order_item_id IS NULL
              OR order_id IS NULL
              OR product_id IS NULL
              OR quantity IS NULL
              OR item_price IS NULL),
        COUNT(*)
    FROM {{ source('raw', 'order_items') }}

    UNION ALL

    SELECT
        'Null Check',
        'PAYMENTS',
        COUNT_IF(payment_id IS NULL
              OR order_id IS NULL
              OR amount IS NULL
              OR payment_date IS NULL),
        COUNT(*)
    FROM {{ source('raw', 'payments') }}
),

duplicate_checks AS (

    SELECT
        'Duplicate Check' AS audit_check,
        'CUSTOMERS' AS table_name,
        COUNT(*) AS failed_records,
        (SELECT COUNT(*) FROM {{ source('raw', 'customers') }}) AS total_records
    FROM (
        SELECT customer_id
        FROM {{ source('raw', 'customers') }}
        WHERE customer_id IS NOT NULL
        GROUP BY customer_id
        HAVING COUNT(*) > 1
    )

    UNION ALL

    SELECT
        'Duplicate Check',
        'PRODUCTS',
        COUNT(*),
        (SELECT COUNT(*) FROM {{ source('raw', 'products') }})
    FROM (
        SELECT product_id
        FROM {{ source('raw', 'products') }}
        WHERE product_id IS NOT NULL
        GROUP BY product_id
        HAVING COUNT(*) > 1
    )

    UNION ALL

    SELECT
        'Duplicate Check',
        'ORDERS',
        COUNT(*),
        (SELECT COUNT(*) FROM {{ source('raw', 'orders') }})
    FROM (
        SELECT order_id
        FROM {{ source('raw', 'orders') }}
        WHERE order_id IS NOT NULL
        GROUP BY order_id
        HAVING COUNT(*) > 1
    )

    UNION ALL

    SELECT
        'Duplicate Check',
        'ORDER_ITEMS',
        COUNT(*),
        (SELECT COUNT(*) FROM {{ source('raw', 'order_items') }})
    FROM (
        SELECT order_item_id
        FROM {{ source('raw', 'order_items') }}
        WHERE order_item_id IS NOT NULL
        GROUP BY order_item_id
        HAVING COUNT(*) > 1
    )

    UNION ALL

    SELECT
        'Duplicate Check',
        'PAYMENTS',
        COUNT(*),
        (SELECT COUNT(*) FROM {{ source('raw', 'payments') }})
    FROM (
        SELECT payment_id
        FROM {{ source('raw', 'payments') }}
        WHERE payment_id IS NOT NULL
        GROUP BY payment_id
        HAVING COUNT(*) > 1
    )
),

referential_checks AS (

    SELECT
        'Referential Integrity' AS audit_check,
        'ORDERS -> CUSTOMERS' AS table_name,
        COUNT(*) AS failed_records,
        (SELECT COUNT(*) FROM {{ source('raw', 'orders') }}) AS total_records
    FROM {{ source('raw', 'orders') }} o
    LEFT JOIN {{ source('raw', 'customers') }} c
        ON o.customer_id = c.customer_id
    WHERE o.customer_id IS NOT NULL
      AND c.customer_id IS NULL

    UNION ALL

    SELECT
        'Referential Integrity',
        'ORDER_ITEMS -> ORDERS',
        COUNT(*),
        (SELECT COUNT(*) FROM {{ source('raw', 'order_items') }})
    FROM {{ source('raw', 'order_items') }} oi
    LEFT JOIN {{ source('raw', 'orders') }} o
        ON oi.order_id = o.order_id
    WHERE oi.order_id IS NOT NULL
      AND o.order_id IS NULL

    UNION ALL

    SELECT
        'Referential Integrity',
        'ORDER_ITEMS -> PRODUCTS',
        COUNT(*),
        (SELECT COUNT(*) FROM {{ source('raw', 'order_items') }})
    FROM {{ source('raw', 'order_items') }} oi
    LEFT JOIN {{ source('raw', 'products') }} p
        ON oi.product_id = p.product_id
    WHERE oi.product_id IS NOT NULL
      AND p.product_id IS NULL

    UNION ALL

    SELECT
        'Referential Integrity',
        'PAYMENTS -> ORDERS',
        COUNT(*),
        (SELECT COUNT(*) FROM {{ source('raw', 'payments') }})
    FROM {{ source('raw', 'payments') }} p
    LEFT JOIN {{ source('raw', 'orders') }} o
        ON p.order_id = o.order_id
    WHERE p.order_id IS NOT NULL
      AND o.order_id IS NULL
),

all_checks AS (

    SELECT * FROM null_checks

    UNION ALL

    SELECT * FROM duplicate_checks

    UNION ALL

    SELECT * FROM referential_checks
)

SELECT
    audit_check,
    table_name,
    failed_records,
    total_records,
    CASE
        WHEN failed_records = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS status,
    CURRENT_TIMESTAMP() AS checked_at
FROM all_checks
