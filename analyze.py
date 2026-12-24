"""Load orders into SQLite, run every query in sql/, save tables and charts.

Usage: python analyze.py
"""
import sqlite3
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import pandas as pd

ROOT = Path(__file__).parent
BLUE = "#1F4E79"


def build_database() -> sqlite3.Connection:
    orders = pd.read_csv(ROOT / "data" / "orders.csv", dtype={"order_id": str})
    assert orders["order_id"].is_unique, "Duplicate orders"
    assert (orders["revenue"] > 0).all(), "Orders must have positive revenue"
    con = sqlite3.connect(ROOT / "retail.db")
    orders.to_sql("orders", con, if_exists="replace", index=False)
    return con


def run_queries(con: sqlite3.Connection) -> dict[str, pd.DataFrame]:
    results = {}
    for path in sorted((ROOT / "sql").glob("*.sql")):
        table = pd.read_sql_query(path.read_text(), con)
        table.to_csv(ROOT / "results" / f"{path.stem}.csv", index=False)
        print(f"\n== {path.stem} ==\n{table.head(24).to_string(index=False)}")
        results[path.stem] = table
    return results


def save(fig, name: str) -> None:
    fig.tight_layout()
    fig.savefig(ROOT / "charts" / name, dpi=150)
    plt.close(fig)


def draw_charts(results: dict[str, pd.DataFrame]) -> None:
    t = results["02_cohort_retention"]
    grid = t[t["months_since_first"].between(1, 12)].pivot(
        index="cohort", columns="months_since_first", values="retention_pct")
    fig, ax = plt.subplots(figsize=(9, 8))
    image = ax.imshow(grid, cmap="Blues", vmin=0, vmax=50, aspect="auto")
    for y, row in enumerate(grid.to_numpy()):
        for x, value in enumerate(row):
            if pd.notna(value):
                ax.text(x, y, f"{value:.0f}", ha="center", va="center", fontsize=8,
                        color="white" if value > 28 else "#1B2733")
    ax.set(title="Share of each cohort ordering again (%)", xlabel="Months since first order",
           ylabel="Month of first order", xticks=range(len(grid.columns)),
           xticklabels=grid.columns, yticks=range(len(grid)), yticklabels=grid.index)
    ax.spines[:].set_visible(False)
    fig.colorbar(image, shrink=0.6, label="Retention (%)")
    save(fig, "cohort_retention.png")

    for key, x, y, title, xlabel, ylabel, name in [
        ("03_next_order_probability", "order_number", "next_order_within_90d_pct",
         "Customers with more orders are more likely to return", "After order number",
         "Ordered again within 90 days (%)", "next_order_probability.png"),
        ("05_revenue_concentration", "decile", "revenue_share_pct",
         "The top 10% of customers bring in most of the revenue",
         "Customer decile (1 = highest spenders)", "Share of revenue (%)",
         "revenue_concentration.png"),
    ]:
        t = results[key]
        fig, ax = plt.subplots(figsize=(8, 4.5))
        ax.bar_label(ax.bar(t[x], t[y], color=BLUE), fmt="%.1f", padding=2)
        ax.set(title=title, xlabel=xlabel, ylabel=ylabel, xticks=t[x])
        ax.spines[["top", "right"]].set_visible(False)
        save(fig, name)


if __name__ == "__main__":
    for folder in ("results", "charts"):
        (ROOT / folder).mkdir(exist_ok=True)
    connection = build_database()
    try:
        draw_charts(run_queries(connection))
    finally:
        connection.close()
