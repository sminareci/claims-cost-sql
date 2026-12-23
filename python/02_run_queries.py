"""Run all SQL queries in sql/analysis_queries.sql and save results to outputs/tables/."""
import sqlite3
import pandas as pd

conn = sqlite3.connect("data/claims.db")

with open("sql/analysis_queries.sql") as f:
    sql_text = f.read()

chunks = [s.strip() for s in sql_text.split(";") if s.strip()]
real_statements = []
for s in chunks:
    lines = [ln for ln in s.splitlines()
             if ln.strip() and not ln.strip().startswith("--")]
    if lines:
        real_statements.append("\n".join(lines))

print(f"Found {len(real_statements)} queries\n")

for i, stmt in enumerate(real_statements, 1):
    try:
        df = pd.read_sql_query(stmt, conn)
        out = f"outputs/tables/q{i}.csv"
        df.to_csv(out, index=False)
        print(f"=== Q{i} ===  {len(df)} rows -> {out}")
        print(df.head(5).to_string())
        print()
    except Exception as e:
        print(f"=== Q{i} FAILED ===  {e}\n")

conn.close()
print("Done. Check outputs/tables/ for results.")