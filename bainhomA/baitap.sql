CREATE DATABASE rikkei_store;
USE rikkei_store;

CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100),
    email VARCHAR(100)
);

CREATE TABLE addresses (
    address_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    address_detail VARCHAR(255),
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

CREATE TABLE categories (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100)
);

CREATE TABLE products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(100),
    price DECIMAL(10,2),
    stock INT,
    category_id INT,
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

-- ✅ FIX: thêm order_date
CREATE TABLE orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    status ENUM('Pending','Paid','Cancelled'),
    shipping_address VARCHAR(255),
    order_date DATE,
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

CREATE TABLE order_details (
    od_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    product_id INT,
    quantity INT,
    price DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE payments (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    amount DECIMAL(10,2),
    status ENUM('Pending','Paid','Failed'),
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

INSERT INTO users (full_name, email) VALUES
('Nguyen Van A', 'a@gmail.com'),
('Tran Thi B', 'b@gmail.com'),
('Le Van C', 'c@gmail.com'),
('Pham Thi D', 'd@gmail.com'),
('Hoang Van E', 'e@gmail.com'),
('User Chua Mua', 'noorder@gmail.com');

INSERT INTO addresses (user_id, address_detail) VALUES
(1, 'Ha Noi'),
(2, 'Hai Phong'),
(3, 'Da Nang'),
(4, 'HCM'),
(5, 'Can Tho');

INSERT INTO categories (category_name) VALUES
('Electronics'),
('Fashion'),
('Food');

INSERT INTO products (product_name, price, stock, category_id) VALUES
('Laptop', 15000000, 10, 1),
('Phone', 10000000, 15, 1),
('Headphone', 500000, 20, 1),
('Shirt', 300000, 30, 2),
('Shoes', 800000, 25, 2),
('Cake', 100000, 50, 3),
('Pizza', 200000, 40, 3),
('Unused Product', 999999, 10, 1);

INSERT INTO orders (user_id, status, shipping_address, order_date) VALUES
(1, 'Paid', 'Ha Noi', '2026-01-01'),
(1, 'Paid', 'Ha Noi', '2026-01-05'),
(2, 'Pending', 'Hai Phong', '2026-01-03'),
(3, 'Paid', 'Da Nang', '2026-01-02'),
(4, 'Cancelled', 'HCM', '2026-01-04'),
(5, 'Paid', 'Can Tho', '2026-01-06');

INSERT INTO order_details (order_id, product_id, quantity, price) VALUES
(1, 1, 1, 15000000),
(1, 3, 2, 500000),
(2, 2, 1, 10000000),
(3, 4, 3, 300000),
(4, 1, 1, 15000000),
(4, 5, 2, 800000),
(5, 6, 5, 100000),
(6, 7, 4, 200000);

INSERT INTO payments (order_id, amount, status) VALUES
(1, 16000000, 'Paid'),
(2, 10000000, 'Paid'),
(3, 900000, 'Pending'),
(4, 16600000, 'Paid'),
(5, 500000, 'Failed'),
(6, 800000, 'Paid');

-- Q1 
SELECT orders.order_id,orders.order_date,users.full_name,SUM(order_details.quantity * order_details.price) total_money
FROM orders, users, order_details
WHERE orders.user_id = users.user_id
AND orders.order_id = order_details.order_id
GROUP BY orders.order_id, orders.order_date, users.full_name;

-- Q2
SELECT products.*
FROM products, categories
WHERE products.category_id = categories.category_id
AND categories.category_name = 'Electronics';

-- Q3
SELECT users.user_id, users.full_name, users.email
FROM users;

-- Q4
SELECT SUM(order_details.quantity * order_details.price) total_money
FROM order_details;

-- Q5
SELECT products.product_id,products.product_name,SUM(order_details.quantity) total_quantity
FROM products, order_details
WHERE products.product_id = order_details.product_id
GROUP BY products.product_id, products.product_name;

-- Q6
SELECT products.product_id,products.product_name,SUM(order_details.quantity) total_quantity
FROM products, order_details
WHERE products.product_id = order_details.product_id
GROUP BY products.product_id, products.product_name
ORDER BY total_quantity DESC
LIMIT 1;

-- Q7
SELECT orders.order_id,users.full_name,SUM(order_details.quantity * order_details.price) total_money,SUM(order_details.quantity) total_quantity
FROM orders, users, order_details
WHERE orders.user_id = users.user_id
AND orders.order_id = order_details.order_id
GROUP BY orders.order_id, users.full_name;

-- Q8
SELECT products.*
FROM products
LEFT JOIN order_details 
ON products.product_id = order_details.product_id
WHERE order_details.product_id IS NULL;

-- Q9
SELECT users.user_id,users.full_name,COUNT(orders.order_id) AS total_orders
FROM users, orders
WHERE users.user_id = orders.user_id
GROUP BY users.user_id, users.full_name;

-- Q10
SELECT *
FROM products
WHERE price > (
    SELECT AVG(price)
    FROM products
);

-- Q11
SELECT users.user_id,users.full_name,SUM(order_details.quantity * order_details.price) total_spent
FROM users, orders, order_details
WHERE users.user_id = orders.user_id
AND orders.order_id = order_details.order_id
GROUP BY users.user_id, users.full_name
HAVING total_spent > (
    SELECT AVG(temp.total_money)
    FROM (
        SELECT SUM(order_details.quantity * order_details.price) AS total_money
        FROM orders, order_details
        WHERE orders.order_id = order_details.order_id
        GROUP BY orders.user_id
    ) AS temp
);

-- Q12
SELECT orders.order_id,SUM(order_details.quantity * order_details.price) total_money
FROM orders, order_details
WHERE orders.order_id = order_details.order_id
GROUP BY orders.order_id
ORDER BY total_money DESC
LIMIT 1;

-- Q13
SELECT categories.category_id,categories.category_name,SUM(order_details.quantity * order_details.price) total_money
FROM categories, products, order_details
WHERE categories.category_id = products.category_id
AND products.product_id = order_details.product_id
GROUP BY categories.category_id, categories.category_name
ORDER BY total_money DESC
LIMIT 1;

-- Q14
SELECT products.product_id,products.product_name,SUM(order_details.quantity) total_quantity
FROM products, order_details
WHERE products.product_id = order_details.product_id
GROUP BY products.product_id, products.product_name
ORDER BY total_quantity DESC, products.product_id ASC
LIMIT 3;

-- Q15
SELECT users.*
FROM users
LEFT JOIN orders
ON users.user_id = orders.user_id
WHERE orders.user_id IS NULL;