-- 1. Users

INSERT INTO Users (
    email,
    password_hash,
    full_name,
    phone,
    is_active,
    created_at,
    last_login_at
)
VALUES
    ('john.smith@example.com', 'hash_001', 'John Smith', '+12025550101', TRUE, '2025-01-10 09:15:00', '2026-09-20 08:30:00'),
    ('emily.johnson@example.com', 'hash_002', 'Emily Johnson', '+12025550102', TRUE, '2025-02-14 11:20:00', '2026-09-19 17:45:00'),
    ('michael.brown@example.com', 'hash_003', 'Michael Brown', '+12025550103', TRUE, '2025-03-05 14:10:00', '2026-09-18 10:15:00'),
    ('david.wilson@example.com', 'hash_004', 'David Wilson', '+12025550104', TRUE, '2025-04-22 08:40:00', '2026-09-21 09:00:00'),
    ('james.taylor@example.com', 'hash_005', 'James Taylor', '+12025550105', TRUE, '2025-05-18 16:30:00', '2026-09-20 13:20:00'),
    ('olivia.martin@example.com', 'hash_006', 'Olivia Martin', '+12025550106', TRUE, '2025-06-12 12:00:00', NULL),
    ('daniel.anderson@example.com', 'hash_007', 'Daniel Anderson', '+12025550107', FALSE, '2025-07-01 10:25:00', '2026-08-15 15:10:00'),
    ('sophia.thomas@example.com', 'hash_008', 'Sophia Thomas', '+12025550108', TRUE, '2025-08-09 09:50:00', '2026-09-21 11:35:00');

-- 2. Roles

INSERT INTO Roles (
    name,
    description
)
VALUES
    ('Admin', 'Full access to the system'),
    ('Manager', 'Manages workshop operations and employees'),
    ('Mechanic', 'Performs vehicle maintenance and repairs'),
    ('Client', 'Regular workshop customer');

-- 3. UserRoles

INSERT INTO UserRoles (
    user_id,
    role_id,
    assigned_at
)
VALUES
    (1, 1, '2025-01-10 09:20:00'),
    (2, 4, '2025-02-14 11:25:00'),
    (3, 4, '2025-03-05 14:15:00'),
    (4, 3, '2025-04-22 08:45:00'),
    (5, 3, '2025-05-18 16:35:00'),
    (6, 3, '2025-06-12 12:05:00'),
    (7, 2, '2025-07-01 10:30:00'),
    (8, 4, '2025-08-09 09:55:00');

-- 4. ActionLog

INSERT INTO ActionLog (
    user_id,
    action_type,
    entity_name,
    entity_id,
    details,
    ip_address,
    created_at
)
VALUES
    (1, 'LOGIN', 'Users', 1, 'Administrator logged in', '192.168.1.10', '2026-09-20 08:30:00'),
    (2, 'LOGIN', 'Users', 2, 'Client logged in', '192.168.1.11', '2026-09-19 17:45:00'),
    (1, 'CREATE', 'WorkOrders', 1, 'Created a new work order', '192.168.1.10', '2026-09-20 09:10:00'),
    (7, 'UPDATE', 'Mechanics', 3, 'Updated mechanic information', '192.168.1.15', '2026-09-20 10:20:00'),
    (1, 'DELETE', 'Vehicles', 5, 'Removed vehicle record', '192.168.1.10', '2026-09-20 14:00:00');

-- 5. Clients

INSERT INTO Clients (
    user_id,
    address,
    discount_percent,
    registered_at
)
VALUES
    (2, '125 Main Street, New York', 5.00, '2025-02-14'),
    (3, '48 Oak Avenue, Chicago', 0.00, '2025-03-05'),
    (8, '72 Pine Road, Boston', 10.00, '2025-08-09');

-- 6. Vehicles

INSERT INTO Vehicles (
    client_id,
    make,
    model,
    year,
    vin,
    license_plate,
    mileage
)
VALUES
    (1, 'Toyota', 'Camry', 2020, '1HGBH41JXMN109186', 'NYC-4821', 45200),
    (1, 'Honda', 'Civic', 2018, '2HGFC2F59JH123456', 'NYC-7352', 68400),
    (2, 'Ford', 'Focus', 2019, '1FADP3F23KL234567', 'CHI-1845', 52100),
    (2, 'BMW', '3 Series', 2021, 'WBA5R1C00MFM34567', 'CHI-9284', 31700),
    (3, 'Volkswagen', 'Golf', 2017, 'WVWZZZAUZHW345678', 'BOS-5623', 79300);

