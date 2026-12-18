-- CAR RENTAL SYSTEM

# PART 1: CREATE DATABASE AND TABLES 

DROP DATABASE IF EXISTS car_rental;
CREATE DATABASE car_rental CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE car_rental;

# Create Table: customers
CREATE TABLE customers (
    customer_id    INT AUTO_INCREMENT PRIMARY KEY,
    first_name     VARCHAR(50)  NOT NULL,
    last_name      VARCHAR(50)  NOT NULL,
    email          VARCHAR(100) NOT NULL UNIQUE,
    phone          VARCHAR(20),
    license_number VARCHAR(30)  NOT NULL UNIQUE,
    created_at     DATE         NOT NULL DEFAULT (CURRENT_DATE)
) ENGINE=InnoDB;

# Create Table: branches
CREATE TABLE branches (
    branch_id   INT AUTO_INCREMENT PRIMARY KEY,
    branch_name VARCHAR(60)  NOT NULL UNIQUE,
    city        VARCHAR(50)  NOT NULL,
    address     VARCHAR(120) NOT NULL,
    phone       VARCHAR(20)
) ENGINE=InnoDB;

# Create Table: cars
CREATE TABLE cars (
    car_id        INT AUTO_INCREMENT PRIMARY KEY,
    branch_id     INT          NOT NULL,
    brand         VARCHAR(40)  NOT NULL,
    model         VARCHAR(40)  NOT NULL,
    year          SMALLINT     NOT NULL,
    plate_number  VARCHAR(15)  NOT NULL UNIQUE,
    daily_rate    DECIMAL(8,2) NOT NULL,
    status        ENUM('available','rented','maintenance') NOT NULL DEFAULT 'available',
    CONSTRAINT chk_year CHECK (year BETWEEN 2000 AND 2030),
    CONSTRAINT chk_rate CHECK (daily_rate > 0),
    CONSTRAINT fk_cars_branch FOREIGN KEY (branch_id)
        REFERENCES branches(branch_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

# Create Table: rentals
CREATE TABLE rentals (
    rental_id    INT AUTO_INCREMENT PRIMARY KEY,
    customer_id  INT  NOT NULL,
    car_id       INT  NOT NULL,
    start_date   DATE NOT NULL,
    end_date     DATE NOT NULL,
    status       ENUM('active','completed','cancelled') NOT NULL DEFAULT 'active',
    CONSTRAINT chk_dates CHECK (end_date >= start_date),
    CONSTRAINT fk_rentals_customer FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_rentals_car FOREIGN KEY (car_id)
        REFERENCES cars(car_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

# Create Table: payments
CREATE TABLE payments (
    payment_id     INT AUTO_INCREMENT PRIMARY KEY,
    rental_id      INT          NOT NULL,
    amount         DECIMAL(10,2) NOT NULL,
    payment_date   DATE         NOT NULL,
    payment_method ENUM('cash','card','bank_transfer') NOT NULL,
    CONSTRAINT chk_amount CHECK (amount > 0),
    CONSTRAINT fk_payments_rental FOREIGN KEY (rental_id)
        REFERENCES rentals(rental_id)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

# Index
CREATE INDEX idx_rentals_dates ON rentals (start_date, end_date);


# PART 2: INSERT SAMPLE DATA

-- Insert branches
INSERT INTO branches (branch_name, city, address, phone) VALUES
('Berlin Central',  'Berlin',  'Alexanderplatz 1',   '+49 30 111111'),
('Berlin Airport',  'Berlin',  'BER Terminal 1',     '+49 30 222222'),
('Munich Station',  'Munich',  'Bahnhofplatz 5',     '+49 89 333333');

-- Insert customers
INSERT INTO customers (first_name, last_name, email, phone, license_number, created_at) VALUES
('Husnain', 'Ali',     'husnain.ali@example.com', '+49 151 1000001', 'DL-100001', '2026-01-10'),
('Nauman',  'Khan',    'nauman.khan@example.com', '+49 151 1000002', 'DL-100002', '2026-02-14'),
('Anna',    'Schmidt', 'anna.schmidt@example.com','+49 151 1000003', 'DL-100003', '2026-03-05'),
('Lukas',   'Weber',   'lukas.weber@example.com', '+49 151 1000004', 'DL-100004', '2026-04-20'),
('Sara',    'Meyer',   'sara.meyer@example.com',  '+49 151 1000005', 'DL-100005', '2026-05-11');

# Insert cars
INSERT INTO cars (branch_id, brand, model, year, plate_number, daily_rate, status) VALUES
(1, 'Volkswagen', 'Golf',    2023, 'B-AB 1001', 45.00, 'available'),
(1, 'BMW',        '320i',    2022, 'B-CD 2002', 80.00, 'available'),
(2, 'Toyota',     'Yaris',   2024, 'B-EF 3003', 35.00, 'available'),
(2, 'Mercedes',   'C200',    2023, 'B-GH 4004', 95.00, 'maintenance'),
(3, 'Audi',       'A3',      2022, 'M-IJ 5005', 70.00, 'available'),
(3, 'Skoda',      'Octavia', 2021, 'M-KL 6006', 50.00, 'available');

# Insert rentals
INSERT INTO rentals (customer_id, car_id, start_date, end_date, status) VALUES
(1, 1, '2026-11-01', '2026-11-05', 'completed'),
(2, 2, '2026-11-10', '2026-11-12', 'completed'),
(3, 3, '2026-11-15', '2026-11-20', 'completed'),
(1, 5, '2026-12-01', '2026-12-04', 'completed'),
(4, 6, '2026-12-10', '2026-12-17', 'active'),
(5, 1, '2026-12-20', '2026-12-23', 'active');

# Insert payments
INSERT INTO payments (rental_id, amount, payment_date, payment_method) VALUES
(1, 180.00, '2026-11-01', 'card'),
(2, 160.00, '2026-11-10', 'cash'),
(3, 175.00, '2026-11-15', 'card'),
(4, 210.00, '2026-12-01', 'bank_transfer'),
(5, 150.00, '2026-12-10', 'card');


# PART 3: QUERIES AND OPERATIONS

-- A) SELECT

-- A1. Available cars, cheapest first
SELECT car_id, brand, model, daily_rate
FROM cars
WHERE status = 'available'
ORDER BY daily_rate ASC;

-- A2. Cars priced between 40 and 80
SELECT brand, model, daily_rate
FROM cars
WHERE daily_rate BETWEEN 40 AND 80;


-- B) JOINS

-- B1. Rental history with customer and car
SELECT r.rental_id,
       CONCAT(c.first_name, ' ', c.last_name) AS customer,
       CONCAT(ca.brand, ' ', ca.model)        AS car,
       r.start_date, r.end_date, r.status
FROM rentals r
JOIN customers c ON r.customer_id = c.customer_id
JOIN cars ca     ON r.car_id = ca.car_id
ORDER BY r.start_date;

-- B2. Cars with their branch
SELECT ca.plate_number, ca.brand, ca.model, b.branch_name, b.city
FROM cars ca
JOIN branches b ON ca.branch_id = b.branch_id;

-- B3. Customers who never rented a car
SELECT c.customer_id, c.first_name, c.last_name
FROM customers c
LEFT JOIN rentals r ON c.customer_id = r.customer_id
WHERE r.rental_id IS NULL;

# B4. Rentals without a payment
SELECT r.rental_id, c.first_name, c.last_name, r.status
FROM rentals r
JOIN customers c ON r.customer_id = c.customer_id
LEFT JOIN payments p ON r.rental_id = p.rental_id
WHERE p.payment_id IS NULL;


# C) Totals

-- C1. Total revenue
SELECT SUM(amount) AS total_revenue FROM payments;

-- C2. Revenue per payment method
SELECT payment_method, COUNT(*) AS payments, SUM(amount) AS total
FROM payments
GROUP BY payment_method;

# C3. Customers with 2 or more rentals
SELECT c.first_name, c.last_name, COUNT(*) AS rental_count
FROM customers c
JOIN rentals r ON c.customer_id = r.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING COUNT(*) >= 2;

-- C4. Average daily rate per branch
SELECT b.branch_name, ROUND(AVG(ca.daily_rate), 2) AS avg_rate, COUNT(*) AS cars
FROM branches b
JOIN cars ca ON b.branch_id = ca.branch_id
GROUP BY b.branch_id, b.branch_name;

# C5. Most rented cars
SELECT CONCAT(ca.brand, ' ', ca.model) AS car, COUNT(r.rental_id) AS times_rented
FROM cars ca
LEFT JOIN rentals r ON ca.car_id = r.car_id
GROUP BY ca.car_id, ca.brand, ca.model
ORDER BY times_rented DESC;

-- C6. Cost of each rental
SELECT r.rental_id,
       DATEDIFF(r.end_date, r.start_date) + 1 AS days,
       ca.daily_rate,
       (DATEDIFF(r.end_date, r.start_date) + 1) * ca.daily_rate AS total_cost
FROM rentals r
JOIN cars ca ON r.car_id = ca.car_id;


-- D) SUBQUERY

# D1. Cars more expensive than the average rate
SELECT brand, model, daily_rate
FROM cars
WHERE daily_rate > (SELECT AVG(daily_rate) FROM cars);


-- E) INSERT

# E1. New customer
INSERT INTO customers (first_name, last_name, email, phone, license_number)
VALUES ('Omar', 'Farooq', 'omar.farooq@example.com', '+49 151 1000006', 'DL-100006');

# E2. New rental and car status
INSERT INTO rentals (customer_id, car_id, start_date, end_date, status)
VALUES (6, 2, '2026-12-14', '2026-12-16', 'active');

UPDATE cars SET status = 'rented' WHERE car_id = 2;


-- F) UPDATE

