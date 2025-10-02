-- Task 2: Schema Implementation in MySQL
-- Telecommunications Provider Database Schema

CREATE DATABASE IF NOT EXISTS telecom_provider;
USE telecom_provider;

-- Drop tables if they exist (in reverse order of dependencies)
DROP TABLE IF EXISTS Equipment_Services;
DROP TABLE IF EXISTS Ticket_Agents;
DROP TABLE IF EXISTS Service_Promotions;
DROP TABLE IF EXISTS Customer_Promotions;
DROP TABLE IF EXISTS Usage_Records;
DROP TABLE IF EXISTS Invoice_Items;
DROP TABLE IF EXISTS Payments;
DROP TABLE IF EXISTS Invoices;
DROP TABLE IF EXISTS Subscriptions;
DROP TABLE IF EXISTS Equipment;
DROP TABLE IF EXISTS Support_Tickets;
DROP TABLE IF EXISTS Services;
DROP TABLE IF EXISTS Customers;
DROP TABLE IF EXISTS Network_Towers;
DROP TABLE IF EXISTS Agents;
DROP TABLE IF EXISTS Promotions;

-- Create main entity tables first (no foreign key dependencies)

-- 1. Customers Table
CREATE TABLE Customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20) NOT NULL,
    address VARCHAR(255) NOT NULL,
    city VARCHAR(100) NOT NULL,
    postal_code VARCHAR(20) NOT NULL,
    customer_type ENUM('Individual', 'Corporate') NOT NULL DEFAULT 'Individual',
    registration_date DATE NOT NULL DEFAULT (CURRENT_DATE),
    status ENUM('Active', 'Inactive', 'Suspended') NOT NULL DEFAULT 'Active',
    INDEX idx_customer_email (email),
    INDEX idx_customer_type (customer_type),
    INDEX idx_customer_status (status)
);

-- 2. Services Table
CREATE TABLE Services (
    service_id INT AUTO_INCREMENT PRIMARY KEY,
    service_name VARCHAR(100) NOT NULL UNIQUE,
    service_type ENUM('Mobile', 'Internet', 'TV', 'Landline', 'Bundle') NOT NULL,
    description TEXT,
    monthly_fee DECIMAL(10,2) NOT NULL CHECK (monthly_fee >= 0),
    setup_fee DECIMAL(10,2) DEFAULT 0.00 CHECK (setup_fee >= 0),
    data_limit INT DEFAULT NULL COMMENT 'Data limit in GB, NULL for unlimited',
    minutes_limit INT DEFAULT NULL COMMENT 'Minutes limit, NULL for unlimited',
    sms_limit INT DEFAULT NULL COMMENT 'SMS limit, NULL for unlimited',
    status ENUM('Active', 'Discontinued') NOT NULL DEFAULT 'Active',
    INDEX idx_service_type (service_type),
    INDEX idx_service_status (status)
);

-- 3. Network Towers Table
CREATE TABLE Network_Towers (
    tower_id INT AUTO_INCREMENT PRIMARY KEY,
    tower_name VARCHAR(100) NOT NULL UNIQUE,
    latitude DECIMAL(10, 8) NOT NULL,
    longitude DECIMAL(11, 8) NOT NULL,
    coverage_radius INT NOT NULL CHECK (coverage_radius > 0) COMMENT 'Coverage radius in meters',
    technology ENUM('2G', '3G', '4G', '5G') NOT NULL,
    capacity INT NOT NULL CHECK (capacity > 0) COMMENT 'Maximum concurrent users',
    status ENUM('Active', 'Maintenance', 'Inactive') NOT NULL DEFAULT 'Active',
    installation_date DATE NOT NULL,
    INDEX idx_tower_location (latitude, longitude),
    INDEX idx_tower_technology (technology),
    INDEX idx_tower_status (status)
);

-- 4. Agents Table
CREATE TABLE Agents (
    agent_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20) NOT NULL,
    department ENUM('Technical', 'Billing', 'Sales', 'General') NOT NULL,
    hire_date DATE NOT NULL,
    status ENUM('Active', 'Inactive', 'On Leave') NOT NULL DEFAULT 'Active',
    supervisor_id INT DEFAULT NULL,
    INDEX idx_agent_department (department),
    INDEX idx_agent_status (status),
    FOREIGN KEY (supervisor_id) REFERENCES Agents(agent_id) ON DELETE SET NULL
);

