USE OnlineRetail;
GO

-- ============================================================
-- Online Retail II - sales analysis
-- Period: Sep - Dec 2010 | 197,931 rows | 9,386 invoices
-- ============================================================

-- 1) Revenue by day of week
-- Note: no invoices on Saturdays - the business is closed that day
SELECT DATENAME(WEEKDAY, InvoiceDate) AS DayName,
       SUM(TotalPrice) AS Revenue
FROM dbo.Sales
GROUP BY DATENAME(WEEKDAY, InvoiceDate)
ORDER BY Revenue ASC;

-- 2) Net revenue and returns value
-- SUM already nets negative rows against positive ones,
-- so the first column is net revenue, not gross
SELECT SUM(TotalPrice) AS NetRevenue,
       SUM(CASE WHEN Quantity < 0 THEN TotalPrice ELSE 0 END) AS ReturnsValue
FROM dbo.Sales;

-- 3) Monthly revenue
-- December is a partial month: data ends on 9 Dec 2010
SELECT YEAR(InvoiceDate) AS Yr,
       MONTH(InvoiceDate) AS Mn,
       SUM(TotalPrice) AS Revenue
FROM dbo.Sales
GROUP BY YEAR(InvoiceDate), MONTH(InvoiceDate)
ORDER BY Yr, Mn;

-- 4) Top 10 products by revenue
-- Non-product codes excluded: postage, discounts, manual entries, bank fees
SELECT TOP 10 StockCode,
       Description,
       SUM(TotalPrice) AS Revenue
FROM dbo.Sales
WHERE StockCode NOT IN ('POST','D','M','C2','DOT','BANK CHARGES','AMAZONFEE','PADS','CRUK')
GROUP BY StockCode, Description
ORDER BY Revenue DESC;

-- 5) Top 10 customers by revenue, with country
SELECT TOP 10 s.Customer_ID,
       c.Country,
       SUM(s.TotalPrice) AS Revenue
FROM dbo.Sales AS s
JOIN dbo.Customers AS c ON c.Customer_ID = s.Customer_ID
GROUP BY s.Customer_ID, c.Country
ORDER BY Revenue DESC;

-- 6) Revenue by country (top 5)
-- The UK alone accounts for about 87% of total revenue
SELECT TOP 5 Country,
       SUM(TotalPrice) AS Revenue
FROM dbo.Sales
GROUP BY Country
ORDER BY Revenue DESC;

-- 7) Largest invoice and average invoice value
-- One invoice spans many rows, so aggregate per invoice first
SELECT Invoice,
       SUM(TotalPrice) AS InvoiceTotal
INTO #invoices
FROM dbo.Sales
GROUP BY Invoice;

SELECT MAX(InvoiceTotal) AS MaxInvoice,
       AVG(InvoiceTotal) AS AvgInvoice
FROM #invoices;

-- 8) Customers with no invoice in the period
-- The Customers table covers two years of data, so this means
-- "no purchase in this window", not "never purchased"
SELECT c.Customer_ID, c.Country
FROM dbo.Customers AS c
LEFT JOIN dbo.Sales AS s ON s.Customer_ID = c.Customer_ID
WHERE s.Invoice IS NULL;

-- 9) Products with no sales in the period
SELECT p.StockCode, p.Description
FROM dbo.Products AS p
LEFT JOIN dbo.Sales AS s ON s.StockCode = p.StockCode
WHERE s.Invoice IS NULL
  AND p.StockCode NOT IN ('POST','D','M','C2','DOT','BANK CHARGES','AMAZONFEE','PADS','CRUK')
  AND LOWER(p.Description) NOT LIKE '%damage%';

-- 10) Customers with exactly one invoice
-- DISTINCT is required: one invoice contains multiple line items
SELECT Customer_ID,
       COUNT(DISTINCT Invoice) AS Invoices
FROM dbo.Sales
WHERE Customer_ID IS NOT NULL
GROUP BY Customer_ID
HAVING COUNT(DISTINCT Invoice) = 1;
