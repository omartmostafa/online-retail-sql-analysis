IF DB_ID('OnlineRetail') IS NULL
    CREATE DATABASE OnlineRetail;
GO

USE OnlineRetail;
GO

IF OBJECT_ID('dbo.Sales', 'U') IS NOT NULL DROP TABLE dbo.Sales;
IF OBJECT_ID('dbo.Products', 'U') IS NOT NULL DROP TABLE dbo.Products;
IF OBJECT_ID('dbo.Customers', 'U') IS NOT NULL DROP TABLE dbo.Customers;
GO

CREATE TABLE dbo.Sales (
    Invoice      varchar(10)    NOT NULL,
    StockCode    varchar(20)    NOT NULL,
    Description  nvarchar(100)  NULL,
    Quantity     int            NOT NULL,
    InvoiceDate  datetime2(0)   NOT NULL,
    Price        decimal(12,4)  NOT NULL,
    Customer_ID  int            NULL,
    Country      nvarchar(50)   NOT NULL,
    TotalPrice   decimal(18,4)  NOT NULL
);
GO

CREATE TABLE dbo.Products (
    StockCode    varchar(20)    NOT NULL,
    Description  nvarchar(100)  NULL
);
GO

CREATE TABLE dbo.Customers (
    Customer_ID  int            NOT NULL,
    Country      nvarchar(50)   NOT NULL
);
GO
