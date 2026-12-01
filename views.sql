CREATE VIEW sales_detail AS
SELECT f.order_id, f.order_date, substr(f.order_date,1,7) AS month, f.region,
       p.category, f.product_id, f.units, f.unit_price, f.unit_cost,
       f.units*f.unit_price AS revenue, f.units*f.unit_cost AS cost,
       f.units*(f.unit_price-f.unit_cost) AS profit
FROM fact_sales f JOIN dim_product p ON f.product_id=p.product_id;
CREATE VIEW monthly_kpis AS
SELECT month, COUNT(*) AS orders, SUM(revenue) AS revenue, SUM(cost) AS cost,
SUM(profit) AS profit, ROUND(100.0*SUM(profit)/NULLIF(SUM(revenue),0),2) AS margin_pct
FROM sales_detail GROUP BY month ORDER BY month;
CREATE VIEW regional_kpis AS
SELECT region, COUNT(*) AS orders, SUM(revenue) AS revenue, SUM(cost) AS cost,
SUM(profit) AS profit, ROUND(100.0*SUM(profit)/NULLIF(SUM(revenue),0),2) AS margin_pct
FROM sales_detail GROUP BY region ORDER BY revenue DESC;
CREATE VIEW category_kpis AS
SELECT category, COUNT(*) AS orders, SUM(revenue) AS revenue, SUM(cost) AS cost,
SUM(profit) AS profit, ROUND(100.0*SUM(profit)/NULLIF(SUM(revenue),0),2) AS margin_pct
FROM sales_detail GROUP BY category ORDER BY revenue DESC;
