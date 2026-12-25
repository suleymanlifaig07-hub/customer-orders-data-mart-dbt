# Customer Orders Data Mart with dbt

## Project Overview
An end-to-end analytics engineering project using dbt Core and DuckDB to transform raw customer, order, and payment data into tested and documented analytical models.

The project covers data transformation, dimensional modeling, automated data quality testing, incremental processing, documentation, and Power BI reporting.

## Tech Stack
- dbt Core
- DuckDB
- SQL
- Jinja
- YAML
- Power BI
- VS Code

## Dataset
The project uses the Jaffle Shop dataset, consisting of three CSV files:
- raw_customers.csv
- raw_orders.csv
- raw_payments.csv

## Data Architecture
Raw Data → Staging Layer → Marts Layer → Power BI

### Staging Layer
- `stg_customers` — Customer data standardization.
- `stg_orders` — Order data cleaning and type conversion.
- `stg_payments` — Payment data standardization.

All staging models are materialized as views.

### Marts Layer
- `fct_orders` — Order-level fact model with aggregated payment amounts, materialized as an incremental model.
- `dim_customers` — Customer-level dimension model containing order history, lifetime value, and surrogate keys, materialized as a table.

Payment data is aggregated before joining with orders to prevent fan-out and maintain one row per order.

## Data Quality and Testing
The project includes 16 automated data tests:
- Unique and not-null tests
- Relationships test
- Accepted values test
- Custom payment reconciliation test
- Non-negative payment amount test
- Surrogate key validation

All 16 data tests passed successfully.

## Data Reconciliation

| Metric | Result |
|---|---:|
| Raw Payment Amount | 167,200 cents |
| Mart Payment Amount | 167,200 cents |
| Difference | 0 |
| Total Orders | 99 |
| Unique Orders | 99 |
| Reconciliation Status | MATCH |

## Key Features
- Layered data modeling
- Incremental materialization
- Reusable Jinja macros
- Surrogate key generation
- dbt_utils package integration
- Automated data quality tests
- Model and column documentation
- Data lineage visualization
- Source freshness configuration
- Power BI exposure

## Power BI Dashboard
A Customer Analytics Dashboard was created using data exported from the `dim_customers` model.

| KPI | Value |
|---|---:|
| Total Customers | 100 |
| Total Orders | 99 |
| Total Customer Value | $1,672 |
| Average Customer Value | $16.72 |

The dashboard includes customer-level analysis, top customers by lifetime value, and customer distribution by order count.

The Power BI report is registered as a dbt exposure to visualize its dependency on the customer dimension model.

## Final Build Results

| Status | Count |
|---|---:|
| PASS | 24 |
| WARN | 0 |
| ERROR | 0 |
| SKIP | 0 |
| NO-OP | 1 |
| TOTAL | 25 |

## Running the Project
After installing dbt Core and the DuckDB adapter and configuring the dbt profile, run the following commands:

1. `dbt deps`
2. `dbt build`
3. `dbt show --select reconciliation`
4. `dbt source freshness`
5. `dbt docs generate`
6. `dbt docs serve`

To export customer data for Power BI:

`dbt run-operation export_customers`

## Project Limitations
- The dataset is static. Source freshness returns an expected STALE result because the latest order date is from April 2018.
- Order date is used as a demonstration proxy for the unavailable ingestion timestamp.
- Incremental execution was validated on the existing dataset, but late-arriving data scenarios were not tested.
- Power BI uses a CSV-based connection rather than a live database connection.
- Payment date validation was not implemented because the source dataset does not contain a payment date column.
- The project was completed locally using dbt Core without dbt Cloud deployment.

## Documentation
Additional technical decisions, implementation details, and project notes are available in [note.md](note.md).

## Conclusion
This project demonstrates how SQL transformations can be organized into a structured, reusable, tested, and documented analytics engineering workflow, from raw data to analytical models and business reporting.

## Project Screenshots

### Data Lineage
![Data Lineage](screenshots/lineage_graph.png)

### Final dbt Build
![Final Build](screenshots/final_dbt_build.png)

### Data Quality Tests
![Data Tests](screenshots/dbt_test.png)

### Data Reconciliation
![Reconciliation](screenshots/reconciliation.png)

### dbt Documentation Generation
![Documentation Generation](screenshots/dbt_docs_generate.png)

### Model Documentation
![Model Documentation](screenshots/fct_orders_docs.png)

### Source Freshness
![Source Freshness](screenshots/source_freshness.png)

### Incremental Model
![Incremental Model](screenshots/incremental_model.png)

### Power BI Dashboard
![Power BI Dashboard](screenshots/power_bi_dashboard.png)