-- 5. Promotions Table
CREATE TABLE Promotions (
    promotion_id INT AUTO_INCREMENT PRIMARY KEY,
    promotion_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    discount_type ENUM('Percentage', 'Fixed Amount', 'Free Months') NOT NULL,
    discount_value DECIMAL(10,2) NOT NULL CHECK (discount_value >= 0),
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    status ENUM('Active', 'Inactive', 'Expired') NOT NULL DEFAULT 'Active',
    CHECK (end_date >= start_date),
    INDEX idx_promotion_dates (start_date, end_date),
    INDEX idx_promotion_status (status)
);

-- Create tables with foreign key dependencies

-- 6. Subscriptions Table
CREATE TABLE Subscriptions (
    subscription_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    service_id INT NOT NULL,
    start_date DATE NOT NULL DEFAULT (CURRENT_DATE),
    end_date DATE DEFAULT NULL,
    status ENUM('Active', 'Suspended', 'Cancelled', 'Expired') NOT NULL DEFAULT 'Active',
    monthly_discount DECIMAL(5,2) DEFAULT 0.00 CHECK (monthly_discount >= 0),
    notes TEXT,
    CHECK (end_date IS NULL OR end_date >= start_date),
    INDEX idx_subscription_customer (customer_id),
    INDEX idx_subscription_service (service_id),
    INDEX idx_subscription_status (status),
    INDEX idx_subscription_dates (start_date, end_date),
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id) ON DELETE CASCADE,
    FOREIGN KEY (service_id) REFERENCES Services(service_id) ON DELETE RESTRICT
);

-- 7. Equipment Table
CREATE TABLE Equipment (
    equipment_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    equipment_type ENUM('Phone', 'Modem', 'Router', 'Set-Top Box', 'Other') NOT NULL,
    model VARCHAR(100) NOT NULL,
    serial_number VARCHAR(100) UNIQUE NOT NULL,
    purchase_date DATE NOT NULL,
    warranty_end DATE NOT NULL,
    status ENUM('Active', 'Returned', 'Damaged', 'Lost') NOT NULL DEFAULT 'Active',
    CHECK (warranty_end >= purchase_date),
    INDEX idx_equipment_customer (customer_id),
    INDEX idx_equipment_type (equipment_type),
    INDEX idx_equipment_serial (serial_number),
    INDEX idx_equipment_status (status),
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id) ON DELETE CASCADE
);

-- 8. Support Tickets Table
CREATE TABLE Support_Tickets (
    ticket_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    subject VARCHAR(200) NOT NULL,
    description TEXT NOT NULL,
    priority ENUM('Low', 'Medium', 'High', 'Critical') NOT NULL DEFAULT 'Medium',
    status ENUM('Open', 'In Progress', 'Resolved', 'Closed') NOT NULL DEFAULT 'Open',
    created_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    resolved_date DATETIME DEFAULT NULL,
    assigned_agent INT DEFAULT NULL,
    CHECK (resolved_date IS NULL OR resolved_date >= created_date),
    INDEX idx_ticket_customer (customer_id),
    INDEX idx_ticket_status (status),
    INDEX idx_ticket_priority (priority),
    INDEX idx_ticket_agent (assigned_agent),
    INDEX idx_ticket_created (created_date),
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id) ON DELETE CASCADE,
    FOREIGN KEY (assigned_agent) REFERENCES Agents(agent_id) ON DELETE SET NULL
);

