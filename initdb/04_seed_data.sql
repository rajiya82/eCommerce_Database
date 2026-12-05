
-- 1. Populate dim_date for 2022
INSERT INTO dim_date (date_key, full_date, year, quarter, month, month_name, day_of_month, day_of_week, is_weekend)
SELECT
    TO_CHAR(d, 'YYYYMMDD')::INT AS date_key,
    d AS full_date,
    EXTRACT(YEAR FROM d)::INT AS year,
    EXTRACT(QUARTER FROM d)::INT AS quarter,
    EXTRACT(MONTH FROM d)::INT AS month,
    TRIM(TO_CHAR(d, 'Month')) AS month_name,
    EXTRACT(DAY FROM d)::INT AS day_of_month,
    EXTRACT(ISODOW FROM d)::INT AS day_of_week,
    EXTRACT(ISODOW FROM d) IN (6, 7) AS is_weekend
FROM GENERATE_SERIES('2022-01-01'::DATE, '2022-12-31'::DATE, '1 day'::INTERVAL) AS d;

-- 2. Populate dim_members using SCD Type 2 procedure (matching Section 1 output)
CALL upsert_dim_members('Gonzalez_3a1f2', 'Sherry',   'Gonzalez', 'Sherry_Gonzalez@emailprovider.com', '1973-03-14', '66744895', TRUE, '2022-01-05 08:00:00+00');
CALL upsert_dim_members('Brown_9c4e1',    'David',    'Brown',    'David_Brown@emailprovider.net',     '2001-09-22', '69082983', TRUE, '2022-01-10 09:30:00+00');
CALL upsert_dim_members('Vega_7b2d8',     'Jennifer', 'Vega',     'Jennifer_Vega@emailprovider.net',   '1971-07-03', '66551251', TRUE, '2022-01-12 11:15:00+00');
CALL upsert_dim_members('Glass_5e8a0',    'Denise',   'Glass',    'Denise_Glass@emailprovider.com',    '1982-05-31', '77863943', TRUE, '2022-01-15 14:20:00+00');
CALL upsert_dim_members('Knight_1d4c9',   'Billy',    'Knight',   'Billy_Knight@emailprovider.net',    '1955-01-27', '49833743', TRUE, '2022-01-18 16:45:00+00');

-- Demonstrate SCD Type 2 on dim_members: Sherry Gonzalez updates her mobile number on May 1, 2022
CALL upsert_dim_members('Gonzalez_3a1f2', 'Sherry',   'Gonzalez', 'Sherry_Gonzalez@emailprovider.com', '1973-03-14', '88889999', TRUE, '2022-05-01 10:00:00+00');

-- 3. Populate dim_items using SCD Type 2 procedure
CALL upsert_dim_items('SKU-101', 'Wireless Mechanical Keyboard', 'KeyChron', 120.00, 0.8500, '2022-01-01 00:00:00+00');
CALL upsert_dim_items('SKU-102', 'Ergonomic Wireless Mouse',     'LogiTech',  45.00, 0.1200, '2022-01-01 00:00:00+00');
CALL upsert_dim_items('SKU-103', '27-inch 4K IPS Monitor',       'Dell',     380.00, 5.4000, '2022-01-01 00:00:00+00');
CALL upsert_dim_items('SKU-104', 'USB-C Docking Station',        'Anker',     85.00, 0.3500, '2022-01-01 00:00:00+00');

-- Demonstrate SCD Type 2 on dim_items: Wireless Mouse cost increases from $45.00 to $50.00 on June 1, 2022
CALL upsert_dim_items('SKU-102', 'Ergonomic Wireless Mouse',     'LogiTech',  50.00, 0.1200, '2022-06-01 00:00:00+00');

-- 4. Populate fact_sales_items (referencing exact surrogate keys member_sk and item_sk)
INSERT INTO fact_sales_items (
    transaction_id,
    member_sk,
    item_sk,
    date_key,
    transaction_ts,
    quantity,
    line_item_price,
    line_item_weight,
    transaction_total_price,
    transaction_item_weight
)
VALUES
    -- TXN-1001: Sherry Gonzalez (member_sk=1, old phone) buys Keyboard (item_sk=1) + old $45 Mouse (item_sk=2)
    ('TXN-1001', 1, 1, 20220315, '2022-03-15 10:15:00+00', 1, 120.00, 0.8500, 165.00, 0.9700),
    ('TXN-1001', 1, 2, 20220315, '2022-03-15 10:15:00+00', 1,  45.00, 0.1200, 165.00, 0.9700),

    -- TXN-1002: David Brown (member_sk=2) buys 4K Monitor (item_sk=3)
    ('TXN-1002', 2, 3, 20220420, '2022-04-20 14:30:00+00', 1, 380.00, 5.4000, 380.00, 5.4000),

    -- TXN-1003: Jennifer Vega (member_sk=3) buys 2x USB-C Docks (item_sk=4) + new $50 Mouse (item_sk=5)
    ('TXN-1003', 3, 4, 20220710, '2022-07-10 09:45:00+00', 2, 170.00, 0.7000, 220.00, 0.8200),
    ('TXN-1003', 3, 5, 20220710, '2022-07-10 09:45:00+00', 1,  50.00, 0.1200, 220.00, 0.8200),

    -- TXN-1004: Sherry Gonzalez (member_sk=6, updated phone) buys another new $50 Mouse (item_sk=5)
    ('TXN-1004', 6, 5, 20220805, '2022-08-05 16:20:00+00', 1,  50.00, 0.1200,  50.00, 0.1200);
