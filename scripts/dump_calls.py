#!/usr/bin/env python3
"""Dump all tool calls in true execution order (BFS over message tree) to JSONL."""
import json
import sys
from collections import deque

shares = sys.argv[1:-1]
out = sys.argv[-1]

rows = []
for path in shares:
    with open(path) as f:
        data = json.load(f)
    msgs = data["messages"]
    # build children map
    children = {}
    roots = []
    for mid, m in msgs.items():
        pid = m.get("parent_id") or m.get("parentId")
        children.setdefault(pid, []).append(mid)
    for mid, m in msgs.items():
        pid = m.get("parent_id") or m.get("parentId")
        if pid not in msgs:
            roots.append(mid)
    # BFS in children order (childrenIds preserves order)
    order = []
    q = deque(sorted(roots, key=lambda r: msgs[r].get("timestamp", 0)))
    seen = set()
    while q:
        mid = q.popleft()
        if mid in seen:
            continue
        seen.add(mid)
        order.append(mid)
        m = msgs[mid]
        kids = m.get("childrenIds") or []
        if not kids:
            kids = children.get(mid, [])
        for k in kids:
            if k in msgs and k not in seen:
                q.append(k)
    # any unreached (orphan cycles) append by ts
    for mid in sorted(msgs.keys(), key=lambda i: msgs[i].get("timestamp", 0)):
        if mid not in seen:
            order.append(mid)
    tag = data["share_id"][:8]
    for seq, mid in enumerate(order):
        m = msgs[mid]
        for b in m.get("content_blocks") or []:
            if b.get("type") != "tool_calls":
                continue
            for c in b.get("content") or []:
                fn = c.get("function", {})
                raw = fn.get("arguments", "{}")
                try:
                    args = json.loads(raw) if isinstance(raw, str) else (raw or {})
                except Exception:
                    args = {"__unparsed": raw}
                rows.append(
                    {
                        "share": tag,
                        "gseq": len(rows),
                        "ts": m.get("timestamp", 0),
                        "order": seq,
                        "mid": mid,
                        "name": fn.get("name", ""),
                        "args": args,
                    }
                )

with open(out, "w") as f:
    for r in rows:
        f.write(json.dumps(r, ensure_ascii=False) + "\n")
print(f"{len(rows)} calls -> {out}")
print("share 4bf687fb calls:", sum(1 for r in rows if r["share"] == "4bf687fb"))
print("share c8f05b62 calls:", sum(1 for r in rows if r["share"] == "c8f05b62"))
