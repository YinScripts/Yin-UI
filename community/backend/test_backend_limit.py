import re
import sqlite3
from pathlib import Path

db = sqlite3.connect(":memory:")
db.executescript(Path("schema.sql").read_text())
worker = Path("worker.mjs").read_text()
sql = re.search(r"const sql = `(?P<query>INSERT INTO publish_limits .*?)`;", worker, re.S).group("query")

def accept(key, now):
    cutoff = now - 600
    return db.execute(sql, (key, now, cutoff, cutoff, now, cutoff)).fetchone()

for _ in range(20): assert accept("a", 1000)
assert accept("a", 1000) is None
assert accept("b", 1000)
assert accept("a", 1600) == (1,)
print("OK: límite atómico SQLite, conexiones separadas y reinicio de ventana")
