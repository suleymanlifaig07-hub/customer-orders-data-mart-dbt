SELECT
    CAST(id AS INTEGER) AS customer_id,
    TRIM(CAST(first_name AS VARCHAR)) AS first_name,
    TRIM(CAST(last_name AS VARCHAR)) AS last_name
FROM {{ source('jaffle_shop', 'raw_customers') }}