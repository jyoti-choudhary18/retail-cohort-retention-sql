"""Turn the raw line-item file (95 MB) into one row per order (data/orders.csv).

Only needed to rebuild orders.csv. Usage: python prepare_data.py path/to/online_retail_II.csv
"""
import sys
from pathlib import Path

import pandas as pd

raw = pd.read_csv(sys.argv[1], dtype={"Invoice": str, "StockCode": str})
log = [("raw rows", len(raw))]


def keep(df, mask, label):
    df = df[mask]
    log.append((label, len(df)))
    return df


df = keep(raw, ~raw.duplicated(), "after dropping exact duplicates")
df = keep(df, df["Customer ID"].notna(), "after dropping rows with no customer")
df = keep(df, ~df["Invoice"].str.startswith("C"), "after dropping cancellations")
df = keep(df, (df["Quantity"] > 0) & (df["Price"] > 0), "after dropping zero or negative values")
df = keep(df, df["StockCode"].str.match(r"^\d{5}"), "after dropping postage, fees and adjustments")

df = df.assign(revenue=df["Quantity"] * df["Price"], customer_id=df["Customer ID"].astype(int))
orders = (df.groupby("Invoice")
            .agg(customer_id=("customer_id", "first"), order_date=("InvoiceDate", "min"),
                 country=("Country", "first"), revenue=("revenue", "sum"))
            .reset_index().rename(columns={"Invoice": "order_id"}))
orders["order_date"] = orders["order_date"].str[:10]
orders["revenue"] = orders["revenue"].round(2)
orders.sort_values(["order_date", "order_id"]).to_csv(
    Path(__file__).parent / "data" / "orders.csv", index=False)
for label, rows in log:
    print(f"{rows:>10,}  {label}")
print(f"{len(orders):>10,}  orders written")
