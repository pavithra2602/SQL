# Retail Sales SQL Analysis

_Author: Pavithra Menon_
12 business questions answered with SQL, progressing from basic to advanced:
`GROUP BY`, `HAVING`, `JOIN`, `LEFT JOIN`, `CASE`, subqueries, **CTEs**, **window functions** (`RANK`, `LAG`, running totals).

**Run (SQLite - no install needed):**
```bash
python retail-sales-sql-analysis/build_database.py
python retail-sales-sql-analysis/run_queries.py      # prints results + writes sql_results.md
```
Or open `schema.sql` / `queries.sql` directly in MySQL Workbench, DBeaver, or SQL Server
(change `strftime` to `DATE_FORMAT` / `FORMAT` for MySQL / SQL Server).
