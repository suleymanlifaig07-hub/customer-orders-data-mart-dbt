{% macro export_customers() %}

    {% set query %}

        COPY (
            SELECT *
            FROM {{ ref('dim_customers') }}
        )
        TO 'dim_customers.csv'
        (FORMAT CSV, HEADER TRUE);

    {% endset %}

    {% do run_query(query) %}

{% endmacro %}