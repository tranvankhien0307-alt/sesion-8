-- 1. Tạo Database
CREATE DATABASE SalesSystemDB;
USE SalesSystemDB;
-- 2. Bảng Customer
CREATE TABLE Customer (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    gender INT NOT NULL DEFAULT 1,
    birth_date DATE,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(20) UNIQUE,
    customer_type VARCHAR(50) DEFAULT 'NORMAL'
);
-- 3. Bảng Category
CREATE TABLE Category (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL UNIQUE
);
-- 4. Bảng Product
CREATE TABLE Product (
    product_id INT PRIMARY KEY AUTO_INCREMENT,

    product_name VARCHAR(150) NOT NULL,

    price DECIMAL(12,2) NOT NULL CHECK(price >= 0),

    quantity INT NOT NULL DEFAULT 0 CHECK(quantity >= 0),

    category_id INT,

    FOREIGN KEY (category_id)
    REFERENCES Category(category_id)
);

-- =====================================================
-- 5. Bảng Orders
-- =====================================================
CREATE TABLE Orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,

    customer_id INT,

    order_date DATE DEFAULT (CURRENT_DATE),

    total_amount DECIMAL(12,2) DEFAULT 0,

    status VARCHAR(50) DEFAULT 'PENDING',

    FOREIGN KEY (customer_id)
    REFERENCES Customer(customer_id)
);

-- =====================================================
-- 6. Bảng Order_Detail
-- =====================================================
CREATE TABLE Order_Detail (
    order_detail_id INT PRIMARY KEY AUTO_INCREMENT,

    order_id INT,

    product_id INT,

    quantity INT NOT NULL CHECK(quantity > 0),

    unit_price DECIMAL(12,2) NOT NULL CHECK(unit_price >= 0),

    FOREIGN KEY (order_id)
    REFERENCES Orders(order_id),

    FOREIGN KEY (product_id)
    REFERENCES Product(product_id)
);





-- =====================================================
-- PHẦN II - NHẬP DỮ LIỆU BAN ĐẦU
-- =====================================================

-- =====================================================
-- 1. INSERT Customer
-- =====================================================
INSERT INTO Customer
(full_name, gender, birth_date, email, phone, customer_type)
VALUES
('Nguyen Van A', 1, '2000-01-10', 'a@gmail.com', '0901111111', 'VIP'),

('Tran Thi B', 0, '2002-05-20', 'b@gmail.com', '0902222222', 'NORMAL'),

('Le Van C', 1, '1998-03-15', 'c@gmail.com', '0903333333', 'VIP'),

('Pham Thi D', 0, '2005-11-01', 'd@gmail.com', '0904444444', 'NORMAL'),

('Hoang Van E', 1, '2004-09-12', 'e@gmail.com', '0905555555', 'VIP');



-- =====================================================
-- 2. INSERT Category
-- =====================================================
INSERT INTO Category(category_name)
VALUES
('Dien tu'),
('Thoi trang'),
('Gia dung'),
('Van phong pham'),
('The thao');



-- =====================================================
-- 3. INSERT Product
-- =====================================================
INSERT INTO Product
(product_name, price, quantity, category_id)
VALUES
('Laptop Dell', 25000000, 10, 1),

('iPhone 15', 30000000, 8, 1),

('Ao Hoodie', 500000, 20, 2),

('May Giat', 12000000, 5, 3),

('But bi', 10000, 100, 4),

('Giay Nike', 2500000, 15, 5),

('Tai nghe Bluetooth', 1500000, 12, 1);



-- =====================================================
-- 4. INSERT Orders
-- =====================================================
INSERT INTO Orders
(customer_id, order_date, total_amount, status)
VALUES
(1, '2026-01-01', 55000000, 'COMPLETED'),

(2, '2026-01-05', 500000, 'COMPLETED'),

(3, '2026-01-10', 12000000, 'COMPLETED'),

(1, '2026-01-15', 2500000, 'PENDING'),

(5, '2026-01-20', 1500000, 'COMPLETED');



-- =====================================================
-- 5. INSERT Order_Detail
-- =====================================================
INSERT INTO Order_Detail
(order_id, product_id, quantity, unit_price)
VALUES
(1, 1, 1, 25000000),

(1, 2, 1, 30000000),

(2, 3, 1, 500000),

(3, 4, 1, 12000000),

(4, 6, 1, 2500000),

