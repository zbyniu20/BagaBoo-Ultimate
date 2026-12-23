"""Validate the shipped message files and the literal game prompts."""
from pathlib import Path
import re
root=Path(__file__).resolve().parents[1]/"game"
catalog={}
spec=lambda text: re.findall(r"%[-+0-9.]*[dfs]",text)
for path in sorted((root/"i18n").glob("*.txt")):
    for row in path.read_text().splitlines():
        key,*cols=row.split("|")
        assert key and key not in catalog and len(cols)==6 and all(cols),key
        assert all(spec(col)==spec(key) for col in cols),key
        catalog[key]=cols
for file in ("director","bell"):
    text=(root/"scripts"/(file+".gd")).read_text()
    for label in re.findall(r'(?:line|notice)\("[^"]*",\s*"([^"]+)"\)',text):
        key=label.strip().replace("\n","\\n")
        assert key in catalog,(file,key)
print(len(catalog),"unique messages x 6 additional locales, literal prompts and format arguments OK")
