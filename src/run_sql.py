"""Step 3: run every query in sql/ against retail.db and save results to outputs/.

Each .sql file becomes outputs/<name>.csv, ready to load into Power BI,
and the first rows are printed so you can read the answer.
"""
import sqlite3
import sys
from pathlib import Path

import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
DB = ROOT / "data" / "processed" / "retail.db"
SQL_DIR = ROOT / "sql"
OUTPUTS = ROOT / "outputs"


def main(only: str | None = None):
    OUTPUTS.mkdir(exist_ok=True)
    files = sorted(SQL_DIR.glob("*.sql"))
    if only:
        files = [f for f in files if only in f.name]
    pd.set_option("display.width", 160, "display.max_columns", 20)
    with sqlite3.connect(DB) as con:
        for f in files:
            result = pd.read_sql_query(f.read_text(encoding="utf-8"), con)
            result.to_csv(OUTPUTS / f"{f.stem}.csv", index=False)
            print(f"\n=== {f.name} ({len(result):,} rows) ===")
            print(result.head(12).to_string(index=False))


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else None)
