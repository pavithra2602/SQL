"""Runs every query in queries.sql and prints + saves the results to sql_results.md
Run from repo root:  python retail-sales-sql-analysis/build_database.py && python retail-sales-sql-analysis/run_queries.pyAuthor: Pavithra Menon
"""
import re, sqlite3
from pathlib import Path
import pandas as pd

here = Path(__file__).parent
con = sqlite3.connect(here / "retail.db")
blocks = re.split(r"(?m)^-- (Q\d+:.*)$", (here / "queries.sql").read_text())[1:]
out = ["# SQL Query Results\n"]
for title, sql in zip(blocks[::2], blocks[1::2]):
    df = pd.read_sql(sql.strip().rstrip(";"), con)
    print(f"\n{title}\n{df.to_string(index=False)}")
    out += [f"### {title}\n", "```sql", sql.strip(), "```\n", df.to_markdown(index=False), "\n"]
(here / "sql_results.md").write_text("\n".join(out))
