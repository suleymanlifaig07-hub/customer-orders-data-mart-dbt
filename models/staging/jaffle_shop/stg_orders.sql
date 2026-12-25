SELECT
    CAST(id AS INTEGER) AS order_id,
    CAST(user_id AS INTEGER) AS customer_id,
    CAST(order_date AS DATE) AS order_date,
    LOWER(TRIM(CAST(status AS VARCHAR))) AS status
FROM {{ source('jaffle_shop', 'raw_orders') }}