DROP DATABASE IF EXISTS telecom_dw;
CREATE DATABASE telecom_dw;
USE telecom_dw;

/* ---------------- TABLES ---------------- */

CREATE TABLE Customer (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(15) UNIQUE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


CREATE TABLE Address (
    address_id INT AUTO_INCREMENT PRIMARY KEY,
    city VARCHAR(50) NOT NULL,
    country VARCHAR(50) NOT NULL
);

CREATE TABLE Customer_Address (
    customer_id INT,
    address_id INT,
    PRIMARY KEY (customer_id, address_id),
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id),
    FOREIGN KEY (address_id) REFERENCES Address(address_id)
);

CREATE TABLE Plan (
    plan_id INT AUTO_INCREMENT PRIMARY KEY,
    plan_name VARCHAR(50) NOT NULL,
    monthly_fee DECIMAL(8,2) NOT NULL CHECK (monthly_fee >= 0),
    data_limit_gb INT NOT NULL
);

CREATE TABLE Device (
    device_id INT AUTO_INCREMENT PRIMARY KEY,
    device_name VARCHAR(50) NOT NULL,
    manufacturer VARCHAR(50) NOT NULL
);

CREATE TABLE Plan_Device (
    plan_id INT,
    device_id INT,
    PRIMARY KEY (plan_id, device_id),
    FOREIGN KEY (plan_id) REFERENCES Plan(plan_id),
    FOREIGN KEY (device_id) REFERENCES Device(device_id)
);

CREATE TABLE Customer_Device (
    customer_id INT,
    device_id INT,
    PRIMARY KEY (customer_id, device_id),
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id),
    FOREIGN KEY (device_id) REFERENCES Device(device_id)
);

CREATE TABLE Subscription (
    subscription_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    plan_id INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE,
    status VARCHAR(20) DEFAULT 'ACTIVE',
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id),
    FOREIGN KEY (plan_id) REFERENCES Plan(plan_id)
);

CREATE TABLE Invoice (
    invoice_id INT AUTO_INCREMENT PRIMARY KEY,
    subscription_id INT NOT NULL,
    invoice_date DATE NOT NULL,
    total_amount DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (subscription_id) REFERENCES Subscription(subscription_id)
);

CREATE TABLE Payment (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    invoice_id INT NOT NULL,
    payment_date DATE NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    payment_method VARCHAR(30) NOT NULL,
    FOREIGN KEY (invoice_id) REFERENCES Invoice(invoice_id)
);

CREATE TABLE Network (
    network_id INT AUTO_INCREMENT PRIMARY KEY,
    network_type VARCHAR(20) NOT NULL,
    coverage_area VARCHAR(50) NOT NULL
);

CREATE TABLE Subscription_Network (
    subscription_id INT,
    network_id INT,
    PRIMARY KEY (subscription_id, network_id),
    FOREIGN KEY (subscription_id) REFERENCES Subscription(subscription_id),
    FOREIGN KEY (network_id) REFERENCES Network(network_id)
);

/* ---------------- SAMPLE DATA ---------------- */

INSERT INTO Customer (first_name, last_name, email, phone) VALUES
('Alice','Brown','alice@mail.com','111111111'),
('Bob','Smith','bob@mail.com','222222222'),
('Charlie','Jones','charlie@mail.com','333333333'),
('Diana','White','diana@mail.com','444444444'),
('Evan','Green','evan@mail.com','555555555');

INSERT INTO Address (city, country) VALUES
('London','UK'),
('Berlin','Germany'),
('Paris','France');

INSERT INTO Customer_Address VALUES
(1,1),(2,2),(3,1),(4,3),(5,1);

INSERT INTO Plan (plan_name, monthly_fee, data_limit_gb) VALUES
('Basic',20,10),
('Standard',35,50),
('Premium',50,100);

INSERT INTO Device (device_name, manufacturer) VALUES
('iPhone 15','Apple'),
('Galaxy S23','Samsung'),
('Pixel 8','Google');

INSERT INTO Plan_Device VALUES
(1,1),(2,1),(2,2),(3,1),(3,2),(3,3);

INSERT INTO Customer_Device VALUES
(1,1),(2,2),(3,3),(4,1),(5,2);

INSERT INTO Subscription (customer_id, plan_id, start_date) VALUES
(1,1,'2025-01-01'),
(2,2,'2025-01-10'),
(3,3,'2025-01-15'),
(4,2,'2025-02-01'),
(5,3,'2025-02-05');

