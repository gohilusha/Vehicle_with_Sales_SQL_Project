-- Vehicle_with_Sales SQL Project
-- Tables Three
-- Cars Data (20 Rows)
-- Customers Data (15 Rows)
-- Sales Data (15 Rows)


DROP TABLE Cars
DROP TABLE Customers_ByCars
DROP TABLE SalesByCars


CREATE DATABASE Vehicle_with_Sales
GO

USE Vehicle_with_Sales;
GO


CREATE TABLE Cars (
    CarID INT PRIMARY KEY,
    CarName VARCHAR(50),
    Brand VARCHAR(50),
    Price DECIMAL(10,2),
    YearModel INT
)

CREATE TABLE Customers_ByCars (
    CustomerID INT PRIMARY KEY,
    CustName VARCHAR(55),
    Phone VARCHAR(15),
    City VARCHAR(30)
)

CREATE TABLE SalesByCars (
    SaleID INT PRIMARY KEY,
    CustomerID INT,
    CarID INT,
    SaleDate DATE,
    Amount DECIMAL(10,2),
    FOREIGN KEY (CustomerID) REFERENCES Customers_ByCars(CustomerID),
    FOREIGN KEY (CarID) REFERENCES Cars(CarID)
)

INSERT INTO Cars VALUES
(701,'Swift','Maruti',600000,2023),
(702,'Creta','Hyundai',1300000,2024),
(703,'Fortuner','Toyota',3800000,2023),
(704,'i20','Hyundai',900000,2022),
(705,'Venue','Hyundai',1100000,2023),
(706,'City','Honda',1500000,2024),
(707,'XUV700','Mahindra',2350000,2023),
(708,'Thar','Mahindra',1800000,2023),
(709,'Jimny','Maruti',1400000,2023),
(710,'Baleno','Maruti',850000,2024),
(711,'Harrier','Tata',2200000,2022),
(712,'Nexon','Tata',1200000,2024),
(713,'Altroz','Tata',900000,2024),
(714,'Kushaq','Skoda',1700000,2023),
(715,'Slavia','Skoda',1600000,2024),
(716,'Compass','Jeep',2400000,2022),
(717,'Hector','MG',2100000,2023),
(718,'Astor','MG',1500000,2023),
(719,'Kia Seltos','Kia',1900000,2023),
(720,'Kia Sonet','Kia',1300000,NULL)


INSERT INTO Customers_ByCars VALUES
(101,'Amit Shah','9876543210','Vadodara'),
(102,'Riya Patel','9123456780','Ahmedabad'),
(103,'PL Rajput','9998887776','Surat'),
(104,'KHUSHI Mehta','9898989898','Mumbai'),
(105,'Priya Singh','7878787878','Delhi'),
(106,'Anita Joshi',NULL,'Rajkot'),
(107,'Karan Shah','9090909090','Bhavnagar'),
(108,'Vijay Parmar',NULL,'Baroda'),
(109,'Roshni Patel','8787878787','Indore'),
(110,'Neha Parmar',NULL,NULL),
(111,'Hardik Rana','8989898989','Surat'),
(112,'Mihir Desai',NULL,'Vadodara'),
(113,'Yash Modi','9091919191','Mumbai'),
(114,'Meera Shah','9191919191','Goa'),
(115,'Kishan Joshi',NULL,'Rajkot')


INSERT INTO SalesByCars VALUES
(501,101,701,'2024-10-10',600000),
(502,102,703,'2024-11-05',3800000),
(503,103,704,'2024-11-15',900000),
(504,104,705,'2024-09-20',1100000),
(505,105,706,'2024-04-18',1500000),
(506,106,707,'2024-03-12',2350000),
(507,107,708,'2024-06-10',1800000),
(508,108,709,'2024-07-22',1400000),
(509,109,710,'2024-08-10',850000),
(510,110,711,'2024-05-09',2200000),
(511,111,712,'2024-01-11',1200000),
(512,112,713,'2024-02-21',900000),
(513,113,714,'2024-04-30',1700000),
(514,114,715,'2024-10-12',1600000),
(515,115,716,'2024-11-18',2400000)

SELECT * FROM Cars
SELECT * FROM SalesByCars
SELECT * FROM Customers_ByCars

--TotalRevenue
SELECT SUM(Amount) AS TotalRevenue
FROM SalesByCars

--Revenue by Brand
SELECT 
    c.Brand,
    SUM(s.Amount) AS TotalRevenue
FROM SalesByCars s
JOIN Cars c ON s.CarID = c.CarID
GROUP BY c.Brand
ORDER BY TotalRevenue DESC

--Top 5 Expensive Sales
SELECT TOP 5 *
FROM SalesByCars
ORDER BY Amount DESC

--Monthly Sales Trend
SELECT 
    FORMAT(SaleDate, 'yyyy-MM-dd') AS Month,
    SUM(Amount) AS MonthlyRevenue
FROM SalesByCars
GROUP BY FORMAT(SaleDate, 'yyyy-MM-dd')
ORDER BY Month;


--Cars table use with
--Carid, CarName,Brand,	Price,YearModel
--CarID	Sw___	Mar___	
--use in sp with like operators with sp 

--Joins data with sp SalesByCars & Customers_ByCars
--also like operators use sp with CustomerID,	CustName,	SaleDate, Amount

--Two Stored Procedures 
--Stored Procedure to search cars using LIKE

ALTER PROCEDURE GetCarsByBrand
@BrandName VARCHAR(150)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        CarID,
        CarName,
        Brand,
        Price,
        YearModel
    FROM Cars
    WHERE CarName LIKE '%' + @BrandName + '%'
       OR Brand LIKE '%' + @BrandName + '%';
END
GO

EXEC GetCarsByBrand 'Mar';
EXEC GetCarsByBrand 'Tat'; 
EXEC GetCarsByBrand 'TO';
EXEC GetCarsByBrand 'M'; 


SELECT * FROM SalesByCars
SELECT * FROM Customers_ByCars

ALTER PROCEDURE GetSalesReport 
    @CustomerID VARCHAR(50) = NULL,
    @CarID VARCHAR(50) = NULL, 
    @CustName VARCHAR(50) = NULL, 
    @SaleDate VARCHAR(50) = NULL, 
    @Amount VARCHAR(50) = NULL 
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        s.SaleID, 
        s.CustomerID,
        c.CustName, 
        s.CarID, 
        s.SaleDate, 
        s.Amount
    FROM SalesByCars s 
    INNER JOIN Customers_ByCars c 
        ON s.CustomerID = c.CustomerID 
    WHERE 
        (@CustomerID IS NULL OR s.CustomerID LIKE '%' + @CustomerID + '%') 
        AND (@CarID IS NULL OR s.CarID LIKE '%' + @CarID + '%') 
        AND (@CustName IS NULL OR c.CustName LIKE '%' + @CustName + '%') 
        AND (@SaleDate IS NULL OR s.SaleDate LIKE '%' + @SaleDate + '%') 
        AND (@Amount IS NULL OR s.Amount LIKE '%' + @Amount + '%');
END
GO


EXEC GetSalesReport 
@CustName = 'neha',
@SaleDate = '2024',
@Amount = '2200000'
