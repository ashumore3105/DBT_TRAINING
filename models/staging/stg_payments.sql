
WITH source AS (

    SELECT *
    FROM {{ source('raw', 'payments') }}

),

renamed AS (

    SELECT
        PAYMENT_ID::NUMBER(38,0) AS payment_id,

        ORDER_ID::NUMBER(38,0) AS order_id,

        LOWER(TRIM(PAYMENT_METHOD)) AS payment_method,

        AMOUNT::NUMBER(10,2) AS amount,

        PAYMENT_DATE::DATE AS payment_date

    FROM source

),

deduplicated AS (

    SELECT *
    FROM renamed

    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY payment_id
        ORDER BY payment_date DESC
    ) = 1

)

SELECT *
FROM deduplicated
