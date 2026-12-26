#!/usr/bin/env python3
"""Generate readable transcripts from pulled share message JSONs."""
import json
import sys


def fmt_time(ts):
    import datetime

    return datetime.datetime.fromtimestamp(ts, datetime.timezone.utc).strftime("%Y-%m-%d %H:%M")


def main(path, out):
    with open(path) as f:
        data = json.load(f)
    msgs = data["messages"]
    # BFS order from roots
    children = {}
    roots = []
    for mid, m in msgs.items():
        pid = m.get("parent_id") or m.get("parentId")
        children.setdefault(pid, []).append(mid)
    for mid, m in msgs.items():
        pid = m.get("parent_id") or m.get("parentId")
        if pid not in msgs:
            roots.append(mid)
    from collections import deque

    order = []
    q = deque(sorted(roots, key=lambda r: msgs[r].get("timestamp", 0)))
    seen = set()
    while q:
        mid = q.popleft()
        if mid in seen:
            continue
        seen.add(mid)
        order.append(mid)
        kids = msgs[mid].get("childrenIds") or children.get(mid, [])
        for k in kids:
            if k in msgs and k not in seen:
                q.append(k)
    for mid in sorted(msgs, key=lambda i: msgs[i].get("timestamp", 0)):
        if mid not in seen:
            order.append(mid)

    lines = [f"# Zride shared-chat transcript: {data['share_id']}", f"# title: {data.get('title')}", ""]
    for mid in order:
        m = msgs[mid]
        role = m.get("role", "?")
        ts = m.get("timestamp", 0)
        lines.append(f"--- {role.upper()} [{fmt_time(ts)}] ---")
        c = m.get("content") or ""
        if c:
            lines.append(c)
        for b in m.get("content_blocks") or []:
            t = b.get("type")
            if t == "text":
                lines.append(f"[assistant] {b.get('content','')}")
            elif t == "tool_calls":
                for cc in b.get("content") or []:
                    fn = cc.get("function", {})
                    nm = fn.get("name", "")
                    args = fn.get("arguments", "")
                    if nm in ("Bash",):
                        try:
                            cmd = json.loads(args).get("command", "")[:200]
                        except Exception:
                            cmd = str(args)[:200]
                        lines.append(f"  · {nm}: {cmd.replace(chr(10), ' ⏎ ')}")
                    elif nm in ("Write", "Edit", "MultiEdit"):
                        try:
                            fp = json.loads(args).get("file_path", "")
                        except Exception:
                            fp = ""
                        lines.append(f"  · {nm}: {fp}")
                    elif nm not in ("TodoWrite", "Read", "LS", "Grep"):
                        lines.append(f"  · {nm}")
        lines.append("")
    with open(out, "w") as f:
        f.write("\n".join(lines))
    print(f"{out}: {len(lines)} lines, {len(order)} messages")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
