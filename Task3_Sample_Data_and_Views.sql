-- Task 3: Sample Data and View Creation
-- Telecommunications Provider Database - Sample Data

USE telecom_provider;

-- Insert sample data into main tables

-- 1. Insert Customers
INSERT INTO Customers (first_name, last_name, email, phone, address, city, postal_code, customer_type, registration_date, status) VALUES
('John', 'Smith', 'john.smith@email.com', '+1-555-0101', '123 Main St', 'New York', '10001', 'Individual', '2024-01-15', 'Active'),
('Sarah', 'Johnson', 'sarah.johnson@email.com', '+1-555-0102', '456 Oak Ave', 'Los Angeles', '90001', 'Individual', '2024-02-20', 'Active'),
('Michael', 'Brown', 'michael.brown@email.com', '+1-555-0103', '789 Pine St', 'Chicago', '60601', 'Individual', '2024-03-10', 'Active'),
('TechCorp Solutions', 'Admin', 'admin@techcorp.com', '+1-555-0104', '100 Business Blvd', 'San Francisco', '94101', 'Corporate', '2024-01-05', 'Active'),
('DataSync Inc', 'Manager', 'manager@datasync.com', '+1-555-0105', '200 Enterprise Way', 'Seattle', '98101', 'Corporate', '2024-02-01', 'Active'),
('Emily', 'Davis', 'emily.davis@email.com', '+1-555-0106', '321 Elm St', 'Boston', '02101', 'Individual', '2024-04-05', 'Active'),
('Robert', 'Wilson', 'robert.wilson@email.com', '+1-555-0107', '654 Maple Ave', 'Miami', '33101', 'Individual', '2024-05-12', 'Suspended'),
('GlobalTech Ltd', 'Contact', 'contact@globaltech.com', '+1-555-0108', '500 Corporate Dr', 'Austin', '73301', 'Corporate', '2024-03-20', 'Active'),
('Lisa', 'Anderson', 'lisa.anderson@email.com', '+1-555-0109', '987 Cedar Ln', 'Denver', '80201', 'Individual', '2024-06-08', 'Active'),
('Mark', 'Taylor', 'mark.taylor@email.com', '+1-555-0110', '147 Birch St', 'Portland', '97201', 'Individual', '2024-07-15', 'Active');

-- 2. Insert Services
INSERT INTO Services (service_name, service_type, description, monthly_fee, setup_fee, data_limit, minutes_limit, sms_limit, status) VALUES
('Basic Mobile Plan', 'Mobile', 'Basic mobile service with limited data and minutes', 29.99, 25.00, 2, 300, 100, 'Active'),
('Premium Mobile Plan', 'Mobile', 'Premium mobile service with unlimited data and minutes', 79.99, 25.00, NULL, NULL, NULL, 'Active'),
('High-Speed Internet', 'Internet', 'Fiber optic internet service up to 1Gbps', 59.99, 99.99, NULL, NULL, NULL, 'Active'),
('Digital TV Package', 'TV', 'Digital cable TV with 200+ channels', 49.99, 50.00, NULL, NULL, NULL, 'Active'),
('Landline Service', 'Landline', 'Traditional landline phone service', 19.99, 15.00, NULL, NULL, NULL, 'Active'),
('Complete Bundle', 'Bundle', 'Internet + TV + Mobile bundle package', 129.99, 149.99, NULL, NULL, NULL, 'Active'),
('Business Mobile', 'Mobile', 'Corporate mobile service with priority support', 45.99, 0.00, 10, 1000, 500, 'Active'),
('Enterprise Internet', 'Internet', 'Dedicated business internet with SLA', 199.99, 299.99, NULL, NULL, NULL, 'Active'),
('Student Mobile', 'Mobile', 'Discounted mobile plan for students', 19.99, 0.00, 1, 200, 50, 'Active'),
('Legacy Plan', 'Mobile', 'Older mobile plan no longer offered', 39.99, 25.00, 5, 500, 200, 'Discontinued');

