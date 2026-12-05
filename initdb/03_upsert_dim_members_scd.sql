CREATE OR REPLACE PROCEDURE upsert_dim_members(
    p_member_id varchar(100),
    p_first_name varchar(100),
    p_last_name varchar(100),
    p_email varchar(200),
    p_birthday DATE,
    p_mobile_no varchar(20),
    p_above_18 boolean,
    p_effective_from TIMESTAMPTZ  DEFAULT NOW(),
    p_is_current boolean DEFAULT TRUE
    )

LANGUAGE plpgsql
AS $$
DECLARE v_member_id INT;

BEGIN
-- Check if same record available in the DB and new item coming in also the same record
SELECT member_id INTO v_member_id
FROM dim_members
WHERE member_id = p_member_id AND
    first_name = p_first_name AND
    last_name = p_last_name AND
    email = p_email AND
    birthday = p_birthday AND
    mobile_no = p_mobile_no AND
    above_18 = p_above_18 AND
    is_current = TRUE;

 -- If same record is available with same attribute values, nothing to do
 IF v_member_id IS NOT NULL THEN
    RETURN;
 END IF;

 -- If something change then old record should expired
 UPDATE dim_members
 SET is_current = FALSE,
 effective_to = NOW()
 WHERE member_id = p_member_id AND is_current = TRUE;

 INSERT INTO dim_members(
    member_id,
    first_name,
    last_name,
    email,
    birthday,
    mobile_no,
    above_18,
    effective_from,
    effective_to,
    is_current
 )
 VALUES(
    p_member_id,
    p_first_name,
    p_last_name,
    p_email,
    p_birthday,
    p_mobile_no,
    p_above_18,
    NOW(),
    '9999-12-31 23:59:59+00',
    TRUE
 );

 END;
 $$;