

CREATE TABLE IF NOT EXISTS dim_members(
    member_sk SERIAL PRIMARY KEY,
    member_id varchar(100) NOT NULL,
    first_name varchar(100) NOT NULL,
    last_name varchar(100) NOT NULL,
    email varchar(200) NOT NULL,
    birthday DATE NOT NULL,
    mobile_no varchar(20) NOT NULL,
    above_18 boolean NOT NULL DEFAULT TRUE,
    effective_from TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    effective_to TIMESTAMPTZ  NOT NULL DEFAULT '9999-12-31 23:59:59+00',
    is_current boolean NOT NULL DEFAULT TRUE
);

CREATE UNIQUE INDEX idx_dim_member_active_id ON dim_members(member_id) WHERE IS_CURRENT = TRUE;
CREATE INDEX idx_dim_member_id ON dim_members(member_id);


CREATE TABLE IF NOT EXISTS dim_items(
    item_sk SERIAL PRIMARY KEY,
    item_nk varchar(50) NOT NULL,
    item_name varchar(200) NOT NULL,
    manufacturer_name varchar(200) NOT NULL,
    cost numeric(12,2) NOT NULL CHECK (cost >= 0),
    weight numeric(12,4) NOT NULL CHECK (weight > 0),
    effective_from TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    effective_to TIMESTAMPTZ  NOT NULL DEFAULT '9999-12-31 23:59:59+00',
    is_current boolean NOT NULL DEFAULT TRUE
);

CREATE UNIQUE INDEX idx_dim_items_active_id ON dim_items(item_nk) WHERE IS_CURRENT = TRUE;
CREATE INDEX idx_dim_item_id ON dim_items(item_nk);


CREATE TABLE IF NOT EXISTS dim_date(
    date_key int NOT NULL PRIMARY KEY,
    full_date date UNIQUE,
    year int NOT NULL,
    quarter int NOT NULL,
    month int NOT NULL,
    month_name varchar(50) NOT NULL,
    day_of_month int NOT NULL,
    day_of_week int NOT NULL,
    is_weekend boolean NOT NULL
);

CREATE TABLE IF NOT EXISTS fact_sales_items(
    sales_key_sk BIGSERIAL PRIMARY KEY,
    transaction_id varchar(50) NOT NULL,
    member_sk int NOT NULL REFERENCES dim_members(member_sk) ON DELETE RESTRICT,
    item_sk int NOT NULL REFERENCES dim_items(item_sk) ON DELETE RESTRICT,
    date_key int NOT NULL REFERENCES dim_date(date_key) ON DELETE RESTRICT,
    transaction_ts timestamptz NOT NULL,
    quantity int NOT NULL CHECK (quantity > 0),
    line_item_price numeric(12,2) NOT NULL CHECK(line_item_price >= 0),
    line_item_weight numeric(12,4) NOT NULL CHECK(line_item_weight > 0),
    transaction_total_price numeric(12,2) NOT NULL CHECK(transaction_total_price >= 0),
    transaction_item_weight numeric(12,4) NOT NULL CHECK(transaction_item_weight > 0)
);

CREATE INDEX idx_fact_sales_member_sk ON fact_sales_items (member_sk);
CREATE INDEX idx_fact_sales_item_sk   ON fact_sales_items (item_sk);
CREATE INDEX idx_fact_sales_date_key  ON fact_sales_items (date_key);
CREATE INDEX idx_fact_sales_txn_id    ON fact_sales_items (transaction_id);