INSERT INTO Invoice (subscription_id, invoice_date, total_amount) VALUES
(1,'2025-02-01',20),
(2,'2025-02-01',35),
(3,'2025-02-01',50),
(4,'2025-03-01',35),
(5,'2025-03-01',50);

INSERT INTO Payment (invoice_id, payment_date, amount, payment_method) VALUES
(1,'2025-02-03',20,'Card'),
(2,'2025-02-04',35,'PayPal'),
(3,'2025-02-05',50,'Card'),
(4,'2025-03-03',35,'Card'),
(5,'2025-03-04',50,'Bank Transfer');

INSERT INTO Network (network_type, coverage_area) VALUES
('5G','Urban'),
('4G','Rural'),
('LTE','Suburban');

INSERT INTO Subscription_Network VALUES
(1,1),(2,1),(3,2),(4,3),(5,1);

/* ---------------- VIEWS ---------------- */

CREATE VIEW Revenue_Per_Plan AS
SELECT p.plan_name, SUM(i.total_amount) AS total_revenue
FROM Plan p
JOIN Subscription s ON p.plan_id = s.plan_id
JOIN Invoice i ON s.subscription_id = i.subscription_id
GROUP BY p.plan_name;

CREATE VIEW Monthly_Customer_Spend AS
SELECT c.customer_id, c.first_name,
       MONTH(i.invoice_date) AS billing_month,
       SUM(i.total_amount) AS monthly_spend
FROM Customer c
JOIN Subscription s ON c.customer_id = s.customer_id
JOIN Invoice i ON s.subscription_id = i.subscription_id
GROUP BY c.customer_id, billing_month;

/* ---------------- ADVANCED QUERIES ---------------- */

-- Multi-table JOIN + GROUP BY + HAVING
SELECT c.first_name, SUM(i.total_amount) AS total_spent
FROM Customer c
JOIN Subscription s ON c.customer_id = s.customer_id
JOIN Invoice i ON s.subscription_id = i.subscription_id
GROUP BY c.customer_id
HAVING total_spent > 40;

-- CASE expression
SELECT plan_name,
CASE
    WHEN monthly_fee < 30 THEN 'Low Cost'
    WHEN monthly_fee BETWEEN 30 AND 45 THEN 'Mid Range'
    ELSE 'High End'
END AS plan_category
FROM Plan;

-- Subquery
SELECT *
FROM Customer
WHERE customer_id IN (
    SELECT customer_id
    FROM Subscription
    WHERE plan_id = 3
);

-- Window function
SELECT c.first_name,
       SUM(i.total_amount) AS total_spent,
       RANK() OVER (ORDER BY SUM(i.total_amount) DESC) AS spending_rank
FROM Customer c
JOIN Subscription s ON c.customer_id = s.customer_id
JOIN Invoice i ON s.subscription_id = i.subscription_id
GROUP BY c.customer_id;

-- Correlated subquery
SELECT c.first_name,
       (SELECT COUNT(*) 
        FROM Subscription s 
        WHERE s.customer_id = c.customer_id) AS subscription_count
FROM Customer c;

/* ---------------- STORED FUNCTION ---------------- */

DELIMITER $$

CREATE FUNCTION GetCustomerTotalSpend(cid INT)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    DECLARE total DECIMAL(10,2);
    SELECT SUM(i.total_amount)
    INTO total
    FROM Subscription s
    JOIN Invoice i ON s.subscription_id = i.subscription_id
    WHERE s.customer_id = cid;
    RETURN IFNULL(total,0);
END$$

DELIMITER ;

/* ---------------- STORED PROCEDURE ---------------- */

DELIMITER $$

CREATE FUNCTION GetCustomerTotalSpend(cid INT)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    DECLARE total DECIMAL(10,2);

    SELECT SUM(i.total_amount)
    INTO total
    FROM Subscription s
    JOIN Invoice i ON s.subscription_id = i.subscription_id
    WHERE s.customer_id = cid;

    RETURN IFNULL(total,0);
END$$

DELIMITER ;


/* ---------------- PERFORMANCE OPTIMISATION (TASK 5) ---------------- */

CREATE INDEX idx_subscription_customer
ON Subscription(customer_id);

CREATE INDEX idx_subscription_plan
ON Subscription(plan_id);

CREATE INDEX idx_invoice_subscription
ON Invoice(subscription_id);

CREATE INDEX idx_invoice_date
ON Invoice(invoice_date);

CREATE INDEX idx_payment_invoice
ON Payment(invoice_id);