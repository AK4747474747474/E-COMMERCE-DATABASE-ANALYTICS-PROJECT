/* ==========================================================
   E-COMMERCE BUSINESS ANALYSIS PROJECT
   ========================================================== */

DROP DATABASE IF EXISTS ecommerce_analysis;
CREATE DATABASE ecommerce_analysis;
USE ecommerce_analysis;

/* ====================== TABLES ====================== */

-- Customers
CREATE TABLE customers(
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(60),
    email VARCHAR(60) UNIQUE,
    city VARCHAR(40),
    signup_date DATE
);

-- Categories
CREATE TABLE categories(
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(50)
);

-- Products
CREATE TABLE products(
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(100),
    category_id INT,
    price DECIMAL(10,2),
    stock INT,
    FOREIGN KEY(category_id) REFERENCES categories(category_id)
);

-- Orders
CREATE TABLE orders(
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    order_date DATE,
    order_status VARCHAR(20),
    payment_method VARCHAR(20),
    FOREIGN KEY(customer_id) REFERENCES customers(customer_id)
);

-- Order Items
CREATE TABLE order_items(
    item_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    product_id INT,
    quantity INT,
    price_each DECIMAL(10,2),
    FOREIGN KEY(order_id) REFERENCES orders(order_id),
    FOREIGN KEY(product_id) REFERENCES products(product_id)
);

/* ====================== SAMPLE DATA ====================== */

INSERT INTO customers(name,email,city,signup_date) VALUES
('Rahul Kumar','rahul@gmail.com','Delhi','2024-01-01'),
('Aman Singh','aman@gmail.com','Mumbai','2024-01-03'),
('Priya Verma','priya@gmail.com','Lucknow','2024-01-05'),
('Neha Gupta','neha@gmail.com','Jaipur','2024-01-10'),
('Rohit Sharma','rohit@gmail.com','Patna','2024-01-12');

INSERT INTO categories(category_name) VALUES
('Electronics'),
('Clothing'),
('Accessories');

INSERT INTO products(product_name,category_id,price,stock) VALUES
('Smartphone',1,18000,50),
('Laptop',1,60000,20),
('Headphones',3,2500,80),
('T-Shirt',2,800,100),
('Jeans',2,2000,70),
('Smart Watch',1,4500,40);

INSERT INTO orders(customer_id,order_date,order_status,payment_method) VALUES
(1,'2024-02-01','Delivered','UPI'),
(2,'2024-02-02','Delivered','Card'),
(3,'2024-02-03','Cancelled','COD'),
(1,'2024-02-05','Delivered','UPI'),
(4,'2024-02-07','Delivered','Card'),
(5,'2024-02-08','Delivered','UPI');

INSERT INTO order_items(order_id,product_id,quantity,price_each) VALUES
(1,1,1,18000),
(1,3,1,2500),
(2,2,1,60000),
(2,4,2,800),
(4,6,1,4500),
(5,5,1,2000),
(6,4,3,800),
(6,3,2,2500);

/* ====================== BUSINESS ANALYTICS ====================== */

-- 1️⃣ Total Revenue
SELECT SUM(quantity*price_each) AS total_revenue
FROM order_items;

-- 2️⃣ Top Selling Products
SELECT p.product_name,
SUM(oi.quantity) AS units_sold
FROM order_items oi
JOIN products p ON oi.product_id=p.product_id
GROUP BY p.product_name
ORDER BY units_sold DESC;

-- 3️⃣ Highest Spending Customers
SELECT c.name,
SUM(oi.quantity*oi.price_each) AS total_spent
FROM customers c
JOIN orders o ON c.customer_id=o.customer_id
JOIN order_items oi ON o.order_id=oi.order_id
GROUP BY c.name
ORDER BY total_spent DESC;

-- 4️⃣ Monthly Revenue Trend
SELECT DATE_FORMAT(order_date,'%Y-%m') AS month,
SUM(oi.quantity*oi.price_each) AS revenue
FROM orders o
JOIN order_items oi ON o.order_id=oi.order_id
GROUP BY month
ORDER BY month;

-- 5️⃣ Category Wise Revenue
SELECT cat.category_name,
SUM(oi.quantity*oi.price_each) AS revenue
FROM order_items oi
JOIN products p ON oi.product_id=p.product_id
JOIN categories cat ON p.category_id=cat.category_id
GROUP BY cat.category_name
ORDER BY revenue DESC;

-- 6️⃣ Customer Retention (Repeat Buyers)
SELECT c.name,
COUNT(o.order_id) AS total_orders
FROM customers c
JOIN orders o ON c.customer_id=o.customer_id
GROUP BY c.name
HAVING total_orders > 1;

-- 7️⃣ Payment Method Popularity
SELECT payment_method,
COUNT(*) AS usage_count
FROM orders
GROUP BY payment_method;

-- 8️⃣ Out Of Stock Alert
SELECT product_name, stock
FROM products
WHERE stock < 30;
