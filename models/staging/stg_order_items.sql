
WITH source AS (

    SELECT *
    FROM {{ source('raw', 'order_items') }}

),

renamed AS (

    SELECT
        ORDER_ITEM_ID::NUMBER(38,0) AS order_item_id,

        ORDER_ID::NUMBER(38,0) AS order_id,

        PRODUCT_ID::NUMBER(38,0) AS product_id,

        QUANTITY::NUMBER(10,0) AS quantity,

        ITEM_PRICE::NUMBER(10,2) AS item_price

    FROM source

),

deduplicated AS (

    SELECT *
    FROM renamed

    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY order_item_id
        ORDER BY order_id
    ) = 1

)

SELECT *
FROM deduplicated
