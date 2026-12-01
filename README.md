# Power BI Desktop practice guide

Import outputs/sales_detail.csv and set revenue, cost, profit and units to whole numbers. Convert order_date to Date. Create these measures:

```DAX
Revenue = SUM(sales_detail[revenue])
Cost = SUM(sales_detail[cost])
Gross Profit = [Revenue] - [Cost]
Gross Margin = DIVIDE([Gross Profit], [Revenue])
Orders = DISTINCTCOUNT(sales_detail[order_id])
Average Order Value = DIVIDE([Revenue], [Orders])
```

Add KPI cards, a monthly revenue and gross profit chart, category and regional bar charts, and slicers for region and category. Confirm totals against outputs/summary.json. Save the PBIX in Power BI Desktop after completing the exercise.

The Excel report is included and verified. Power BI Desktop and SQL Server require separate execution.
