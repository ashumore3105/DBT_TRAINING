
WITH source AS (

    SELECT *
    FROM {{ source('raw', 'products') }}

),

renamed AS (

    SELECT
        PRODUCT_ID::NUMBER(38,0) AS product_id,

        INITCAP(TRIM(PRODUCT_NAME)) AS product_name,

        INITCAP(TRIM(CATEGORY)) AS category,

        PRICE::NUMBER(10,2) AS price

    FROM source

),

deduplicated AS (

    SELECT *
    FROM renamed

    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY product_id
        ORDER BY product_name
    ) = 1

)

SELECT *
FROM deduplicated
