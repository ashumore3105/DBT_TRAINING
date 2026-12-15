
WITH products AS (

    SELECT *
    FROM {{ ref('stg_products') }}

),

final AS (

    SELECT
        HASH(product_id) AS product_key,

        product_id,
        product_name,
        category,
        price

    FROM products

)

SELECT *
FROM final
