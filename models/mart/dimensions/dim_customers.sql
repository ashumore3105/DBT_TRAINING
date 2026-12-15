
WITH customers AS (

    SELECT *
    FROM {{ ref('stg_customers') }}

),

final AS (

    SELECT
        HASH(customer_id) AS customer_key,

        customer_id,

        CONCAT(
            first_name,
            ' ',
            last_name
        ) AS customer_name,

        email,
        city,
        state,
        signup_date

    FROM customers

)

SELECT *
FROM final
