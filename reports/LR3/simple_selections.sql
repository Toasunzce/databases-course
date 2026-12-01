
-- 1. READ

SELECT *
FROM Clients;

-- 2. READ SELECT

SELECT *
FROM Vehicles
WHERE client_id = 1;

-- 3. CREATE

INSERT INTO Services (
    name,
    category,
    base_price,
    standard_duration_minutes
)
VALUES (
    'Tire Replacement',
    'Maintenance',
    100.00,
    60
);

-- 4. UPDATE

UPDATE Services
SET base_price = 110.00
WHERE id = 7;

-- 5. UPDATE

UPDATE WorkOrders
SET status = 'done',
    closed_at = now()
WHERE id = 4;

-- 6. DELETE

DELETE FROM WorkOrders
WHERE id = 5
  AND status = 'cancelled';