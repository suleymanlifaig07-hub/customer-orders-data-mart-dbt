{{ config(
    materialized='incremental',
    unique_key='order_id',
    incremental_strategy='delete+insert'
) }}

WITH payments AS (

    SELECT
        order_id,
        SUM(amount) AS amount
    FROM {{ ref('stg_payments') }}
    GROUP BY order_id

),

orders AS (

    SELECT
        o.order_id,
        o.customer_id,
        o.order_date,
        o.status,
        COALESCE(p.amount, 0) AS amount
    FROM {{ ref('stg_orders') }} o
    LEFT JOIN payments p
        ON o.order_id = p.order_id

)

SELECT o.*
FROM orders o

{% if is_incremental() %}

LEFT JOIN {{ this }} t
    ON o.order_id = t.order_id

WHERE t.order_id IS NULL
   OR o.customer_id IS DISTINCT FROM t.customer_id
   OR o.order_date IS DISTINCT FROM t.order_date
   OR o.status IS DISTINCT FROM t.status
   OR o.amount IS DISTINCT FROM t.amount

{% endif %}