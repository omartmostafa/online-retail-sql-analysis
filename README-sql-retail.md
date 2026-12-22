# Online Retail II — SQL Sales Analysis

Sales analysis of a UK-based online giftware retailer, written in T-SQL on SQL Server. The goal was to answer the questions a business actually asks — when do we sell, what sells, who buys, who leaves — using SQL rather than a notebook.

## Data

| | |
|---|---|
| Source | [UCI Machine Learning Repository — Online Retail II](https://archive.ics.uci.edu/dataset/502/online+retail+ii) |
| Period | 1 Sep 2010 – 9 Dec 2010 |
| Rows | 197,931 |
| Invoices | 9,386 |
| Customers | 3,034 |
| Countries | 34 |

The full dataset covers two years. This project uses the Sep–Dec 2010 slice so the import stays fast and there are four months to compare.

## Schema

Three tables, so the join questions are real joins:

```
Sales      (Invoice, StockCode, Description, Quantity, InvoiceDate,
            Price, Customer_ID, Country, TotalPrice)
Products   (StockCode, Description)          -- full catalogue, 4,275 rows
Customers  (Customer_ID, Country)            -- all customers, 4,383 rows
```

`Products` and `Customers` are built from the full two years while `Sales` holds four months, so some products and customers never appear in the sales window. That is what makes the "no activity" questions meaningful.

## How to run

1. Run `setup.sql` — creates the database and the three tables.
2. Import `data/sales.csv`, `data/products.csv`, `data/customers.csv` into the matching tables.
3. Check the row counts: `197931`, `4275`, `4383`.
4. Run `queries.sql`.

## Key findings

**Revenue is highly concentrated by country.** The UK alone produced 3,191,238 of 3,685,756 net revenue — about 87%. The largest export market, Ireland, is 1,067,560.

**The business runs Monday to Friday.** There is not a single invoice on a Saturday. Monday is the strongest day (747,609) and Sunday the weakest (373,983).

**Returns are 6.6% of gross.** Gross revenue before returns is 3,946,598; returns come to 260,842, leaving 3,685,756 net.

**Nearly half of buyers never come back.** 1,301 of the 3,034 customers in the period placed exactly one invoice — 43%.

**A fifth of the catalogue is dormant.** 825 of 4,275 products recorded no sale at all across four months.

**Invoices are small but skewed.** The average invoice is 392.69, but the largest single invoice is 49,845 — 127 times the average, a wholesale order that pulls the mean well above the typical invoice.

## Data quality decisions

These are recorded in the queries themselves because they change the numbers:

- **Non-product codes excluded** from product rankings: `POST`, `DOT` (postage), `D` (discount), `M` (manual entry), `C2` (carriage), `BANK CHARGES`, `AMAZONFEE`, `PADS`, `CRUK`. Without this, postage charges rank as the top "product".
- **`damages` rows excluded** by description as well as code, because one damage entry sits under a normal product code.
- **December is partial.** Data ends 9 Dec, so its 378,269 is not comparable to a full month and should not be read as a collapse in sales.
- **"No invoice in the period" is not "churned."** `Customers` covers two years, so question 8 identifies customers inactive in this four-month window, not customers who never bought.
- **`COUNT(DISTINCT Invoice)`** everywhere invoices are counted: one invoice contains many line items, so a plain `COUNT` counts rows, not orders.

## Queries

| # | Question | SQL techniques |
|---|---|---|
| 1 | Revenue by day of week | `DATENAME`, `GROUP BY`, `ORDER BY` |
| 2 | Net revenue and returns value | `SUM`, `CASE WHEN` |
| 3 | Monthly revenue | `YEAR`, `MONTH`, `GROUP BY` |
| 4 | Top 10 products by revenue | `TOP`, `NOT IN`, `GROUP BY` |
| 5 | Top 10 customers with country | `INNER JOIN`, `GROUP BY` |
| 6 | Revenue by country | `TOP`, `GROUP BY` |
| 7 | Largest and average invoice | temp table, `MAX`, `AVG` |
| 8 | Customers with no invoice | `LEFT JOIN` + `IS NULL` |
| 9 | Products with no sales | `LEFT JOIN` + `IS NULL`, `NOT LIKE` |
| 10 | Customers with one invoice | `COUNT(DISTINCT)`, `HAVING` |

## Limitations

- Four months only, so seasonality cannot be assessed — the period stops before Christmas trading.
- No cost data, so this is revenue analysis, not profitability.
- Customer-level conclusions are limited by the short window.

## Author

Omar Mohamed — Computer Engineering student, Ain Shams University.
[GitHub](https://github.com/omartmostafa) · [LinkedIn](https://www.linkedin.com/in/omar-mohamed-49a2aa384/)
