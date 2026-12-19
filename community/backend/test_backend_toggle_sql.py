import json
import sqlite3
from pathlib import Path

db=sqlite3.connect(":memory:")
db.executescript(Path("schema.sql").read_text())
rows=[("a",{"version":1}), ("b",{"kind":"toggle","version":1}), ("c",{"kind":"other","version":1})]
for ident,payload in rows:
    db.execute("INSERT INTO posts(id,title,description,author,author_id,category,image,payload,created_at) VALUES(?,?,?,?,?,?,?,?,?)",
               (ident,ident,"","user","1","config","",json.dumps(payload),"2026-01-01"))
config=[r[0] for r in db.execute("SELECT id FROM posts WHERE category = ? AND json_extract(payload, '$.kind') IS NOT 'toggle' AND json_extract(payload, '$.kind') IS NOT 'other'",("config",))]
toggles=[r[0] for r in db.execute("SELECT id FROM posts WHERE category = ? AND json_extract(payload, '$.kind') = 'toggle'",("config",))]
others=[r[0] for r in db.execute("SELECT id FROM posts WHERE category = ? AND json_extract(payload, '$.kind') = 'other'",("config",))]
assert config==["a"] and toggles==["b"] and others==["c"]
print("OK: SQLite separa configuraciones, toggles y generales")
