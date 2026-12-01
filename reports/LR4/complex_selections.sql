-- 1. Complex selections


--   a) Queries with multiple statements

SELECT u.full_name, m.specialization, m.hire_date, m.hourly_rate
FROM Mechanics m 
INNER JOIN Users u ON u.id = m.user_id
WHERE u.is_active = TRUE
  AND m.hire_date < '2026   -01-01'
  AND m.hourly_rate BETWEEN 24 AND 30
  AND (m.specialization ILIKE '%Engine%' OR m.specialization LIKE '%Brake%')
ORDER BY m.hourly_rate DESC;


SELECT wo.id, wo.status, wo.opened_at, wo.total_cost
FROM WorkOrders wo
WHERE wo.status IN ('open', 'in_progress')
  AND wo.closed_at IS NULL
  AND wo.opened_at BETWEEN '2026-09-15' AND '2026-09-21'
  AND (total_cost > 100 OR total_cost IS NULL)
ORDER BY wo.opened_at; 


SELECT v.make, v.model, v.year, v.mileage, u.full_name
FROM Vehicles v
INNER JOIN Clients c ON c.id = v.client_id
INNER JOIN Users u ON u.id = c.user_id
WHERE v.year BETWEEN 2018 AND 2021
  AND v.mileage < 60000
  AND v.make IN ('Toyota', 'Honda', 'BMW', 'Ford')
ORDER BY v.mileage;


SELECT u.id, u.full_name, u.email, u.last_login_at
FROM Users u
WHERE u.is_active = TRUE
  AND u.phone IS NOT NULL
  AND (u.last_login_at IS NULL
       OR u.last_login_at < CURRENT_DATE - INTERVAL '30 days')
ORDER BY u.last_login_at NULLS FIRST;


--   b) Queries with inners

SELECT s.name, s.category, s.base_price
FROM Services s
WHERE s.base_price > (
    SELECT AVG(base_price)
    FROM Services
)
ORDER BY s.base_price DESC;


SELECT p1.name, p1.article_number, p1.unit_price, p1.stock_quantity
FROM Parts p1
WHERE p1.unit_price > (
    SELECT AVG(p2.unit_price)
    FROM Parts p2
    WHERE p1.supplier_id = p2.supplier_id
)
ORDER BY p1.supplier_id;


SELECT p.name, p.article_number, p.stock_quantity
FROM Parts p
WHERE p.id NOT IN (
    SELECT part_id
    FROM WorkOrderParts
)
ORDER BY p.name;


SELECT u.full_name, u.email, u.phone
FROM Users u
WHERE u.is_active = TRUE
  AND u.id IN (
    SELECT r.name
    FROM UserRoles ur
    INNER JOIN Roles r on r.id = ur.role_id 
    WHERE r.name IN ('Mechanic', 'Manager')
)
ORDER BY u.full_name;


--   c) Extended queries

WITH open_payments AS (
    SELECT work_order_id, amount_due, payment_status
    FROM Payment p
    WHERE payment_status <> 'paid'
)
SELECT u.full_name, v.license_plate, op.amount_due, op.payment_status
FROM open_payments op
INNER JOIN WorkOrders wo ON wo.id = op.work_order_id
INNER JOIN Vehicles v ON v.id = wo.vehicle_id
INNER JOIN Clients c ON c.id = v.client_id
INNER JOIN Users u ON u.id = c.user_id
ORDER BY op.amount_due DESC 


SELECT veh.make, veh.model, veh.license_plate, (
        SELECT COUNT(*) 
        FROM WorkOrders wo 
        WHERE wo.vehicle_id = veh.id
    ) AS orders_count
FROM Vehicles veh
WHERE veh.mileage > ALL (
    SELECT v2.mileage FROM Vehicles v2 WHERE v2.client_id = 1
)
   OR veh.year >= 2020
ORDER BY orders_count DESC;


-- 2. Views and Joins

--   Inner Join

CREATE OR REPLACE VIEW v_work_orders_complete AS
SELECT wo.id AS work_order_id,
       wo.status,
       wo.opened_at,
       wo.total_cost,
       v.make || ' ' || v.model AS vehicle,
       v.license_plate,
       cu.full_name AS client_name,
       mu.full_name AS mechanic_name
FROM WorkOrders wo
INNER JOIN Vehicles v ON v.id = wo.vehicle_id
INNER JOIN Clients c ON c.id = v.client_id
INNER JOIN Users cu ON cu.id = c.user_id
INNER JOIN Mechanics m ON m.id = wo.mechanic_id
INNER JOIN Users mu ON mu.id = m.user_id;

SELECT * 
FROM v_work_orders_complete
WHERE status = 'done'
ORDER BY opened_at;


