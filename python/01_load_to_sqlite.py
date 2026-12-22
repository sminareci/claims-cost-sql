"""Load the CMS Outpatient Hospitals CSV into SQLite for SQL analysis."""
import glob
import pandas as pd
import sqlite3

csv_files = glob.glob("data/raw/*.csv")
assert csv_files, "No CSV found in data/raw/ — did the upload finish?"
print("Loading:", csv_files[0])

df = pd.read_csv(csv_files[0], low_memory=False)
print("Shape:", df.shape)
print("\nColumns:")
for c in df.columns:
    print("  -", c)

print("\nPreview:")
print(df.head(3).to_string())

conn = sqlite3.connect("data/claims.db")
df.to_sql("outpatient_hospitals", conn, if_exists="replace", index=False)
conn.close()
print("\nWrote data/claims.db (table: outpatient_hospitals)")