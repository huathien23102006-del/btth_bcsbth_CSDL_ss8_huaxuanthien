CREATE DATABASE IF NOT EXISTS Sales_Management_System;
USE Sales_Management_System;

CREATE TABLE IF NOT EXISTS Customers (
    CustomerID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Email VARCHAR(100) UNIQUE NOT NULL,
    Gender TINYINT DEFAULT 1,
    BirthDate DATE,
    Phone VARCHAR(15),
    Address VARCHAR(255)
);

CREATE TABLE IF NOT EXISTS Categories (
    CategoryID INT PRIMARY KEY AUTO_INCREMENT,
    CategoryName VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS Products (
    ProductID INT PRIMARY KEY AUTO_INCREMENT,
    ProductName VARCHAR(100) NOT NULL,
    Price DECIMAL(10,2) NOT NULL CHECK (Price > 0),
    CategoryID INT NOT NULL,

    FOREIGN KEY (CategoryID)
    REFERENCES Categories(CategoryID)
);

CREATE TABLE IF NOT EXISTS Orders (
    OrderID INT PRIMARY KEY AUTO_INCREMENT,
    CustomerID INT NOT NULL,
    OrderDate DATE NOT NULL,
    Status VARCHAR(50),

    FOREIGN KEY (CustomerID)
    REFERENCES Customers(CustomerID)
);

CREATE TABLE IF NOT EXISTS Order_Details (
    OrderDetailID INT PRIMARY KEY AUTO_INCREMENT,
    OrderID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT CHECK (Quantity > 0),
    UnitPrice DECIMAL(10,2),

    FOREIGN KEY (OrderID)
    REFERENCES Orders(OrderID)
    ON DELETE CASCADE,

    FOREIGN KEY (ProductID)
    REFERENCES Products(ProductID)
);

SELECT * FROM Customers;
SELECT * FROM Categories;
SELECT * FROM Products;
SELECT * FROM Orders;
SELECT * FROM Order_Details;

INSERT IGNORE INTO Categories (CategoryName)
VALUES
('Điện tử'),
('Gia dụng'),
('Thời trang'),
('Thực phẩm'),
('Sách');

INSERT INTO Customers
(FullName, Email, Gender, BirthDate, Phone, Address)
VALUES
('Nguyễn Văn A', 'a@gmail.com', 1, '1995-03-12', '0901234567', 'Hà Nội'),
('Trần Thị B', 'b@gmail.com', 0, '2000-07-22', '0902345678', 'TP.HCM'),
('Lê Văn C', 'c@gmail.com', 1, '1998-11-05', '0903456789', 'Đà Nẵng'),
('Phạm Thị D', 'd@gmail.com', 0, '1992-01-15', '0904567890', 'Cần Thơ'),
('Hoàng Văn E', 'e@gmail.com', 1, '1999-09-09', '0905678901', 'Huế');

INSERT INTO Products
(ProductName, Price, CategoryID)
VALUES
('Samsung Galaxy S24', 22000000, 1),
('Laptop Dell XPS', 35000000, 1),
('Máy giặt LG', 9500000, 2),
('Áo sơ mi nam', 450000, 3),
('Bánh Oreo', 35000, 4),
('Sách SQL cơ bản', 120000, 5);

INSERT INTO Orders
(CustomerID, OrderDate, Status)
VALUES
(1, '2024-12-01', 'Completed'),
(2, '2024-12-05', 'Completed'),
(3, '2024-12-10', 'Pending'),
(4, '2024-12-15', 'Canceled'),
(5, '2024-12-20', 'Completed');

INSERT INTO Order_Details
(OrderID, ProductID, Quantity, UnitPrice)
VALUES
(1, 1, 1, 22000000),
(1, 6, 2, 120000),
(2, 3, 1, 9500000),
(3, 4, 3, 450000),
(5, 5, 10, 35000);

UPDATE Products
SET Price = 24000000
WHERE ProductID = 1;

UPDATE Customers
SET Email = 'newemail@gmail.com'
WHERE CustomerID = 2;

DELETE FROM Orders
WHERE Status = 'Canceled';

SELECT
    FullName AS 'Họ tên',
    Email AS 'Email',
    CASE
        WHEN Gender = 1 THEN 'Nam'
        ELSE 'Nữ'
    END AS 'Giới tính'
FROM Customers;

SELECT *,
       YEAR(NOW()) - YEAR(BirthDate) AS Age
FROM Customers
ORDER BY Age ASC
LIMIT 3;

SELECT
    o.OrderID,
    c.FullName,
    o.OrderDate,
    o.Status
FROM Orders o
INNER JOIN Customers c
ON o.CustomerID = c.CustomerID;

SELECT
    c.CategoryName,
    COUNT(p.ProductID) AS TotalProduct
FROM Categories c
INNER JOIN Products p
ON c.CategoryID = p.CategoryID
GROUP BY c.CategoryID, c.CategoryName
HAVING COUNT(p.ProductID) >= 2;

SELECT *
FROM Products
WHERE Price >
(
    SELECT AVG(Price)
    FROM Products
);

SELECT *
FROM Customers
WHERE CustomerID NOT IN
(
    SELECT CustomerID
    FROM Orders
);

SELECT
    c.CategoryName,
    SUM(od.Quantity * od.UnitPrice) AS Revenue
FROM Categories c
INNER JOIN Products p
ON c.CategoryID = p.CategoryID
INNER JOIN Order_Details od
ON p.ProductID = od.ProductID
GROUP BY c.CategoryID, c.CategoryName
HAVING SUM(od.Quantity * od.UnitPrice) >
(
    SELECT AVG(TotalRevenue) * 1.2
    FROM
    (
        SELECT SUM(od.Quantity * od.UnitPrice) AS TotalRevenue
        FROM Order_Details od
        GROUP BY od.OrderID
    ) AS RevenueTable
);

SELECT *
FROM Products p1
WHERE Price =
(
    SELECT MAX(p2.Price)
    FROM Products p2
    WHERE p1.CategoryID = p2.CategoryID
);

SELECT FullName
FROM Customers
WHERE CustomerID IN
(
    SELECT o.CustomerID
    FROM Orders o
    WHERE o.OrderID IN
    (
        SELECT od.OrderID
        FROM Order_Details od
        WHERE od.ProductID IN
        (
            SELECT p.ProductID
            FROM Products p
            WHERE p.CategoryID =
            (
                SELECT CategoryID
                FROM Categories
                WHERE CategoryName = 'Điện tử'
            )
        )
    )
);