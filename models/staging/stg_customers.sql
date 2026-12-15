
WITH source AS (

    SELECT *
    FROM {{ source('raw', 'customers') }}

),

renamed AS (

    SELECT
        CUSTOMER_ID::NUMBER(38,0) AS customer_id,

        INITCAP(TRIM(FIRST_NAME)) AS first_name,

        INITCAP(TRIM(LAST_NAME)) AS last_name,

        LOWER(TRIM(EMAIL)) AS email,

        SIGNUP_DATE::DATE AS signup_date,

        INITCAP(TRIM(CITY)) AS city,

        INITCAP(TRIM(STATE)) AS state

    FROM source

),

deduplicated AS (

    SELECT *
    FROM renamed

    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY customer_id
        ORDER BY signup_date DESC
    ) = 1

)

SELECT *
FROM deduplicated
