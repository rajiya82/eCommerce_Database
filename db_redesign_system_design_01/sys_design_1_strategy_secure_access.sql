
-- THis is to alter the fact table to add below two columns as some of the users and their data access is based on the status of the order/transaction




-- Creating different roles based on their data access needs
-- role_logistic: this role needs sales details; specially weight of the orders. we should hide the other information that logistic team does not need to perform
--                their operation. Therefore, "select" access for secure view and control access to update order_state ("execute" on specific stored procedure) in
--                the fact_sales_items table are enough.
-- role_analytic: this role need only "select" permission on secure view
-- role_sales:    this role need data insertion access into the "dim_items" base table and update is_current status in the same table via stored procedure


CREATE ROLE role_logistic NOLOGIN;
CREATE ROLE role_analytic NOLOGIN;
CREATE ROLE role_sales NOLOGIN;

REVOKE ALL ON ALL TABLES IN SCHEMA public FROM PUBLIC;
REVOKE ALL ON ALL PROCEDURES IN SCHEMA public FROM PUBLIC;


--==================================================================================================================
-- role_logistic
--==================================================================================================================

-- view for logistic role
CREATE OR REPLACE VIEW v_logi_order_details AS
SELECT si.sales_key_sk,
    si.transaction_id,
    si.member_sk,
    m.first_name || ' ' || m.last_name,
    m.mobile_no,
    i.item_name,
    i.item_nk,
    si.item_sk,
    si.transaction_ts,
    si.quantity,
    si.transaction_item_weight
FROM fact_sales_items AS si
INNER JOIN dim_items AS i ON si.item_sk = i.item_sk
INNER JOIN dim_members AS m ON si.member_sk = m.member_sk
WHERE m.is_current IS TRUE AND i.is_current IS TRUE;

-- stored procedure for the control order_status update
CREATE OR REPLACE PROCEDURE sp_update_order_status_to_complete (p_transaction_id varchar(50))
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
    UPDATE fact_sales_items
    SET order_status = 'COMPLETED', completion_ts = NOW()
    WHERE order_status <> 'COMPLETED' AND transaction_id = p_transaction_id;
END;
$$;

-- granting select access to the logistic role
GRANT SELECT ON  v_logi_order_details TO role_logistic;

-- granting execute access to the logistic role
GRANT EXECUTE ON PROCEDURE  sp_update_order_status TO role_logistic;

--==================================================================================================================
-- role_analytic
--==================================================================================================================

-- Analytic team need main information of the member but not PII information
CREATE OR REPLACE VIEW v_analytic_member_details AS
SELECT member_sk as MemberKey,
    LEFT(first_name,2) || '****' as FirstName,
    LEFT(last_name,2) || '****' as LastName,
    EXTRACT(YEAR FROM birthday)::INT as BirthYear,
    above_18 as Above18,
    effective_from as EffectiveFrom,
    effective_to as EffectiveTill ,
    is_current as MembershipStatus
FROM  dim_members;

CREATE OR REPLACE VIEW v_analytic_sales_details AS
SELECT si.sales_key_sk as SalesKey,
    si.transaction_id as TransactionID,
    si.member_sk as MemberKey,
    si.item_sk as ItemKey,
    si.date_key as DateKey,
    d.is_weekend as Weekend,
    d.full_date as TransactionFullDate,
    d.year as TransactionYear,
    d.quarter as TransactionQuarter,
    d.month as TransactionMonth,
    i.item_name as ItemName,
    i.manufacturer_name as ItemManufacturer,
    i.cost as itemCost,
    si.transaction_ts as TransactionDateTime,
    si.quantity as Quantity,
    si.line_item_price as ItemPrice,
    si.line_item_weight as ItemWeight,
    si.transaction_total_price as TotalPrice,
    si.transaction_item_weight as TotalWeight
FROM  fact_sales_items as si
INNER JOIN dim_items as i on si.item_sk = i.item_sk
INNER JOIN dim_date as d on si.date_key = d.date_key;

-- granting select access to the analytic role
GRANT SELECT ON  v_analytic_member_details TO role_analytic;
GRANT SELECT ON  v_analytic_sales_details TO role_analytic;


--==================================================================================================================
-- role_sales
--==================================================================================================================
-- Update database with new items : I assume that sales user should be able to insert NEW item. Therefore, we can use same upsert stored procedure this purpose
GRANT EXECUTE ON PROCEDURE upsert_dim_items TO role_sales;

-- New procedure for (soft) deleting item from dim_item table
CREATE OR REPLACE PROCEDURE sp_remove_item(
    p_item_nk varchar(50),
    p_item_name varchar(200),
    p_manufacturer_name varchar(200),
    p_cost numeric(12,2),
    p_weight numeric(12,4),
    p_effective_from DATE DEFAULT NOW()
)
LANGUAGE plpgsql
AS $$

DECLARE v_item_sk INT;

BEGIN

-- Check if same record available in the DB and new item coming in also the same record
SELECT item_sk INTO v_item_sk
FROM dim_items
WHERE item_nk = p_item_nk AND
    item_name = p_item_name AND
    manufacturer_name = p_manufacturer_name AND
    cost = p_cost AND
    weight = p_weight AND
    is_current = TRUE;

 -- If there is no record equal to the item detail that user given enter a log notice and exit
 IF v_item_sk IS NULL THEN
    RAISE NOTICE 'No such active an item in the dim_items table. Name: % Item Key: % Time: %', p_item_name, p_item_name, clock_timestamp();
    RETURN;
 END IF;

 -- If record available and active update the is_current and insert effective_to values
 UPDATE dim_items
 SET is_current = FALSE,
 effective_to = NOW()
 WHERE item_nk = p_item_nk AND is_current = TRUE;

 END;
 $$;

-- grant execute access for sales role
GRANT EXECUTE ON PROCEDURE sp_remove_item TO role_sales;
