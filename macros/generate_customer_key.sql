{% macro generate_customer_key(column_name) %}

    MD5(
        CONCAT(
            'jaffle_shop_',
            CAST({{ column_name }} AS VARCHAR)
        )
    )

{% endmacro %}