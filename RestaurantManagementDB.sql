/*
    Restaurant Management Database
    SQL Server (T-SQL)
    Fictional sample data for portfolio/learning purposes.
*/
IF DB_ID(N'RestaurantManagementDB') IS NULL
    CREATE DATABASE RestaurantManagementDB;
GO
USE RestaurantManagementDB;
GO

DROP TABLE IF EXISTS OrderItems;
DROP TABLE IF EXISTS Orders;
DROP TABLE IF EXISTS MenuItems;
DROP TABLE IF EXISTS Categories;
DROP TABLE IF EXISTS Customers;
DROP TABLE IF EXISTS Employees;
DROP TABLE IF EXISTS DiningTables;
GO

CREATE TABLE DiningTables (
    TableID INT IDENTITY(1,1) PRIMARY KEY,
    TableNumber INT NOT NULL UNIQUE,
    Capacity INT NOT NULL CHECK (Capacity > 0),
    TableStatus NVARCHAR(20) NOT NULL DEFAULT 'Available'
        CHECK (TableStatus IN ('Available','Occupied','Reserved'))
);

CREATE TABLE Employees (
    EmployeeID INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(100) NOT NULL,
    JobTitle NVARCHAR(50) NOT NULL,
    Phone NVARCHAR(20) NULL,
    HireDate DATE NOT NULL
);

CREATE TABLE Customers (
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(100) NOT NULL,
    Phone NVARCHAR(20) NULL,
    Email NVARCHAR(120) NULL UNIQUE
);

CREATE TABLE Categories (
    CategoryID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName NVARCHAR(60) NOT NULL UNIQUE
);

CREATE TABLE MenuItems (
    MenuItemID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryID INT NOT NULL,
    ItemName NVARCHAR(100) NOT NULL,
    Price DECIMAL(10,2) NOT NULL CHECK (Price >= 0),
    IsAvailable BIT NOT NULL DEFAULT 1,
    CONSTRAINT FK_MenuItems_Categories FOREIGN KEY (CategoryID)
        REFERENCES Categories(CategoryID)
);

CREATE TABLE Orders (
    OrderID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT NULL,
    TableID INT NULL,
    EmployeeID INT NOT NULL,
    OrderDate DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    OrderType NVARCHAR(20) NOT NULL
        CHECK (OrderType IN ('Dine-In','Takeaway','Delivery')),
    OrderStatus NVARCHAR(20) NOT NULL DEFAULT 'Pending'
        CHECK (OrderStatus IN ('Pending','Preparing','Completed','Cancelled')),
    CONSTRAINT FK_Orders_Customers FOREIGN KEY (CustomerID)
        REFERENCES Customers(CustomerID),
    CONSTRAINT FK_Orders_Tables FOREIGN KEY (TableID)
        REFERENCES DiningTables(TableID),
    CONSTRAINT FK_Orders_Employees FOREIGN KEY (EmployeeID)
        REFERENCES Employees(EmployeeID)
);

CREATE TABLE OrderItems (
    OrderItemID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT NOT NULL,
    MenuItemID INT NOT NULL,
    Quantity INT NOT NULL CHECK (Quantity > 0),
    UnitPrice DECIMAL(10,2) NOT NULL CHECK (UnitPrice >= 0),
    CONSTRAINT FK_OrderItems_Orders FOREIGN KEY (OrderID)
        REFERENCES Orders(OrderID),
    CONSTRAINT FK_OrderItems_MenuItems FOREIGN KEY (MenuItemID)
        REFERENCES MenuItems(MenuItemID)
);
GO

INSERT INTO DiningTables (TableNumber, Capacity, TableStatus) VALUES
(1,2,'Available'),(2,4,'Occupied'),(3,4,'Available'),(4,6,'Reserved');

INSERT INTO Employees (FullName, JobTitle, Phone, HireDate) VALUES
(N'Ahmed Samir',N'Waiter',N'01000000001','2024-03-10'),
(N'Mona Adel',N'Cashier',N'01000000002','2023-11-15'),
(N'Omar Hany',N'Chef',N'01000000003','2022-06-01');

INSERT INTO Customers (FullName, Phone, Email) VALUES
(N'Sara Ali',N'01100000001',N'sara@example.com'),
(N'Mahmoud Nabil',N'01100000002',N'mahmoud@example.com'),
(N'Noha Tarek',N'01100000003',N'noha@example.com');

INSERT INTO Categories (CategoryName) VALUES
(N'Main Courses'),(N'Drinks'),(N'Desserts');

INSERT INTO MenuItems (CategoryID, ItemName, Price, IsAvailable) VALUES
(1,N'Grilled Chicken',145.00,1),
(1,N'Pasta Alfredo',120.00,1),
(2,N'Fresh Orange Juice',45.00,1),
(2,N'Mineral Water',15.00,1),
(3,N'Chocolate Cake',65.00,1);

INSERT INTO Orders (CustomerID, TableID, EmployeeID, OrderDate, OrderType, OrderStatus) VALUES
(1,1,1,'2026-11-20T13:15:00','Dine-In','Completed'),
(2,NULL,2,'2026-11-20T14:00:00','Takeaway','Completed'),
(3,3,1,'2026-11-21T19:30:00','Dine-In','Preparing');

INSERT INTO OrderItems (OrderID, MenuItemID, Quantity, UnitPrice) VALUES
(1,1,1,145.00),(1,3,2,45.00),
(2,2,1,120.00),(2,5,1,65.00),
(3,1,2,145.00),(3,4,2,15.00);
GO

-- 1. Display the menu with category names.
SELECT m.MenuItemID, m.ItemName, c.CategoryName, m.Price, m.IsAvailable
FROM MenuItems AS m
JOIN Categories AS c ON c.CategoryID = m.CategoryID
ORDER BY c.CategoryName, m.ItemName;

-- 2. Calculate each order's total.
SELECT o.OrderID, o.OrderDate, o.OrderStatus,
       SUM(oi.Quantity * oi.UnitPrice) AS OrderTotal
FROM Orders AS o
JOIN OrderItems AS oi ON oi.OrderID = o.OrderID
GROUP BY o.OrderID, o.OrderDate, o.OrderStatus
ORDER BY o.OrderID;

-- 3. Show order details.
SELECT o.OrderID, c.FullName AS CustomerName, e.FullName AS EmployeeName,
       m.ItemName, oi.Quantity, oi.UnitPrice,
       oi.Quantity * oi.UnitPrice AS LineTotal
FROM Orders AS o
JOIN OrderItems AS oi ON oi.OrderID = o.OrderID
JOIN MenuItems AS m ON m.MenuItemID = oi.MenuItemID
JOIN Employees AS e ON e.EmployeeID = o.EmployeeID
LEFT JOIN Customers AS c ON c.CustomerID = o.CustomerID
ORDER BY o.OrderID;

-- 4. Count orders by status.
SELECT OrderStatus, COUNT(*) AS NumberOfOrders
FROM Orders
GROUP BY OrderStatus;

-- 5. Most ordered menu items.
SELECT m.ItemName, SUM(oi.Quantity) AS UnitsOrdered
FROM OrderItems AS oi
JOIN MenuItems AS m ON m.MenuItemID = oi.MenuItemID
GROUP BY m.ItemName
ORDER BY UnitsOrdered DESC;
GO