-- 7. Mechanics

INSERT INTO Mechanics (
    user_id,
    specialization,
    hire_date,
    hourly_rate
)
VALUES
    (4, 'Engine and Transmission', '2023-03-15', 25.00),
    (5, 'Brake Systems', '2022-08-10', 28.50),
    (6, 'Electrical Systems', '2024-01-20', 24.00);

-- 8. Services 

INSERT INTO Services (
    name,
    category,
    base_price,
    standard_duration_minutes
)
VALUES
    ('Engine Oil Change', 'Maintenance', 45.00, 40),
    ('Brake Pad Replacement', 'Brakes', 120.00, 90),
    ('Wheel Alignment', 'Suspension', 80.00, 60),
    ('Battery Replacement', 'Electrical', 150.00, 45),
    ('Engine Diagnostics', 'Diagnostics', 70.00, 60),
    ('Air Filter Replacement', 'Maintenance', 35.00, 30);

-- 10. Suppliers

INSERT INTO Suppliers (
    name,
    contact_phone,
    contact_email,
    address
)
VALUES
    ('AutoParts Direct', '+12025550201', 'sales@autopartsdirect.com', '15 Industrial Road, New York'),
    ('Motor Supply Co.', '+12025550202', 'contact@motorsupply.com', '28 Factory Avenue, Chicago'),
    ('CarTech Distribution', '+12025550203', 'orders@cartech.com', '42 Service Street, Boston');

-- 9. Parts

INSERT INTO Parts (
    supplier_id,
    name,
    article_number,
    unit_price,
    stock_quantity
)
VALUES
    (1, 'Oil Filter', 'OF-001', 15.50, 25),
    (1, 'Air Filter', 'AF-002', 22.00, 18),
    (2, 'Front Brake Pads', 'BP-003', 65.90, 12),
    (2, 'Brake Disc', 'BD-004', 85.00, 8),
    (3, 'Spark Plug', 'SP-005', 12.75, 40),
    (3, 'Alternator Belt', 'AB-006', 35.50, 10);

-- 11. WorkOrders

INSERT INTO WorkOrders (
    vehicle_id,
    mechanic_id,
    status,
    opened_at,
    closed_at,
    total_cost
)
VALUES
    (1, 1, 'done', '2026-09-15 09:00:00', '2026-09-15 11:00:00', 75.00),
    (2, 2, 'in_progress', '2026-09-18 10:30:00', NULL, 185.90),
    (3, 1, 'done', '2026-09-17 13:00:00', '2026-09-17 15:00:00', 155.00),
    (4, 3, 'open', '2026-09-21 09:30:00', NULL, NULL),
    (5, 2, 'cancelled', '2026-09-19 14:00:00', '2026-09-19 14:30:00', 0.00);

-- 12. WorkOrderServices

INSERT INTO WorkOrderServices (
    work_order_id,
    service_id,
    quantity,
    price_at_order
)
VALUES
    (1, 1, 1, 45.00),
    (2, 2, 1, 120.00),
    (2, 3, 1, 80.00),
    (3, 4, 1, 150.00),
    (4, 5, 1, 70.00),
    (5, 1, 1, 45.00);

-- 13. WorkOrderParts

INSERT INTO WorkOrderParts (
    work_order_id,
    part_id,
    quantity,
    price_at_order
)
VALUES
    (1, 1, 1, 15.50),
    (2, 3, 1, 65.90),
    (3, 4, 1, 85.00),
    (3, 5, 4, 12.75),
    (4, 6, 1, 35.50);

-- 14. Payment

INSERT INTO Payment (
    work_order_id,
    issued_at,
    amount_due,
    payment_status,
    paid_at
)
VALUES
    (1, '2026-09-15 11:10:00', 75.00, 'paid', '2026-09-15 11:20:00'),
    (2, '2026-09-18 10:40:00', 185.90, 'partial', NULL),
    (3, '2026-09-17 15:10:00', 155.00, 'paid', '2026-09-17 15:20:00'),
    (4, '2026-09-21 10:00:00', 70.00, 'unpaid', NULL);