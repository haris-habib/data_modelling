-- ============================================================
--  Database Schema for Little Lemon Project
-- ============================================================

-- -------------------------
-- 1. MenuItems Table
-- -------------------------
CREATE TABLE MenuItems (
    ItemID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(255),
    Type VARCHAR(100),
    Price INT
);

-- -------------------------
-- 2. Menus Table
-- -------------------------
CREATE TABLE Menus (
    MenuID INT,
    ItemID INT,
    Cuisine VARCHAR(100),
    PRIMARY KEY (MenuID, ItemID)
);

-- -------------------------
-- 3. Bookings Table
-- -------------------------
CREATE TABLE Bookings (
    BookingID INT AUTO_INCREMENT PRIMARY KEY,
    TableNo INT NOT NULL,
    GuestFirstName VARCHAR(100),
    GuestLastName VARCHAR(100),
    BookingSlot TIME NOT NULL,
    EmployeeID INT
);

-- -------------------------
-- 4. Orders Table
-- -------------------------
CREATE TABLE Orders (
    OrderID INT,
    TableNo INT,
    MenuID INT,
    BillAmount INT,
    Quantity INT,
    PRIMARY KEY (OrderID, TableNo)
);

-- -------------------------
-- 5. Employees Table
-- -------------------------
CREATE TABLE Employees (
    EmployeeID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(255),
    Role VARCHAR(100),
    Address VARCHAR(255),
    Contact_Number INT,
    Email VARCHAR(255),
    Annual_Salary VARCHAR(100)
);

-- ============================================================
--  Stored Procedures
-- ============================================================

-- -------------------------
-- Procedure: PeakHours
-- -------------------------
CREATE PROCEDURE PeakHours()
BEGIN
    SELECT 
        HOUR(BookingSlot) AS BookingHour,
        COUNT(*) AS TotalBookings
    FROM Bookings
    GROUP BY HOUR(BookingSlot)
    ORDER BY COUNT(HOUR(BookingSlot));
END;

-- -------------------------
-- Procedure: GuestStatus
-- -------------------------
CREATE PROCEDURE GuestStatus()
BEGIN
    SELECT 
        B.BookingID,
        CONCAT(B.GuestFirstName, ' ', B.GuestLastName) AS GuestName,
        B.BookingSlot,
        E.Name AS AssignedEmployee
    FROM Bookings AS B
    INNER JOIN Employees AS E 
        ON B.EmployeeID = E.EmployeeID;
END;

-- -------------------------
-- Procedure: BasicSalesReport
-- -------------------------
CREATE PROCEDURE IF NOT EXISTS BasicSalesReport()
BEGIN
    SELECT 
        SUM(BillAmount) AS TotalSales,
        AVG(BillAmount) AS AverageBill,
        MIN(BillAmount) AS MinimumBill,
        MAX(BillAmount) AS MaximumBill
    FROM Orders;
END;

-- ============================================================
--  Analytical Queries
-- ============================================================

-- Manager Names
SELECT 
    Name, 
    EmployeeID
FROM Employees
WHERE Role = 'Manager';

-- Employee with Highest Salary
SELECT 
    Name, 
    Role
FROM Employees
WHERE Annual_Salary = (SELECT MAX(Annual_Salary) FROM Employees);

-- Bookings Between 18:00 and 20:00
SELECT 
    COUNT(BookingID) AS EveningBookings
FROM Bookings
WHERE HOUR(BookingSlot) BETWEEN 18 AND 20;

-- Guests Waiting to be Seated
SELECT 
    B.BookingID
FROM Bookings AS B
INNER JOIN Employees AS E 
    ON B.EmployeeID = E.EmployeeID
WHERE E.Role = 'Receptionist'
ORDER BY B.BookingSlot;

-- Show First 3 Bookings with Assigned Employee
SELECT 
    B.BookingSlot,
    CONCAT(B.GuestFirstName, ' ', B.GuestLastName) AS GuestFullName,
    E.Name AS AssignedEmployee,
    E.EmployeeID
FROM Bookings AS B
INNER JOIN Employees AS E 
    ON B.EmployeeID = E.EmployeeID
ORDER BY B.BookingSlot ASC
LIMIT 3;
