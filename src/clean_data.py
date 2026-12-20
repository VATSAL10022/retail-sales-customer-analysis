"""Step 2: clean the raw data and load it into a SQLite database.

Input : data/raw/online_retail_II.xlsx   (two sheets: 2009-2010 and 2010-2011)
Output: data/processed/sales_clean.csv    (one row per valid sales line)
        data/processed/retail.db          (SQLite table `sales` for the SQL step)
        outputs/data_quality_report.md    (what was removed and why)
"""
import sqlite3
from pathlib import Path

import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
RAW = ROOT / "data" / "raw" / "online_retail_II.xlsx"
PROCESSED = ROOT / "data" / "processed"
OUTPUTS = ROOT / "outputs"


def load_raw(path: Path) -> pd.DataFrame:
    print("Reading Excel (this takes 1-3 minutes for ~1M rows) ...")
    sheets = pd.read_excel(path, sheet_name=None, dtype={"Invoice": str, "StockCode": str})
    df = pd.concat(sheets.values(), ignore_index=True)
    return df.rename(columns={
        "Invoice": "invoice", "StockCode": "stock_code", "Description": "description",
        "Quantity": "quantity", "InvoiceDate": "invoice_date", "Price": "unit_price",
        "Customer ID": "customer_id", "Country": "country",
    })


def clean(df: pd.DataFrame) -> tuple[pd.DataFrame, list[tuple[str, int]]]:
    """Apply each rule in order and record how many rows it removed."""
    log = [("Raw rows", len(df))]

    def step(name, mask):
        nonlocal df
        removed = int((~mask).sum())
        df = df[mask]
        log.append((name, removed))

    df = df.drop_duplicates()
    log.append(("Exact duplicate rows removed (incl. overlap between sheets)", log[0][1] - len(df)))

    step("Cancelled invoices (invoice starts with 'C')", ~df["invoice"].str.startswith("C"))
    step("Non-positive quantity (returns/adjustments)", df["quantity"] > 0)
    step("Non-positive price", df["unit_price"] > 0)
    # Real products have codes starting with 5 digits; POST, DOT, M, BANK CHARGES etc. are fees.
    step("Non-product codes (postage, fees, manual adjustments)", df["stock_code"].str.match(r"^\d{5}"))
    step("Missing customer ID", df["customer_id"].notna())

    df = df.copy()
    df["customer_id"] = df["customer_id"].astype(int)
    df["description"] = df["description"].fillna("").str.strip().str.upper()
    df["invoice_date"] = pd.to_datetime(df["invoice_date"])
    df["revenue"] = (df["quantity"] * df["unit_price"]).round(2)
    df["invoice_month"] = df["invoice_date"].dt.strftime("%Y-%m")
    log.append(("Clean rows", len(df)))
    return df, log


def write_report(log, df):
    OUTPUTS.mkdir(exist_ok=True)
    lines = ["# Data quality report\n", "| Step | Rows |", "|---|---|"]
    lines += [f"| {name} | {n:,} |" for name, n in log]
    lines += [
        "",
        f"- Date range: {df['invoice_date'].min():%Y-%m-%d} to {df['invoice_date'].max():%Y-%m-%d}",
        f"- Customers: {df['customer_id'].nunique():,} · Invoices: {df['invoice'].nunique():,} · "
        f"Products: {df['stock_code'].nunique():,} · Countries: {df['country'].nunique()}",
        f"- Total revenue: £{df['revenue'].sum():,.0f}",
    ]
    (OUTPUTS / "data_quality_report.md").write_text("\n".join(lines), encoding="utf-8")
    print("\n".join(lines))


def main():
    PROCESSED.mkdir(parents=True, exist_ok=True)
    df, log = clean(load_raw(RAW))
    df.to_csv(PROCESSED / "sales_clean.csv", index=False)

    db = PROCESSED / "retail.db"
    db.unlink(missing_ok=True)
    with sqlite3.connect(db) as con:
        out = df.assign(invoice_date=df["invoice_date"].dt.strftime("%Y-%m-%d %H:%M:%S"))
        out.to_sql("sales", con, index=False)
        con.execute("CREATE INDEX idx_sales_customer ON sales(customer_id)")
        con.execute("CREATE INDEX idx_sales_month ON sales(invoice_month)")
    write_report(log, df)
    print(f"\nSaved {PROCESSED / 'sales_clean.csv'} and {db}")


if __name__ == "__main__":
    main()