-- 3. Insert Network Towers
INSERT INTO Network_Towers (tower_name, latitude, longitude, coverage_radius, technology, capacity, status, installation_date) VALUES
('NYC-Tower-001', 40.7128, -74.0060, 5000, '5G', 1000, 'Active', '2023-06-15'),
('LA-Tower-001', 34.0522, -118.2437, 4500, '5G', 800, 'Active', '2023-08-20'),
('CHI-Tower-001', 41.8781, -87.6298, 4000, '4G', 600, 'Active', '2022-12-10'),
('SF-Tower-001', 37.7749, -122.4194, 5500, '5G', 1200, 'Active', '2023-09-05'),
('SEA-Tower-001', 47.6062, -122.3321, 4200, '4G', 700, 'Maintenance', '2023-01-18'),
('BOS-Tower-001', 42.3601, -71.0589, 3800, '4G', 500, 'Active', '2022-11-25'),
('MIA-Tower-001', 25.7617, -80.1918, 4800, '5G', 900, 'Active', '2023-07-12'),
('AUS-Tower-001', 30.2672, -97.7431, 4100, '4G', 650, 'Active', '2023-03-30'),
('DEN-Tower-001', 39.7392, -104.9903, 4400, '4G', 750, 'Active', '2023-04-22'),
('POR-Tower-001', 45.5152, -122.6784, 3900, '4G', 550, 'Active', '2023-02-14');

-- 4. Insert Agents
INSERT INTO Agents (first_name, last_name, email, phone, department, hire_date, status, supervisor_id) VALUES
('Alice', 'Manager', 'alice.manager@telecom.com', '+1-555-1001', 'Technical', '2022-01-10', 'Active', NULL),
('Bob', 'Technical', 'bob.technical@telecom.com', '+1-555-1002', 'Technical', '2022-03-15', 'Active', 1),
('Carol', 'Billing', 'carol.billing@telecom.com', '+1-555-1003', 'Billing', '2022-02-20', 'Active', NULL),
('Dave', 'Sales', 'dave.sales@telecom.com', '+1-555-1004', 'Sales', '2022-05-08', 'Active', NULL),
('Eve', 'Support', 'eve.support@telecom.com', '+1-555-1005', 'General', '2022-04-12', 'Active', 1),
('Frank', 'Senior', 'frank.senior@telecom.com', '+1-555-1006', 'Technical', '2021-11-30', 'Active', NULL),
('Grace', 'Helper', 'grace.helper@telecom.com', '+1-555-1007', 'Billing', '2022-06-18', 'Active', 3),
('Henry', 'Lead', 'henry.lead@telecom.com', '+1-555-1008', 'Sales', '2021-09-22', 'Active', NULL),
('Ivy', 'Junior', 'ivy.junior@telecom.com', '+1-555-1009', 'General', '2023-01-15', 'Active', 5),
('Jack', 'Specialist', 'jack.specialist@telecom.com', '+1-555-1010', 'Technical', '2022-08-05', 'On Leave', 6);

-- 5. Insert Promotions
INSERT INTO Promotions (promotion_name, description, discount_type, discount_value, start_date, end_date, status) VALUES
('New Customer 50% Off', 'First month 50% discount for new customers', 'Percentage', 50.00, '2024-01-01', '2024-12-31', 'Active'),
('Student Discount', '20% ongoing discount for students', 'Percentage', 20.00, '2024-01-01', '2024-12-31', 'Active'),
('Bundle Savings', '$20 off monthly bundle packages', 'Fixed Amount', 20.00, '2024-03-01', '2024-06-30', 'Expired'),
('Summer Special', 'Free installation for internet services', 'Fixed Amount', 99.99, '2024-06-01', '2024-08-31', 'Expired'),
('Corporate Rate', '15% discount for business accounts', 'Percentage', 15.00, '2024-01-01', '2024-12-31', 'Active'),
('Loyalty Reward', '3 months free after 12 months of service', 'Free Months', 3.00, '2024-01-01', '2024-12-31', 'Active'),
('Holiday Special', '$30 off setup fees', 'Fixed Amount', 30.00, '2024-11-01', '2024-12-31', 'Active'),
('Upgrade Incentive', '25% off premium plans for existing customers', 'Percentage', 25.00, '2024-09-01', '2024-11-30', 'Active');