--   Left Join

SELECT p.name, p.article_number, p.stock_quantity
FROM Parts p
LEFT JOIN WorkOrderParts wop ON wop.part_id = p.id
WHERE wop.id IS NULL
ORDER BY p.name;


--   Right Join

CREATE OR REPLACE VIEW v_services_usage AS 
SELECT s.id AS service_id,
       s.name,
       s.category,
       s.base_price,
       wos.work_order_id,
       wos.quantity
FROM WorkOrderServices wos
RIGHT JOIN Services s ON s.id = wos.service_id

SELECT service_id, name, category
FROM v_services_usage
WHERE work_order_id IS NULL
ORDER BY name;


--   Full Outer Join

SELECT u.full_name,
       u.email,
       u.phone,
       CASE WHEN c.id IS NOT NULL
            THEN 'Client'
            ELSE 'Mechanic'
       END AS profile_type
FROM Clients c
FULL OUTER JOIN Mechanics m ON m.user_id = c.user_id
INNER JOIN Users u ON u.id = COALESCE(c.user_id, m.user_id)
ORDER BY profile_type, u.full_name


--   Cross Join

SELECT u.full_name AS mechanic,
       s.name AS service,
       s.standard_duration_minutes,
       ROUND(m.hourly_rate * s.standard_duration_minutes / 60.0, 2) AS labor
FROM Mechanics m
INNER JOIN Users u ON u.id = m.user_id
CROSS JOIN Services s
WHERE s.standard_duration_minutes > 45
ORDER BY labor DESC;


-- 3. Grouped data

--   a) Group By & Agg functions

SELECT category,
       COUNT(*) AS services_count,
       ROUND(AVG(base_price), 2) AS avg_price,
       MIN(base_price) AS min_price,
       MAX(base_price) AS max_price
FROM Services 
GROUP BY category
ORDER BY avg_price DESC;


SELECT s.name
       COUNT(p.id) AS parts_count,
       SUM(p.stock_quantity) AS total_stock,
       SUM(p.unit_price * p.stock_quantity) AS stock_value
FROM Parts p
INNER JOIN Suppliers s ON s.id = p.supplier_id
GROUP BY s.id
ORDER BY stock_value DESC;


SELECT status,
       COUNT(*) AS orders_count,
       SUM(COALESCE(total_cost, 0)) AS total_sum,
       ROUND(AVG(total_cost), 2) AS avg_cost
FROM WorkOrders
GROUP BY status
ORDER BY orders_count DESC


SELECT u.full_name AS mechanic,
       COUNT(wo.id) AS orders_total,
       COUNT(*) FILTER (WHERE wo.status = 'done') AS orders_done,
       COALESCE(SUM(wo.total_cost), 0) AS cost_sum
FROM Mechanics m
INNER JOIN Users u ON u.id = m.user_id
LEFT JOIN WorkOrders wo ON wo.mechanic_id = m.id
GROUP BY m.id, u.full_name
ORDER BY cost_sum DESC;


--   b) Partitions & Window functions

SELECT name,
       category,
       base_price,
       ROUND(AVG(base_price) OVER (PARTITION BY category), 2) AS avg_in_category,
       ROUND(base_price - AVG(base_price) OVER (PARTITION BY category), 2), 2)
FROM Services 
ORDER BY category, base_price DESC;


SELECT work_order_id,
       issued_at,
       amount_due,
       SUM(amount_due) OVER (ORDER BY issued_at) AS running_sum
FROM Paymnet
ORDER BY issued_at;


SELECT supplier, name, unit_price
FROM (
    SELECT s.name AS supplier,
           p.name,
           p.unit_price,
           RANK() OVER (PARTITION BY unit_price ORDER BY unit_price DESC) AS rnk
    FROM Parts p
    INNER JOIN Suppliers s ON s.id = p.supplier_id
) t
WHERE rnk = 1
ORDER BY supplier;


--   c) Having

SELECT u.full_name,
       COUNT(*) AS orders_count
FROM WorkOrders wo
INNER JOIN Mechanics m ON m.id = wo.mechanic_id
INNER JOIN Users u ON u.id = m.user_id
GROUP BY m.id
HAVING COUNT(*) >= 2
ORDER BY u.full_name;


SELECT u.full_name, COUNT(v.id) AS vehicle_count
FROM Clients c
INNER JOIN Vehicles v ON v.client_id = c.id
INNER JOIN Users u ON c.user_id = u.id
GROUP BY c.id 
HAVING COUNT(veh.id) >= 2;


SELECT s.name AS supplier
       COUNT(*) AS parts_count
       ROUND(AVG(p.unit_price), 2) AS avg_price