-- F1. 10% price increase for cars from 2023
UPDATE cars
SET daily_rate = ROUND(daily_rate * 1.10, 2)
WHERE year >= 2023;

-- F2. Complete a rental and free the car
UPDATE rentals SET status = 'completed' WHERE rental_id = 5;
UPDATE cars SET status = 'available' WHERE car_id = 6;

-- F3. Move a car to another branch
UPDATE cars SET branch_id = 1 WHERE plate_number = 'M-KL 6006';


-- G) DELETE

-- G1. Delete a payment
DELETE FROM payments WHERE payment_id = 5;

-- G2. Delete cancelled rentals
DELETE FROM rentals WHERE status = 'cancelled';


-- H) CONSTRAINT DEMOS (should fail, uncomment one at a time)

-- H1. Duplicate email
-- INSERT INTO customers (first_name, last_name, email, license_number)
-- VALUES ('Test', 'User', 'anna.schmidt@example.com', 'DL-999');

-- H2. Car that does not exist
-- INSERT INTO rentals (customer_id, car_id, start_date, end_date)
-- VALUES (1, 999, '2026-12-20', '2026-12-22');

-- H3. End date before start date
-- INSERT INTO rentals (customer_id, car_id, start_date, end_date)
-- VALUES (1, 1, '2026-12-22', '2026-12-20');

-- H4. Delete a branch that still has cars
-- DELETE FROM branches WHERE branch_id = 1;


-- I) VIEW

CREATE OR REPLACE VIEW v_rental_summary AS
SELECT r.rental_id,
       CONCAT(c.first_name, ' ', c.last_name) AS customer,
       CONCAT(ca.brand, ' ', ca.model)        AS car,
       b.branch_name,
       r.start_date, r.end_date, r.status,
       COALESCE(SUM(p.amount), 0)             AS paid
FROM rentals r
JOIN customers c ON r.customer_id = c.customer_id
JOIN cars ca     ON r.car_id = ca.car_id
JOIN branches b  ON ca.branch_id = b.branch_id
LEFT JOIN payments p ON r.rental_id = p.rental_id
GROUP BY r.rental_id, c.first_name, c.last_name, ca.brand, ca.model,
         b.branch_name, r.start_date, r.end_date, r.status;

SELECT * FROM v_rental_summary;
