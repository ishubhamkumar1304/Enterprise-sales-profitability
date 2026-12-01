-- T-SQL practice queries for an imported sales_detail table in SQL Server.
-- Import outputs/sales_detail.csv with numeric revenue, cost, profit columns.
SELECT region, SUM(revenue) AS revenue, SUM(profit) AS profit,
       SUM(profit)*1.0/NULLIF(SUM(revenue),0) AS margin
FROM dbo.sales_detail GROUP BY region;
WITH monthly AS (
 SELECT month, SUM(revenue) AS revenue
 FROM dbo.sales_detail GROUP BY month
), comparison AS (
 SELECT month,revenue,LAG(revenue) OVER(ORDER BY month) AS prior_revenue
 FROM monthly
)
SELECT *, (revenue-prior_revenue)*1.0/NULLIF(prior_revenue,0) AS mom_growth
FROM comparison ORDER BY month;