-- 9. Invoices Table
CREATE TABLE Invoices (
    invoice_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    invoice_date DATE NOT NULL DEFAULT (CURRENT_DATE),
    due_date DATE NOT NULL,
    total_amount DECIMAL(12,2) NOT NULL CHECK (total_amount >= 0),
    tax_amount DECIMAL(12,2) NOT NULL DEFAULT 0.00 CHECK (tax_amount >= 0),
    status ENUM('Draft', 'Sent', 'Paid', 'Overdue', 'Cancelled') NOT NULL DEFAULT 'Draft',
    payment_date DATE DEFAULT NULL,
    CHECK (due_date >= invoice_date),
    INDEX idx_invoice_customer (customer_id),
    INDEX idx_invoice_status (status),
    INDEX idx_invoice_dates (invoice_date, due_date),
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id) ON DELETE CASCADE
);

-- 10. Invoice Items Table
CREATE TABLE Invoice_Items (
    item_id INT AUTO_INCREMENT PRIMARY KEY,
    invoice_id INT NOT NULL,
    subscription_id INT DEFAULT NULL,
    description VARCHAR(255) NOT NULL,
    quantity INT NOT NULL DEFAULT 1 CHECK (quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0),
    total_price DECIMAL(12,2) NOT NULL CHECK (total_price >= 0),
    period_start DATE DEFAULT NULL,
    period_end DATE DEFAULT NULL,
    CHECK (period_end IS NULL OR period_start IS NULL OR period_end >= period_start),
    INDEX idx_item_invoice (invoice_id),
    INDEX idx_item_subscription (subscription_id),
    FOREIGN KEY (invoice_id) REFERENCES Invoices(invoice_id) ON DELETE CASCADE,
    FOREIGN KEY (subscription_id) REFERENCES Subscriptions(subscription_id) ON DELETE SET NULL
);

-- 11. Payments Table
CREATE TABLE Payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    invoice_id INT NOT NULL,
    payment_date DATE NOT NULL DEFAULT (CURRENT_DATE),
    amount DECIMAL(12,2) NOT NULL CHECK (amount > 0),
    payment_method ENUM('Credit Card', 'Bank Transfer', 'Cash', 'Check', 'PayPal', 'Other') NOT NULL,
    transaction_id VARCHAR(100) UNIQUE DEFAULT NULL,
    status ENUM('Pending', 'Completed', 'Failed', 'Refunded') NOT NULL DEFAULT 'Pending',
    notes TEXT,
    INDEX idx_payment_invoice (invoice_id),
    INDEX idx_payment_date (payment_date),
    INDEX idx_payment_status (status),
    INDEX idx_payment_transaction (transaction_id),
    FOREIGN KEY (invoice_id) REFERENCES Invoices(invoice_id) ON DELETE CASCADE
);

-- 12. Usage Records Table
CREATE TABLE Usage_Records (
    usage_id INT AUTO_INCREMENT PRIMARY KEY,
    subscription_id INT NOT NULL,
    tower_id INT DEFAULT NULL,
    usage_date DATE NOT NULL DEFAULT (CURRENT_DATE),
    data_used DECIMAL(10,3) DEFAULT 0.000 CHECK (data_used >= 0) COMMENT 'Data used in GB',
    minutes_used INT DEFAULT 0 CHECK (minutes_used >= 0),
    sms_sent INT DEFAULT 0 CHECK (sms_sent >= 0),
    roaming_charges DECIMAL(8,2) DEFAULT 0.00 CHECK (roaming_charges >= 0),
    INDEX idx_usage_subscription (subscription_id),
    INDEX idx_usage_tower (tower_id),
    INDEX idx_usage_date (usage_date),
    INDEX idx_usage_composite (subscription_id, usage_date),
    FOREIGN KEY (subscription_id) REFERENCES Subscriptions(subscription_id) ON DELETE CASCADE,
    FOREIGN KEY (tower_id) REFERENCES Network_Towers(tower_id) ON DELETE SET NULL
);

-- Create Many-to-Many Junction Tables

-- 13. Customer Promotions Junction Table
CREATE TABLE Customer_Promotions (
    customer_id INT NOT NULL,
    promotion_id INT NOT NULL,
    applied_date DATE NOT NULL DEFAULT (CURRENT_DATE),
    expiry_date DATE DEFAULT NULL,
    status ENUM('Active', 'Expired', 'Cancelled') NOT NULL DEFAULT 'Active',
    PRIMARY KEY (customer_id, promotion_id),
    CHECK (expiry_date IS NULL OR expiry_date >= applied_date),
    INDEX idx_cp_customer (customer_id),
    INDEX idx_cp_promotion (promotion_id),
    INDEX idx_cp_status (status),
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id) ON DELETE CASCADE,
    FOREIGN KEY (promotion_id) REFERENCES Promotions(promotion_id) ON DELETE CASCADE
);

