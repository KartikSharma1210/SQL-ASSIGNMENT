#Question 1 - Explain the fundamental differences between DDL, DML, and DQL commands in SQL. Provide one example for each type of command.
#DDL (Data Definition Language) is used to define and modify the database structure such as tables and schemas. Example: CREATE TABLE.
#DML (Data Manipulation Language) is used to insert, update, and delete data in tables. Example: INSERT INTO.
#DQL (Data Query Language) is used to retrieve data from the database. Example: SELECT.


#Question 2 - What is the purpose of SQL constraints? Name and describe three common types of constraints, providing a simple scenario where each would be useful.
#Answer:
#SQL constraints are rules applied to table columns to ensure data integrity and accuracy.
#PRIMARY KEY: Uniquely identifies each record. Example: CustomerID in Customers table.
#NOT NULL: Ensures a column cannot have NULL values. Example: ProductName must always have a value.
#UNIQUE: Ensures all values in a column are different. Example: Email in Customers table.


#Question 3 - Explain the difference between LIMIT and OFFSET clauses in SQL. How would you use them together to retrieve the third page of results, assuming each page has 10 records?
#Answer:
#LIMIT restricts the number of rows returned, while OFFSET skips a specified number of rows before starting to return rows.
#To retrieve the third page with 10 records per page:
#LIMIT 10 OFFSET 20;


#Question 4 - What is a Common Table Expression (CTE) in SQL, and what are its main benefits? Provide a simple SQL example demonstrating its usage.
#Answer:
#A CTE is a temporary result set defined using the WITH clause, used to simplify complex queries.
#Benefits include improved readability, reusability, and easier debugging.
#Example: 
WITH HighPriceProducts AS (
    SELECT ProductName, Price
    FROM Products
    WHERE Price > 100
)
SELECT * FROM HighPriceProducts;


#Question 5 - Describe the concept of SQL Normalization and its primary goals. Briefly explain the first three normal forms (1NF, 2NF, 3NF).
#Answer:
#Normalization is the process of organizing data to reduce redundancy and improve data integrity.
#Goals:
#Eliminate duplicate data
#Ensure data consistency
#Improve database efficiency
#1NF: No repeating groups, atomic values only.
#2NF: Must be in 1NF and no partial dependency on primary key.
#3NF: Must be in 2NF and no transitive dependency.


-- Question 6: Create database and tables, then insert records

CREATE DATABASE ECommerceDB;
USE ECommerceDB;

-- Create Tables
CREATE TABLE Categories (
    CategoryID INT PRIMARY KEY,
    CategoryName VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE Products (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100) NOT NULL UNIQUE,
    CategoryID INT,
    Price DECIMAL(10,2) NOT NULL,
    StockQuantity INT,
    FOREIGN KEY (CategoryID) REFERENCES Categories(CategoryID)
);

CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(100) NOT NULL,
    Email VARCHAR(100) UNIQUE,
    JoinDate DATE
);

CREATE TABLE Orders (
    OrderID INT PRIMARY KEY,
    CustomerID INT,
    OrderDate DATE NOT NULL,
    TotalAmount DECIMAL(10,2),
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);

-- Insert Data
INSERT INTO Categories VALUES
(1,'Electronics'),
(2,'Books'),
(3,'Home Goods'),
(4,'Apparel');

INSERT INTO Products VALUES
(101,'Laptop Pro',1,1200.00,50),
(102,'SQL Handbook',2,45.50,200),
(103,'Smart Speaker',1,99.99,150),
(104,'Coffee Maker',3,75.00,80),
(105,'Novel : The Great SQL',2,25.00,120),
(106,'Wireless Earbuds',1,150.00,100),
(107,'Blender X',3,120.00,60),
(108,'T-Shirt Casual',4,20.00,300);

INSERT INTO Customers VALUES
(1,'Alice Wonderland','alice@example.com','2023-01-10'),
(2,'Bob the Builder','bob@example.com','2022-11-25'),
(3,'Charlie Chaplin','charlie@example.com','2023-03-01'),
(4,'Diana Prince','diana@example.com','2021-04-26');

INSERT INTO Orders VALUES
(1001,1,'2023-04-26',1245.50),
(1002,2,'2023-10-12',99.99),
(1003,1,'2023-07-01',145.00),
(1004,3,'2023-01-14',150.00),
(1005,2,'2023-09-24',120.00),
(1006,1,'2023-06-19',20.00);


-- Question 7: Customer order count report

SELECT 
    c.CustomerName,
    c.Email,
    COUNT(o.OrderID) AS TotalNumberOfOrders
FROM Customers c
LEFT JOIN Orders o ON c.CustomerID = o.CustomerID
GROUP BY c.CustomerID, c.CustomerName, c.Email
ORDER BY c.CustomerName;


-- Question 8: Product with category

SELECT 
    p.ProductName,
    p.Price,
    p.StockQuantity,
    c.CategoryName
FROM Products p
JOIN Categories c ON p.CategoryID = c.CategoryID
ORDER BY c.CategoryName, p.ProductName;


-- Question 9: Top 2 expensive products per category using CTE

WITH RankedProducts AS (
    SELECT 
        c.CategoryName,
        p.ProductName,
        p.Price,
        ROW_NUMBER() OVER (PARTITION BY c.CategoryName ORDER BY p.Price DESC) AS rn
    FROM Products p
    JOIN Categories c ON p.CategoryID = c.CategoryID
)
SELECT CategoryName, ProductName, Price
FROM RankedProducts
WHERE rn <= 2;


-- Question 10.1: Top 5 customers by spending

SELECT 
    CONCAT(c.first_name, ' ', c.last_name) AS CustomerName,
    c.email,
    SUM(p.amount) AS TotalSpent
FROM customer c
JOIN payment p ON c.customer_id = p.customer_id
GROUP BY c.customer_id
ORDER BY TotalSpent DESC
LIMIT 5;


-- Question 10.2: Top 3 movie categories by rentals

SELECT 
    cat.name AS CategoryName,
    COUNT(r.rental_id) AS RentalCount
FROM category cat
JOIN film_category fc ON cat.category_id = fc.category_id
JOIN inventory i ON fc.film_id = i.film_id
JOIN rental r ON i.inventory_id = r.inventory_id
GROUP BY cat.name
ORDER BY RentalCount DESC
LIMIT 3;


-- Question 10.3: Films available and never rented

SELECT 
    s.store_id,
    COUNT(i.inventory_id) AS TotalFilms,
    SUM(CASE WHEN r.rental_id IS NULL THEN 1 ELSE 0 END) AS NeverRented
FROM store s
JOIN inventory i ON s.store_id = i.store_id
LEFT JOIN rental r ON i.inventory_id = r.inventory_id
GROUP BY s.store_id;



-- Question 10.4: Monthly revenue for 2023

SELECT 
    MONTH(payment_date) AS Month,
    SUM(amount) AS TotalRevenue
FROM payment
WHERE YEAR(payment_date) = 2023
GROUP BY MONTH(payment_date)
ORDER BY Month;



-- Question 10.5: Frequent customers

SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS CustomerName,
    COUNT(r.rental_id) AS RentalCount
FROM customer c
JOIN rental r ON c.customer_id = r.customer_id
WHERE r.rental_date >= DATE_SUB(CURDATE(), INTERVAL 6 MONTH)
GROUP BY c.customer_id
HAVING COUNT(r.rental_id) > 10;