-- 6. Insert Subscriptions
INSERT INTO Subscriptions (customer_id, service_id, start_date, end_date, status, monthly_discount, notes) VALUES
(1, 2, '2024-01-15', NULL, 'Active', 0.00, 'Premium mobile plan'),
(1, 3, '2024-01-20', NULL, 'Active', 5.00, 'Internet service with discount'),
(2, 1, '2024-02-20', NULL, 'Active', 0.00, 'Basic mobile plan'),
(3, 6, '2024-03-10', NULL, 'Active', 20.00, 'Bundle package with promotion'),
(4, 7, '2024-01-05', NULL, 'Active', 0.00, 'Business mobile service'),
(4, 8, '2024-01-05', NULL, 'Active', 0.00, 'Enterprise internet'),
(5, 7, '2024-02-01', NULL, 'Active', 6.90, 'Corporate rate discount'),
(6, 9, '2024-04-05', NULL, 'Active', 4.00, 'Student discount applied'),
(7, 1, '2024-05-12', '2024-06-01', 'Cancelled', 0.00, 'Cancelled due to payment issues'),
(8, 6, '2024-03-20', NULL, 'Active', 20.00, 'Corporate bundle package'),
(9, 2, '2024-06-08', NULL, 'Active', 0.00, 'Premium mobile'),
(10, 4, '2024-07-15', NULL, 'Active', 0.00, 'TV package');

-- 7. Insert Equipment
INSERT INTO Equipment (customer_id, equipment_type, model, serial_number, purchase_date, warranty_end, status) VALUES
(1, 'Phone', 'iPhone 14 Pro', 'IPH14P001', '2024-01-15', '2025-01-15', 'Active'),
(1, 'Modem', 'Netgear CM1000', 'NG-CM1000-001', '2024-01-20', '2026-01-20', 'Active'),
(2, 'Phone', 'Samsung Galaxy S23', 'SGS23-002', '2024-02-20', '2025-02-20', 'Active'),
(3, 'Router', 'Cisco ISR4321', 'CSC-4321-003', '2024-03-10', '2027-03-10', 'Active'),
(3, 'Set-Top Box', 'Arris VIP2262', 'ARR-2262-004', '2024-03-10', '2026-03-10', 'Active'),
(4, 'Phone', 'iPhone 14 Pro Max', 'IPH14PM005', '2024-01-05', '2025-01-05', 'Active'),
(5, 'Phone', 'Google Pixel 7', 'GPL7-006', '2024-02-01', '2025-02-01', 'Active'),
(6, 'Phone', 'iPhone SE', 'IPHSE-007', '2024-04-05', '2025-04-05', 'Active'),
(8, 'Router', 'Ubiquiti Dream Machine', 'UBI-DM-008', '2024-03-20', '2027-03-20', 'Active'),
(9, 'Phone', 'OnePlus 11', 'OP11-009', '2024-06-08', '2025-06-08', 'Active');

-- 8. Insert Support Tickets
INSERT INTO Support_Tickets (customer_id, subject, description, priority, status, created_date, resolved_date, assigned_agent) VALUES
(1, 'Slow internet speed', 'Internet connection is slower than advertised speed', 'Medium', 'Resolved', '2024-08-15 10:30:00', '2024-08-16 14:20:00', 2),
(2, 'Cannot make calls', 'Phone shows no signal, cannot make or receive calls', 'High', 'Resolved', '2024-08-20 09:15:00', '2024-08-20 15:45:00', 2),
(3, 'Billing discrepancy', 'Charged for services not subscribed to', 'Medium', 'Resolved', '2024-08-25 11:00:00', '2024-08-26 10:30:00', 3),
(4, 'Network outage', 'Complete network outage affecting all services', 'Critical', 'Resolved', '2024-09-01 08:45:00', '2024-09-01 12:15:00', 1),
(5, 'Equipment replacement', 'Router stopped working, needs replacement', 'Medium', 'In Progress', '2024-09-10 14:20:00', NULL, 2),
(6, 'Plan upgrade question', 'Want to understand upgrade options and pricing', 'Low', 'Open', '2024-09-15 16:30:00', NULL, 4),
(7, 'Service cancellation', 'Request to cancel all services due to relocation', 'Low', 'Resolved', '2024-05-30 13:10:00', '2024-06-01 09:20:00', 5),
(8, 'Data overage charges', 'Unexpected data charges on corporate account', 'Medium', 'In Progress', '2024-09-20 10:45:00', NULL, 3),
(9, 'New service setup', 'Need assistance setting up new premium mobile service', 'Low', 'Resolved', '2024-06-10 12:00:00', '2024-06-11 16:30:00', 5),
(10, 'TV channels missing', 'Several TV channels not available in package', 'Medium', 'Open', '2024-09-25 11:15:00', NULL, 1);

