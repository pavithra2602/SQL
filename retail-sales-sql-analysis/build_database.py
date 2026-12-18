"""Loads the CSVs into a SQLite database (retail.db) so all SQL runs with zero setup.
Run from repo root:  python retail-sales-sql-analysis/build_database.pyAuthor: Pavithra Menon
"""
import sqlite3
from pathlib import Path
import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
db = Path(__file__).parent / "retail.db"
db.unlink(missing_ok=True)
con = sqlite3.connect(db)
con.executescript((Path(__file__).parent / "schema.sql").read_text())
for table in ["customers", "orders"]:
    src = "customers.csv" if table == "customers" else "retail_sales.csv"
    df = pd.read_csv(ROOT / "data" / src)
    cols = [r[1] for r in con.execute(f"PRAGMA table_info({table})")]
    df[cols].to_sql(table, con, if_exists="append", index=False)
con.commit()
print({t: con.execute(f"SELECT COUNT(*) FROM {t}").fetchone()[0] for t in ["customers", "orders"]}, "->", db)
