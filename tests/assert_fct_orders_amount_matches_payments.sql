WITH expected_payments AS (
    SELECT
        order_id,
        SUM(amount) AS expected_amount
    FROM {{ ref('stg_payments') }}
    GROUP BY order_id
)

SELECT
    f.order_id,
    f.amount AS actual_amount,
    COALESCE(p.expected_amount, 0) AS expected_amount
FROM {{ ref('fct_orders') }} f
LEFT JOIN expected_payments p
    ON f.order_id = p.order_id
WHERE f.amount IS DISTINCT FROM
      COALESCE(p.expected_amount, 0)