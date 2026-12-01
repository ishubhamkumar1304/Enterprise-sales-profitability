"""Reproducible synthetic sales warehouse, validation and reporting."""
from pathlib import Path
import sqlite3
import random
import csv
import json

ROOT = Path(__file__).resolve().parent
DATA = ROOT / "data"
OUT = ROOT / "outputs"

def generate():
    rng = random.Random(42)
    regions = ["North", "South", "East", "West"]
    products = [("P01","Office",1200,720),("P02","Electronics",3200,2150),("P03","Home",1850,1150),("P04","Office",800,420)]
    rows = []
    for month in range(1, 13):
        for i in range(60):
            product, category, price, cost = rng.choice(products)
            units = rng.randint(1, 9)
            rows.append([f"O{len(rows)+1:04d}",f"2026-{month:02d}-{rng.randint(1,28):02d}",rng.choice(regions),product,units,price,cost])
    return products, rows

def write_csv(path, headers, rows):
    with path.open("w",newline="",encoding="utf-8") as file:
        writer=csv.writer(file)
        writer.writerow(headers)
        writer.writerows(rows)

def run():
    DATA.mkdir(exist_ok=True)
    OUT.mkdir(exist_ok=True)
    products, rows = generate()
    assert len({row[0] for row in rows})==len(rows)
    assert all(row[4]>0 and row[5]>=row[6]>=0 for row in rows)
    write_csv(DATA/"products.csv",["product_id","category","list_price","unit_cost"],products)
    write_csv(DATA/"orders.csv",["order_id","order_date","region","product_id","units","unit_price","unit_cost"],rows)
    with sqlite3.connect(":memory:") as db:
        db.executescript((ROOT/"sql/schema.sql").read_text())
        db.executemany("INSERT INTO dim_product VALUES (?,?,?,?)",products)
        db.executemany("INSERT INTO fact_sales VALUES (?,?,?,?,?,?,?)",rows)
        db.executescript((ROOT/"sql/views.sql").read_text())
        detail=db.execute("SELECT * FROM sales_detail ORDER BY order_id")
        write_csv(OUT/"sales_detail.csv",[x[0] for x in detail.description],detail.fetchall())
        for name in ("monthly_kpis","regional_kpis","category_kpis"):
            cursor=db.execute(f"SELECT * FROM {name}")
            write_csv(OUT/f"{name}.csv",[x[0] for x in cursor.description],cursor.fetchall())
        count,revenue,cost=db.execute("SELECT COUNT(*), SUM(revenue), SUM(cost) FROM sales_detail").fetchone()
    independent=sum(row[4]*row[5] for row in rows)
    assert count==len(rows)==720 and revenue==independent
    summary={"orders":count,"revenue":revenue,"cost":cost,"profit":revenue-cost,"gross_margin_pct":round(100*(revenue-cost)/revenue,2)}
    (OUT/"summary.json").write_text(json.dumps(summary,indent=2))
    print(json.dumps(summary,indent=2))

if __name__=="__main__":
    run()