-- 9. Insert Invoices
INSERT INTO Invoices (customer_id, invoice_date, due_date, total_amount, tax_amount, status, payment_date) VALUES
(1, '2024-08-01', '2024-08-31', 145.98, 13.27, 'Paid', '2024-08-15'),
(2, '2024-08-01', '2024-08-31', 32.39, 2.94, 'Paid', '2024-08-20'),
(3, '2024-08-01', '2024-08-31', 119.99, 10.91, 'Paid', '2024-08-25'),
(4, '2024-08-01', '2024-08-31', 245.98, 22.36, 'Paid', '2024-08-18'),
(5, '2024-08-01', '2024-08-31', 39.09, 3.56, 'Paid', '2024-08-22'),
(6, '2024-08-01', '2024-08-31', 17.59, 1.60, 'Paid', '2024-08-28'),
(8, '2024-08-01', '2024-08-31', 119.99, 10.91, 'Paid', '2024-08-19'),
(9, '2024-09-01', '2024-09-30', 86.39, 7.85, 'Sent', NULL),
(10, '2024-09-01', '2024-09-30', 53.99, 4.91, 'Sent', NULL),
(1, '2024-09-01', '2024-09-30', 140.98, 12.81, 'Paid', '2024-09-12');

-- 10. Insert Invoice Items
INSERT INTO Invoice_Items (invoice_id, subscription_id, description, quantity, unit_price, total_price, period_start, period_end) VALUES
(1, 1, 'Premium Mobile Plan', 1, 79.99, 79.99, '2024-08-01', '2024-08-31'),
(1, 2, 'High-Speed Internet', 1, 54.99, 54.99, '2024-08-01', '2024-08-31'),
(1, NULL, 'Data overage charges', 1, 10.00, 10.00, NULL, NULL),
(2, 3, 'Basic Mobile Plan', 1, 29.99, 29.99, '2024-08-01', '2024-08-31'),
(3, 4, 'Complete Bundle', 1, 109.99, 109.99, '2024-08-01', '2024-08-31'),
(4, 5, 'Business Mobile', 1, 45.99, 45.99, '2024-08-01', '2024-08-31'),
(4, 6, 'Enterprise Internet', 1, 199.99, 199.99, '2024-08-01', '2024-08-31'),
(5, 7, 'Business Mobile with discount', 1, 39.09, 39.09, '2024-08-01', '2024-08-31'),
(6, 8, 'Student Mobile Plan', 1, 15.99, 15.99, '2024-08-01', '2024-08-31'),
(7, 10, 'Complete Bundle', 1, 109.99, 109.99, '2024-08-01', '2024-08-31'),
(8, 11, 'Premium Mobile Plan', 1, 79.99, 79.99, '2024-09-01', '2024-09-30'),
(9, 12, 'Digital TV Package', 1, 49.99, 49.99, '2024-09-01', '2024-09-30'),
(10, 1, 'Premium Mobile Plan', 1, 79.99, 79.99, '2024-09-01', '2024-09-30'),
(10, 2, 'High-Speed Internet', 1, 54.99, 54.99, '2024-09-01', '2024-09-30');

-- 11. Insert Payments
INSERT INTO Payments (invoice_id, payment_date, amount, payment_method, transaction_id, status, notes) VALUES
(1, '2024-08-15', 145.98, 'Credit Card', 'CC-TXN-001', 'Completed', 'Auto-pay transaction'),
(2, '2024-08-20', 32.39, 'Bank Transfer', 'BT-TXN-002', 'Completed', 'Online banking payment'),
(3, '2024-08-25', 119.99, 'PayPal', 'PP-TXN-003', 'Completed', 'PayPal payment'),
(4, '2024-08-18', 245.98, 'Bank Transfer', 'BT-TXN-004', 'Completed', 'Corporate wire transfer'),
(5, '2024-08-22', 39.09, 'Credit Card', 'CC-TXN-005', 'Completed', 'Corporate credit card'),
(6, '2024-08-28', 17.59, 'Credit Card', 'CC-TXN-006', 'Completed', 'Student account payment'),
(7, '2024-08-19', 119.99, 'Bank Transfer', 'BT-TXN-007', 'Completed', 'Corporate payment'),
(10, '2024-09-12', 140.98, 'Credit Card', 'CC-TXN-008', 'Completed', 'Auto-pay transaction');