-- 14. Service Promotions Junction Table
CREATE TABLE Service_Promotions (
    service_id INT NOT NULL,
    promotion_id INT NOT NULL,
    effective_date DATE NOT NULL DEFAULT (CURRENT_DATE),
    end_date DATE DEFAULT NULL,
    discount_amount DECIMAL(10,2) DEFAULT NULL CHECK (discount_amount >= 0),
    PRIMARY KEY (service_id, promotion_id),
    CHECK (end_date IS NULL OR end_date >= effective_date),
    INDEX idx_sp_service (service_id),
    INDEX idx_sp_promotion (promotion_id),
    FOREIGN KEY (service_id) REFERENCES Services(service_id) ON DELETE CASCADE,
    FOREIGN KEY (promotion_id) REFERENCES Promotions(promotion_id) ON DELETE CASCADE
);

-- 15. Ticket Agents Junction Table
CREATE TABLE Ticket_Agents (
    ticket_id INT NOT NULL,
    agent_id INT NOT NULL,
    assigned_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    role ENUM('Primary', 'Secondary', 'Consultant') NOT NULL DEFAULT 'Primary',
    hours_worked DECIMAL(5,2) DEFAULT 0.00 CHECK (hours_worked >= 0),
    PRIMARY KEY (ticket_id, agent_id),
    INDEX idx_ta_ticket (ticket_id),
    INDEX idx_ta_agent (agent_id),
    INDEX idx_ta_role (role),
    FOREIGN KEY (ticket_id) REFERENCES Support_Tickets(ticket_id) ON DELETE CASCADE,
    FOREIGN KEY (agent_id) REFERENCES Agents(agent_id) ON DELETE CASCADE
);

-- 16. Equipment Services Junction Table
CREATE TABLE Equipment_Services (
    equipment_id INT NOT NULL,
    service_id INT NOT NULL,
    compatibility_date DATE NOT NULL DEFAULT (CURRENT_DATE),
    configuration_notes TEXT,
    PRIMARY KEY (equipment_id, service_id),
    INDEX idx_es_equipment (equipment_id),
    INDEX idx_es_service (service_id),
    FOREIGN KEY (equipment_id) REFERENCES Equipment(equipment_id) ON DELETE CASCADE,
    FOREIGN KEY (service_id) REFERENCES Services(service_id) ON DELETE CASCADE
);

-- Add performance optimization indexes
-- Additional composite indexes for common query patterns

CREATE INDEX idx_subscription_customer_status ON Subscriptions(customer_id, status);
CREATE INDEX idx_invoice_customer_status ON Invoices(customer_id, status);
CREATE INDEX idx_usage_subscription_date ON Usage_Records(subscription_id, usage_date DESC);
CREATE INDEX idx_ticket_customer_status ON Support_Tickets(customer_id, status);

-- Comments and documentation
ALTER TABLE Customers COMMENT = 'Stores customer information including individual and corporate clients';
ALTER TABLE Services COMMENT = 'Telecommunications services offered by the provider';
ALTER TABLE Subscriptions COMMENT = 'Customer subscriptions to services with billing periods';
ALTER TABLE Invoices COMMENT = 'Customer billing invoices and payment tracking';
ALTER TABLE Usage_Records COMMENT = 'Tracks customer usage of data, minutes, and SMS';
ALTER TABLE Support_Tickets COMMENT = 'Customer support requests and issue tracking';
ALTER TABLE Network_Towers COMMENT = 'Cell tower infrastructure and coverage information';
ALTER TABLE Equipment COMMENT = 'Customer premise equipment tracking';
ALTER TABLE Agents COMMENT = 'Customer service and support staff';
ALTER TABLE Promotions COMMENT = 'Marketing promotions and discount campaigns';

