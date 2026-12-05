# E-commerce PostgreSQL Data Warehouse

A PostgreSQL 16 e-commerce data warehouse demonstrating a dimensional star schema and Slowly Changing Dimensions (SCD) Type 2.

The database is initialized automatically by Docker with dimension/fact tables, SCD procedures, and 2022 sample sales data.

## Schema

- `dim_members` — SCD Type 2 member dimension
- `dim_items` — SCD Type 2 item dimension
- `dim_date` — date dimension for 2022
- `fact_sales_items` — transaction-line fact table

Each fact row stores the transaction ID, dimension surrogate keys, quantity, item and weight values, and transaction-level totals.

## SCD Type 2

The procedures `upsert_dim_members` and `upsert_dim_items`:

- Detect unchanged dimension records and leave them alone
- Expire the current record by setting `is_current = FALSE`
- Insert a new current record with a new surrogate key
- Support historical fact records through the fact table's surrogate-key references

## Quick Start

### Prerequisites

- Docker
- Docker Desktop running (or use GitHub Codespace)

### Build and run

```powershell
docker build -t ecommerce-postgres .
docker run --name ecommerce-db -e POSTGRES_PASSWORD=postgres -p 5432:5432 -d ecommerce-postgres
```

Connect to the database:

```powershell
psql "host=localhost port=5432 dbname=ecommerce_dw user=postgres password=postgres"
```

Stop and remove the container:

```powershell
docker rm -f ecommerce-db
```

### Reset the database

PostgreSQL initialization scripts run only when an empty data volume is initialized:

```powershell
docker rm -f ecommerce-db
docker volume rm ecommerce_pgdata
```

If a named volume is mounted, for example:

```powershell
docker run --name ecommerce-db -e POSTGRES_PASSWORD=postgres -p 5432:5432 -v ecommerce_pgdata:/var/lib/postgresql/data -d ecommerce-postgres
```

## Initialization Files

Files in `initdb/` execute in filename order:

| File | Purpose |
|---|---|
| `01_ddl_star_schema.sql` | Creates dimensions, fact table, constraints, and indexes |
| `02_upsert_dim_items_scd.sql` | Creates the item SCD Type 2 procedure |
| `03_upsert_dim_members_scd.sql` | Creates the member SCD Type 2 procedure |
| `04_seed_data.sql` | Seeds dates, dimensions, and sales facts |

## ER Diagram of Star-Schema

```mermaid
erDiagram
    dim_members ||--o{ fact_sales_items : "places (member_sk)"
    dim_items   ||--o{ fact_sales_items : "included_in (item_sk)"
    dim_date    ||--o{ fact_sales_items : "occurs_on (date_key)"

    dim_members {
        int member_sk PK
        varchar member_id "Natural Key"
        varchar first_name
        varchar last_name
        varchar email
        date birthday
        varchar mobile_no
        boolean above_18
        timestamptz effective_from
        timestamptz effective_to
        boolean is_current
    }

    dim_items {
        int item_sk PK
        varchar item_nk "Natural Key (SKU)"
        varchar item_name
        varchar manufacturer_name
        numeric cost
        numeric weight
        timestamptz effective_from
        timestamptz effective_to
        boolean is_current
    }

    dim_date {
        int date_key PK
        date full_date
        int year
        int quarter
        int month
        varchar month_name
        int day_of_month
        int day_of_week
        boolean is_weekend
    }

    fact_sales_items {
        bigint sales_key_sk PK
        varchar transaction_id "Degenerate Dim"
        int member_sk FK
        int item_sk FK
        int date_key FK
        timestamptz transaction_ts
        int quantity
        numeric line_item_price
        numeric line_item_weight
        numeric transaction_total_price
        numeric transaction_item_weight
    }
```