-- 12. Insert Usage Records
INSERT INTO Usage_Records (subscription_id, tower_id, usage_date, data_used, minutes_used, sms_sent, roaming_charges) VALUES
(1, 1, '2024-08-15', 3.5, 120, 25, 0.00),
(1, 1, '2024-08-16', 2.1, 45, 12, 0.00),
(1, 2, '2024-08-17', 1.8, 0, 5, 15.50),
(3, 2, '2024-08-15', 0.8, 85, 20, 0.00),
(3, 2, '2024-08-16', 1.2, 95, 15, 0.00),
(4, 4, '2024-08-15', 5.2, 200, 45, 0.00),
(4, 4, '2024-08-16', 4.8, 180, 38, 0.00),
(5, 4, '2024-08-15', 2.3, 95, 22, 0.00),
(7, 5, '2024-08-15', 1.9, 120, 30, 0.00),
(8, 6, '2024-08-15', 0.5, 15, 8, 0.00),
(11, 7, '2024-09-08', 2.8, 110, 18, 0.00),
(12, 10, '2024-09-15', 0.0, 0, 0, 0.00);

-- Insert Many-to-Many relationship data

-- 13. Insert Customer Promotions
INSERT INTO Customer_Promotions (customer_id, promotion_id, applied_date, expiry_date, status) VALUES
(1, 1, '2024-01-15', '2024-02-15', 'Expired'),
(2, 1, '2024-02-20', '2024-03-20', 'Expired'),
(3, 3, '2024-03-10', '2024-06-30', 'Expired'),
(4, 5, '2024-01-05', '2024-12-31', 'Active'),
(5, 5, '2024-02-01', '2024-12-31', 'Active'),
(6, 2, '2024-04-05', '2024-12-31', 'Active'),
(8, 5, '2024-03-20', '2024-12-31', 'Active'),
(9, 1, '2024-06-08', '2024-07-08', 'Expired'),
(10, 7, '2024-11-01', '2024-12-31', 'Active');

-- 14. Insert Service Promotions
INSERT INTO Service_Promotions (service_id, promotion_id, effective_date, end_date, discount_amount) VALUES
(1, 1, '2024-01-01', '2024-12-31', 15.00),
(2, 1, '2024-01-01', '2024-12-31', 40.00),
(6, 3, '2024-03-01', '2024-06-30', 20.00),
(3, 4, '2024-06-01', '2024-08-31', 99.99),
(7, 5, '2024-01-01', '2024-12-31', 6.90),
(8, 5, '2024-01-01', '2024-12-31', 30.00),
(9, 2, '2024-01-01', '2024-12-31', 4.00),
(2, 8, '2024-09-01', '2024-11-30', 20.00);

-- 15. Insert Ticket Agents
INSERT INTO Ticket_Agents (ticket_id, agent_id, assigned_date, role, hours_worked) VALUES
(1, 2, '2024-08-15 11:00:00', 'Primary', 4.5),
(2, 2, '2024-08-20 09:30:00', 'Primary', 6.0),
(3, 3, '2024-08-25 11:15:00', 'Primary', 2.5),
(4, 1, '2024-09-01 08:50:00', 'Primary', 3.5),
(4, 6, '2024-09-01 09:30:00', 'Secondary', 2.0),
(5, 2, '2024-09-10 14:30:00', 'Primary', 1.0),
(6, 4, '2024-09-15 16:45:00', 'Primary', 0.5),
(7, 5, '2024-05-30 13:20:00', 'Primary', 1.5),
(8, 3, '2024-09-20 10:50:00', 'Primary', 0.8),
(9, 5, '2024-06-10 12:15:00', 'Primary', 3.2),
(10, 1, '2024-09-25 11:20:00', 'Primary', 0.3);

