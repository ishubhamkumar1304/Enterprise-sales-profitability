PRAGMA foreign_keys=ON;
CREATE TABLE dim_product(
 product_id TEXT PRIMARY KEY, category TEXT NOT NULL,
 list_price INTEGER NOT NULL CHECK(list_price>=0),
 unit_cost INTEGER NOT NULL CHECK(unit_cost>=0));
CREATE TABLE fact_sales(
 order_id TEXT PRIMARY KEY, order_date TEXT NOT NULL, region TEXT NOT NULL,
 product_id TEXT NOT NULL REFERENCES dim_product(product_id),
 units INTEGER NOT NULL CHECK(units>0), unit_price INTEGER NOT NULL CHECK(unit_price>=0),
 unit_cost INTEGER NOT NULL CHECK(unit_cost>=0));
