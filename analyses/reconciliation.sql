WITH raw_total AS (
    SELECT
        SUM(amount) AS raw_amount
    FROM {{ source('jaffle_shop', 'raw_payments') }}
),

mart_total AS (
    SELECT
        SUM(amount) AS mart_amount
    FROM {{ ref('fct_orders') }}
)

SELECT
    r.raw_amount,
    m.mart_amount,
    r.raw_amount - m.mart_amount AS difference,
    CASE
        WHEN r.raw_amount = m.mart_amount
        THEN 'MATCH'
        ELSE 'MISMATCH'
    END AS reconciliation_status
FROM raw_total r
CROSS JOIN mart_total m