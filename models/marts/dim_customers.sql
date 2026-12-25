{{ config(materialized='table') }}

SELECT
    c.customer_id,
    {{ generate_customer_key('c.customer_id') }} AS customer_key,
    CONCAT(c.first_name, ' ', c.last_name) AS name,
    MIN(o.order_date) AS first_order_date,
    MAX(o.order_date) AS most_recent_order_date,
    COUNT(o.order_id) AS number_of_orders,
    COALESCE(SUM(o.amount), 0) AS lifetime_value

FROM {{ ref('stg_customers') }} c

LEFT JOIN {{ ref('fct_orders') }} o
    ON c.customer_id = o.customer_id

GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name