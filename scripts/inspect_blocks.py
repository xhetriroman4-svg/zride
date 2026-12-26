#!/usr/bin/env python3
"""Inspect the structure of content_blocks in pulled share messages."""
import json
import sys

path = sys.argv[1]
with open(path) as f:
    data = json.load(f)

msgs = data["messages"]
ids = sorted(msgs.keys(), key=lambda i: msgs[i].get("timestamp", 0) if isinstance(msgs[i].get("timestamp"), (int, float)) else 0)

block_types = {}
for mid in ids:
    m = msgs[mid]
    role = m.get("role")
    blocks = m.get("content_blocks") or []
    for b in blocks:
        t = b.get("type")
        block_types[t] = block_types.get(t, 0) + 1

print("block types across all messages:", json.dumps(block_types, indent=1))
print()
# print one sample of each type (truncated)
seen = set()
for mid in ids:
    m = msgs[mid]
    blocks = m.get("content_blocks") or []
    for b in blocks:
        t = b.get("type")
        if t in seen:
            continue
        seen.add(t)
        s = json.dumps(b, ensure_ascii=False)
        print(f"=== {t} (msg {mid[:8]}, role {m.get('role')}) ===")
        print(s[:1200])
        print()
print("message order:")
for mid in ids:
    m = msgs[mid]
    blocks = m.get("content_blocks") or []
    names = []
    for b in blocks:
        t = b.get("type")
        nm = b.get("name") or ""
        names.append(f"{t}:{nm}")
    c = (m.get("content") or "")[:60].replace("\n", " ")
    print(f"  {m.get('timestamp')} {mid[:8]} {m.get('role'):9} {len(blocks)} blocks [{', '.join(names[:8])}] :: {c}")
