
WITH all_dates AS (

    SELECT order_date AS date_value
    FROM {{ ref('stg_orders') }}

    UNION ALL

    SELECT signup_date
    FROM {{ ref('stg_customers') }}

    UNION ALL

    SELECT payment_date
    FROM {{ ref('stg_payments') }}

),

date_bounds AS (

    SELECT
        MIN(date_value) AS min_date,
        MAX(date_value) AS max_date
    FROM all_dates

),

date_offsets AS (

    SELECT SEQ4() AS day_offset
    FROM TABLE(GENERATOR(ROWCOUNT => 10000))

),

date_spine AS (

    SELECT
        DATEADD(
            DAY,
            offsets.day_offset,
            bounds.min_date
        )::DATE AS date_day

    FROM date_bounds bounds

    CROSS JOIN date_offsets offsets

    WHERE offsets.day_offset <=
          DATEDIFF(DAY, bounds.min_date, bounds.max_date)

),

final AS (

    SELECT
        TO_NUMBER(TO_CHAR(date_day, 'YYYYMMDD')) AS date_key,

        date_day AS full_date,

        DAY(date_day) AS day,

        MONTH(date_day) AS month,

        MONTHNAME(date_day) AS month_name,

        QUARTER(date_day) AS quarter,

        YEAR(date_day) AS year,

        DAYOFWEEKISO(date_day) AS day_of_week,

        DAYNAME(date_day) AS day_name,

        CASE
            WHEN DAYOFWEEKISO(date_day) IN (6, 7)
                THEN TRUE
            ELSE FALSE
        END AS is_weekend

    FROM date_spine

)

SELECT *
FROM final