(5, 7, 1, 1500000);





-- =====================================================
-- PHẦN III - CẬP NHẬT DỮ LIỆU
-- =====================================================

-- 1. Cập nhật giá sản phẩm
UPDATE Product
SET price = 28000000
WHERE product_name = 'Laptop Dell';


-- 2. Cập nhật email khách hàng
UPDATE Customer
SET email = 'newemail@gmail.com'
WHERE customer_id = 2;





-- =====================================================
-- PHẦN IV - XÓA DỮ LIỆU
-- =====================================================

-- Xóa chi tiết đơn hàng không hợp lệ
DELETE FROM Order_Detail
WHERE order_detail_id = 6;


-- Hoặc xóa đơn hàng bị hủy
DELETE FROM Orders
WHERE status = 'CANCELLED';





-- =====================================================
-- PHẦN V - TRUY VẤN DỮ LIỆU
-- =====================================================

-- =====================================================
-- 1. CASE + AS
-- =====================================================
SELECT
    full_name AS 'Ho Ten',

    email AS 'Email',

    CASE
        WHEN gender = 1 THEN 'Nam'
        ELSE 'Nu'
    END AS 'Gioi Tinh'

FROM Customer;



-- =====================================================
-- 2. 3 khách hàng trẻ tuổi nhất
-- =====================================================
SELECT
    full_name,

    YEAR(NOW()) - YEAR(birth_date) AS age

FROM Customer

ORDER BY age ASC

LIMIT 3;



-- =====================================================
-- 3. INNER JOIN
-- =====================================================
SELECT
    o.order_id,

    c.full_name,

    o.order_date,

    o.total_amount

FROM Orders o

INNER JOIN Customer c
ON o.customer_id = c.customer_id;



-- =====================================================
-- 4. GROUP BY + HAVING
-- =====================================================
SELECT
    c.category_name,

    COUNT(p.product_id) AS total_product

FROM Category c

INNER JOIN Product p
ON c.category_id = p.category_id

GROUP BY c.category_name

HAVING COUNT(p.product_id) >= 2;



-- =====================================================
-- 5. Scalar Subquery
-- Sản phẩm có giá > giá trung bình
-- =====================================================
SELECT *
FROM Product
WHERE price >
(
    SELECT AVG(price)
    FROM Product
);



-- =====================================================
-- 6. Column Subquery
-- Khách hàng chưa từng đặt hàng
-- =====================================================
SELECT *
FROM Customer
WHERE customer_id NOT IN
(
    SELECT customer_id
    FROM Orders
    WHERE customer_id IS NOT NULL
);



-- =====================================================
-- 7. Subquery với hàm tổng hợp
-- Danh mục có doanh thu > 120% doanh thu TB
-- =====================================================
SELECT
    c.category_name,

    SUM(od.quantity * od.unit_price) AS revenue

FROM Category c

INNER JOIN Product p
ON c.category_id = p.category_id

INNER JOIN Order_Detail od
ON p.product_id = od.product_id

GROUP BY c.category_name

HAVING revenue >
(
    SELECT AVG(total_revenue) * 1.2

    FROM
    (
        SELECT
            SUM(od2.quantity * od2.unit_price) AS total_revenue

        FROM Category c2

        INNER JOIN Product p2
        ON c2.category_id = p2.category_id

        INNER JOIN Order_Detail od2
        ON p2.product_id = od2.product_id

        GROUP BY c2.category_name
    ) temp
);



-- =====================================================
-- 8. Correlated Subquery
-- Sản phẩm đắt nhất từng danh mục
-- =====================================================
SELECT *
FROM Product p1

WHERE price =
(
    SELECT MAX(price)

    FROM Product p2

    WHERE p1.category_id = p2.category_id
);



-- =====================================================
-- 9. Truy vấn lồng nhiều cấp
-- Khách VIP đã mua sản phẩm thuộc danh mục Điện tử
-- =====================================================
SELECT full_name

FROM Customer

WHERE customer_type = 'VIP'

AND customer_id IN
(
    SELECT customer_id

    FROM Orders

    WHERE order_id IN
    (
        SELECT order_id

        FROM Order_Detail

        WHERE product_id IN
        (
            SELECT product_id

            FROM Product

            WHERE category_id =
            (
                SELECT category_id

                FROM Category

                WHERE category_name = 'Dien tu'
            )
        )
    )
);