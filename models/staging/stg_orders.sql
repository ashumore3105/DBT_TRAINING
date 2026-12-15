
WITH source AS (

    SELECT *
    FROM {{ source('raw', 'orders') }}

),

renamed AS (

    SELECT
        ORDER_ID::NUMBER(38,0) AS order_id,

        CUSTOMER_ID::NUMBER(38,0) AS customer_id,

        ORDER_DATE::DATE AS order_date,

        LOWER(TRIM(STATUS)) AS status

    FROM source

),

deduplicated AS (

    SELECT *
    FROM renamed

    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY order_id
        ORDER BY order_date DESC
    ) = 1

)

SELECT *
FROM deduplicated
