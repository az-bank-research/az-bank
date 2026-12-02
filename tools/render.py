#!/usr/bin/env python3
"""Inject radar data into template.html -> plain HTML (never committed).

usage: render.py DATA_JSON TEMPLATE OUT_HTML
"""
import json
import sys
from datetime import datetime, timezone, timedelta

data_path, tpl_path, out_path = sys.argv[1:4]
data = json.load(open(data_path, encoding="utf-8"))
for k in ["banks", "offers", "campaigns", "changes", "runs", "holidays"]:
    data.setdefault(k, [])
data["built_at"] = datetime.now(timezone(timedelta(hours=4))).isoformat(timespec="minutes")
blob = json.dumps(data, ensure_ascii=False, separators=(",", ":")).replace("<", "\\u003c")
tpl = open(tpl_path, encoding="utf-8").read()
assert tpl.count("__RADAR_DATA__") == 1, "template must contain one __RADAR_DATA__ slot"
open(out_path, "w", encoding="utf-8").write(tpl.replace("__RADAR_DATA__", blob))
print(f"rendered {out_path}: " + ", ".join(f"{k}={len(data[k])}" for k in ["banks", "offers", "campaigns", "changes", "runs", "holidays"]))