-- 16. Insert Equipment Services
INSERT INTO Equipment_Services (equipment_id, service_id, compatibility_date, configuration_notes) VALUES
(1, 2, '2024-01-15', 'iPhone configured for premium mobile plan'),
(2, 3, '2024-01-20', 'Modem configured for high-speed internet'),
(3, 1, '2024-02-20', 'Samsung phone setup for basic mobile plan'),
(4, 6, '2024-03-10', 'Router configured for bundle package internet'),
(5, 4, '2024-03-10', 'Set-top box configured for digital TV'),
(6, 7, '2024-01-05', 'iPhone setup for business mobile service'),
(7, 7, '2024-02-01', 'Pixel phone configured for corporate mobile'),
(8, 9, '2024-04-05', 'iPhone SE setup with student mobile plan'),
(9, 6, '2024-03-20', 'Ubiquiti router for enterprise bundle'),
(10, 2, '2024-06-08', 'OnePlus configured for premium mobile');

-- Create Views (Task 3 requirement)

-- View 1: Customer Revenue Summary (Aggregation/Summary View)
CREATE VIEW CustomerRevenueSummary AS
SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.customer_type,
    c.city,
    COUNT(DISTINCT s.subscription_id) AS active_subscriptions,
    COUNT(DISTINCT i.invoice_id) AS total_invoices,
    COALESCE(SUM(i.total_amount), 0) AS total_revenue,
    COALESCE(AVG(i.total_amount), 0) AS average_invoice_amount,
    MAX(i.invoice_date) AS last_invoice_date,
    CASE 
        WHEN SUM(CASE WHEN i.status = 'Overdue' THEN 1 ELSE 0 END) > 0 THEN 'Has Overdue'
        WHEN SUM(CASE WHEN i.status = 'Paid' THEN 1 ELSE 0 END) = COUNT(i.invoice_id) THEN 'All Paid'
        ELSE 'Mixed Status'
    END AS payment_status
FROM Customers c
LEFT JOIN Subscriptions s ON c.customer_id = s.customer_id AND s.status = 'Active'
LEFT JOIN Invoices i ON c.customer_id = i.customer_id
WHERE c.status = 'Active'
GROUP BY c.customer_id, c.first_name, c.last_name, c.customer_type, c.city
ORDER BY total_revenue DESC;

-- View 2: Service Performance Trend (Performance/Trend View)
CREATE VIEW ServicePerformanceTrend AS
SELECT 
    s.service_id,
    s.service_name,
    s.service_type,
    s.monthly_fee,
    COUNT(DISTINCT sub.subscription_id) AS total_subscriptions,
    COUNT(DISTINCT CASE WHEN sub.status = 'Active' THEN sub.subscription_id END) AS active_subscriptions,
    COUNT(DISTINCT CASE WHEN sub.status = 'Cancelled' THEN sub.subscription_id END) AS cancelled_subscriptions,
    ROUND(
        (COUNT(DISTINCT CASE WHEN sub.status = 'Active' THEN sub.subscription_id END) * 100.0 / 
         NULLIF(COUNT(DISTINCT sub.subscription_id), 0)), 2
    ) AS retention_rate_percent,
    COALESCE(SUM(ur.data_used), 0) AS total_data_usage_gb,
    COALESCE(SUM(ur.minutes_used), 0) AS total_minutes_used,
    COALESCE(AVG(ur.data_used), 0) AS avg_daily_data_usage,
    COUNT(DISTINCT st.ticket_id) AS support_tickets_count,
    CASE 
        WHEN COUNT(DISTINCT sub.subscription_id) = 0 THEN 'No Subscriptions'
        WHEN COUNT(DISTINCT CASE WHEN sub.status = 'Active' THEN sub.subscription_id END) * 100.0 / COUNT(DISTINCT sub.subscription_id) >= 90 THEN 'Excellent'
        WHEN COUNT(DISTINCT CASE WHEN sub.status = 'Active' THEN sub.subscription_id END) * 100.0 / COUNT(DISTINCT sub.subscription_id) >= 75 THEN 'Good'
        WHEN COUNT(DISTINCT CASE WHEN sub.status = 'Active' THEN sub.subscription_id END) * 100.0 / COUNT(DISTINCT sub.subscription_id) >= 50 THEN 'Average'
        ELSE 'Poor'
    END AS performance_rating
FROM Services s
LEFT JOIN Subscriptions sub ON s.service_id = sub.service_id
LEFT JOIN Usage_Records ur ON sub.subscription_id = ur.subscription_id
LEFT JOIN Support_Tickets st ON sub.customer_id = st.customer_id
WHERE s.status = 'Active'
GROUP BY s.service_id, s.service_name, s.service_type, s.monthly_fee
ORDER BY active_subscriptions DESC, retention_rate_percent DESC;

