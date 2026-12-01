
-- 1. Users

CREATE TABLE Users (
    id SERIAL,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(150) NOT NULL,
    phone VARCHAR(20) UNIQUE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
	created_at TIMESTAMP NOT NULL DEFAULT now(),
	last_login_at TIMESTAMP,

	PRIMARY KEY (id)
);

-- 2. Roles

CREATE TABLE Roles (
	id SERIAL,
	name VARCHAR(50) UNIQUE NOT NULL,
	description TEXT DEFAULT NULL,
    
	PRIMARY KEY (id)
);

-- 3. UserRoles

CREATE TABLE UserRoles (
	user_id INT,
	role_id INT,
	assigned_at TIMESTAMP NOT NULL DEFAULT now(),

	PRIMARY KEY (user_id, role_id),
	FOREIGN KEY (user_id) REFERENCES Users (id),
	FOREIGN KEY (role_id) REFERENCES Roles (id)
);

-- 4. ActionLog

CREATE TABLE ActionLog (
	id BIGSERIAL,
	user_id INT NOT NULL,
	action_type VARCHAR(50) NOT NULL,
	entity_name VARCHAR(50) NOT NULL,
	entity_id INT,
	details TEXT,
	ip_address VARCHAR(45),
	created_at TIMESTAMP NOT NULL DEFAULT now(),
	
	PRIMARY KEY (id),
	FOREIGN KEY (user_id) REFERENCES Users (id),
	CONSTRAINT chk_action_type
		CHECK (action_type IN (
			'LOGIN', 'CREATE', 'UPDATE', 'DELETE'
		))
);

-- 5. Сlients

CREATE TABLE Clients (
    id SERIAL,
    user_id INT UNIQUE NOT NULL,
    address VARCHAR(255),
    discount_percent DECIMAL(4, 2) DEFAULT 0.0,
    registered_at DATE NOT NULL DEFAULT current_date,

    PRIMARY KEY (id),
    FOREIGN KEY (user_id) REFERENCES Users (id)
);

-- 6. Vehicles

CREATE TABLE Vehicles (
    id SERIAL,
    client_id INT NOT NULL,
    make VARCHAR(50) NOT NULL,
    model VARCHAR(50) NOT NULL,
    year SMALLINT NOT NULL,
    vin VARCHAR(17) UNIQUE NOT NULL,
    license_plate VARCHAR(15) UNIQUE NOT NULL,
    mileage INT NOT NULL DEFAULT 0,

    PRIMARY KEY (id),
    FOREIGN KEY (client_id) REFERENCES Clients (id),
    CONSTRAINT chk_vehicle_year
        CHECK (year >= 1950)
);

-- 7. Mechanics

CREATE TABLE Mechanics (
    id SERIAL,
    user_id INT UNIQUE NOT NULL,
    specialization VARCHAR(100),
    hire_date DATE NOT NULL,
    hourly_rate DECIMAL(8, 2) NOT NULL,

    PRIMARY KEY (id),
    FOREIGN KEY (user_id) REFERENCES Users (id)
);

-- 8. Services

CREATE TABLE Services (
    id SERIAL,
    name VARCHAR(100) NOT NULL,
    category VARCHAR(50),
    base_price DECIMAL(10, 2) NOT NULL,
    standard_duration_minutes INT NOT NULL,

    PRIMARY KEY (id),
    CONSTRAINT chk_base_price
        CHECK (base_price >= 0)
);

-- 10. Suppliers

CREATE TABLE Suppliers (
    id SERIAL,
    name VARCHAR(150) NOT NULL,
    contact_phone VARCHAR(20),
    contact_email VARCHAR(255),
    address VARCHAR(255),

    PRIMARY KEY (id)
);

-- 9. Parts

CREATE TABLE Parts (
    id SERIAL,
    supplier_id INT NOT NULL,
    name VARCHAR(150) NOT NULL,
    article_number VARCHAR(50) UNIQUE NOT NULL,
    unit_price DECIMAL(10, 2) NOT NULL,
    stock_quantity INT NOT NULL DEFAULT 0,

    PRIMARY KEY(id),
    FOREIGN KEY (supplier_id) REFERENCES Suppliers (id),
    CONSTRAINT chk_stock_quantity 
        CHECK (stock_quantity >= 0)
);

-- 11. WorkOrders

CREATE TABLE WorkOrders (
    id SERIAL,
    vehicle_id INT NOT NULL,
    mechanic_id INT NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'open',
    opened_at TIMESTAMP NOT NULL DEFAULT now(),
    closed_at TIMESTAMP,
    total_cost DECIMAL(10, 2),

    PRIMARY KEY (id),

    FOREIGN KEY (vehicle_id) REFERENCES Vehicles (id),
    FOREIGN KEY (mechanic_id) REFERENCES Mechanics (id),

    CONSTRAINT chk_work_order_status
        CHECK (status IN (
            'open', 'in_progress', 'done', 'cancelled'
        ))
);

-- 12. WorkOrderServices

CREATE TABLE WorkOrderServices (
    id SERIAL,
    work_order_id INT NOT NULL,
    service_id INT NOT NULL,
    quantity SMALLINT NOT NULL DEFAULT 1,
    price_at_order DECIMAL(10, 2) NOT NULL,

    PRIMARY KEY (id),
    FOREIGN KEY (work_order_id) REFERENCES WorkOrders (id),
    FOREIGN KEY (service_id) REFERENCES Services (id)
);

-- 13. WorkOrderParts

CREATE TABLE WorkOrderParts (
    id SERIAL,
    work_order_id INT NOT NULL,
    part_id INT NOT NULL,
    quantity SMALLINT NOT NULL,
    price_at_order DECIMAL(10, 2) NOT NULL,

    PRIMARY KEY (id),
    FOREIGN KEY (work_order_id) REFERENCES WorkOrders (id),
    FOREIGN KEY (part_id) REFERENCES Parts (id),
    CONSTRAINT chk_work_order_parts_quantity
        CHECK (quantity > 0)
);

-- 14. Payment

CREATE TABLE Payment (
    id SERIAL,
    work_order_id INT UNIQUE NOT NULL,
    issued_at TIMESTAMP NOT NULL DEFAULT now(),
    amount_due DECIMAL(10, 2) NOT NULL,
    payment_status VARCHAR(20) NOT NULL DEFAULT 'unpaid',
    paid_at TIMESTAMP,

    PRIMARY KEY (id),
    FOREIGN KEY (work_order_id) REFERENCES WorkOrders (id),
    CONSTRAINT chk_payment_status
        CHECK (payment_status IN (
            'unpaid', 'paid', 'partial'
        ))
);