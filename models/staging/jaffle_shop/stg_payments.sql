SELECT
    CAST(id AS INTEGER) AS payment_id,
    CAST(order_id AS INTEGER) AS order_id,
    LOWER(TRIM(CAST(payment_method AS VARCHAR))) AS payment_method,
    CAST(amount AS DECIMAL(12,2)) AS amount
FROM {{ source('jaffle_shop', 'raw_payments') }},