FROM Parts p
INNER JOIN Suppliers s ON s.id = p.supplier_id
WHERE p.stock_quantity > 5
GROUP BY s.id
HAVING AVG(p.unit_price) > 20
ORDER BY s.name;


SELECT work_order_id,
       SUM(quantity * price_at_order) AS service_sum
FROM WorkOrderServices
GROUP BY work_order_id
HAVING SUM(quantity * price_at_order) > 100
ORDER BY service_sum DESC;


--   d) Union

SELECT u.full_name, u.email, u.phone, 'Client' AS profile_type
FROM Clients c
INNER JOIN Users u ON u.id = c.user_id
UNION ALL
SELECT u.full_name, u.email, u.phone, 'Mechanic' AS profile_type
FROM Mechanics m
INNER JOIN Users u ON u.id = m.user_id
ORDER BY profile_type;


SELECT user_id FROM ActionLog
UNION
SELECT user_id FROM Clients
ORDER BY user_id;


SELECT name, base_price AS price, 'Service' as item_type
FROM Services
UNION ALL
Select name, unit_price AS price, 'Parts' as item_type
FROM Parts
ORDER BY price DESC;


SELECT wos.work_order_id,
       s.name AS item_name,
       wos.quantity,
       wos.quantity * wos.price_at_order AS line_total
FROM WorkOrderServices wos
INNER JOIN Services s ON s.id = wop.service_id
UNION ALL
SELECT wop.work_order_id,
       p.name AS item_name,
       wop.quantity,
       wop.quantity * wop.price_at_order AS line_total
FROM WorkOrderParts wop
INNER JOIN Parts p ON p.id = wop.part_id
ORDER BY work_order_id, item_type, line_total DESC;


-- 4. Complex data operations

--   a) Exists & Not Exists

SELECT u.full_name, u.email, u.phone
FROM Clients c
INNER JOIN Users u ON u.id = c.user_id
WHERE EXISTS (
    SELECT 1
    FROM Vehicles v
    INNER JOIN WorkOrders wo ON wo.vehicle_id = v.id
    INNER JOIN Payment p ON p.work_order_id = wo.id
    WHERE v.client_id = c.id
      AND p.payment_status IN ('unpaid', 'partial')
);


SELECT s.name, s.category, s.base_price
FROM Services s
WHERE NOT EXISTS (
    SELECT 1
    FROM WorkOrderServices wos
    WHERE wos.service_id = s.id
);


SELECT u.full_name, m.specialization
FROM Mechanics m
INNER JOIN Users u ON u.id = m.user_id     
WHERE NOT EXISTS (
    SELECT 1
    FROM WorkOrders wo
    WHERE wo.mechanic_id = m.id
      AND wo.status = 'done' 
);


--   b) Insert into Select

INSERT INTO Payment (work_order_id, amount_due)
SELECT wo.id, wo.total_cost
FROM WorkOrders wo
WHERE wo.status <> 'cancelled'
  AND wo.total_cost IS NOT NULL
  AND NOT EXISTS (
      SELECT 1 FROM Payment pay WHERE pay.work_order_id = wo.id
  );


--   c) Case When Then Else

SELECT name,
       base_price,
       CASE
           WHEN base_price < 50  THEN 'Budget'
           WHEN base_price < 100 THEN 'Standard'
           ELSE 'Premium'
       END AS price_tier
FROM Services
ORDER BY base_price;


SELECT id,
       status,
       CASE status
           WHEN 'open'        THEN 'Новый'
           WHEN 'in_progress' THEN 'В работе'
           WHEN 'done'        THEN 'Готов'
           WHEN 'cancelled'   THEN 'Отменён'
       END AS status_ru,
       opened_at
FROM WorkOrders
ORDER BY CASE status
             WHEN 'in_progress' THEN 1
             WHEN 'open'        THEN 2
             WHEN 'done'        THEN 3
             ELSE 4
         END,
         opened_at;


SELECT u.full_name AS mechanic,
       SUM(CASE WHEN wo.status = 'open'        THEN 1 ELSE 0 END) AS open_cnt,
       SUM(CASE WHEN wo.status = 'in_progress' THEN 1 ELSE 0 END) AS in_progress_cnt,
       SUM(CASE WHEN wo.status = 'done'        THEN 1 ELSE 0 END) AS done_cnt,
       SUM(CASE WHEN wo.status = 'cancelled'   THEN 1 ELSE 0 END) AS cancelled_cnt
FROM Mechanics m
INNER JOIN Users u ON u.id = m.user_id
LEFT JOIN WorkOrders wo ON wo.mechanic_id = m.id
GROUP BY m.id, u.full_name
ORDER BY u.full_name;