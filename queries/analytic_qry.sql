
--Which are the top 10 members by spending

select m.first_name as FirstName,
m.last_name as LastName,
m.email as Email,
COALESCE( SUM(si.transaction_total_price), 0.00) as Total_Expense
from dim_members as m
inner join fact_sales_items as si on m.member_sk = si.member_sk
GROUP BY m.first_name, m.last_name, m.email
ORDER BY Total_Expense DESC
LIMIT 10;

-- Which are the top 3 items that are frequently bought by members

SELECT i.item_nk as ItemID,
i.item_name as ItemName,
i.is_current as ActiveItem,
COUNT(si.quantity) as ItemQuantity
FROM dim_items as i
INNER JOIN fact_sales_items as si on si.item_sk = i.item_sk
GROUP BY i.item_nk, i.item_name, i.is_current
HAVING i.is_current = TRUE
ORDER BY ItemQuantity DESC
LIMIT 3;