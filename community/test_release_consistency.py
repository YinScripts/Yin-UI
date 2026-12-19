import re
from pathlib import Path

root=Path("..") if Path("../src/template").is_dir() else Path("repo")
templates="".join(p.read_text(encoding="utf-8") for p in sorted((root/"src/template").glob("*.txt")))
expected=re.sub(r"--\[\[YINMODULE:([^\]]+)\]\]",lambda m:(root/"src/modules"/m.group(1)).read_text(encoding="utf-8"),templates)
parts=sorted((root/"dist/partes").glob("*.txt"))
assert len(parts)==46 and [p.stem for p in parts]==[f"{i:03}" for i in range(1,47)]
actual="".join(p.read_text(encoding="utf-8") for p in parts)
assert expected==actual
assert "community_navidad" in actual and "yin_yang_community_toggles.json" in actual
assert "--[[YINMODULE:" not in actual
print("OK: 46 fragmentos reconstruyen exactamente la fuente de Yin-UI")
