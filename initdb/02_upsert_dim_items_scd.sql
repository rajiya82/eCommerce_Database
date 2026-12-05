
CREATE OR REPLACE PROCEDURE upsert_dim_items(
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

 -- If same record is available with same attribute values, nothing to do
 IF v_item_sk IS NOT NULL THEN
    RETURN;
 END IF;

 -- If something change then old record should expired
 UPDATE dim_items
 SET is_current = FALSE,
 effective_to = NOW()
 WHERE item_nk = p_item_nk AND is_current = TRUE;

 INSERT INTO dim_items(
    item_nk,
    item_name,
    manufacturer_name,
    cost,
    weight,
    effective_from ,
    effective_to,
    is_current
 )
 VALUES(
    p_item_nk,
    p_item_name,
    p_manufacturer_name,
    p_cost,
    p_weight,
    NOW(),
    '9999-12-31 23:59:59+00',
    TRUE
 );

 END;
 $$;