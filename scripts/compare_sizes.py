#!/usr/bin/env python3
"""Compare build sizes printed by each executed patch chain: mine vs original."""
import json
import re

# my replay log: chronological entries with outputs
mine = []
for line in open("/home/z/my-project/recovered/replay_log.txt"):
    m = re.match(r"\[(?:SED|HEREDOC) gseq=(\d+)\] \[(\w+)\]", line)
    if m:
        mine.append({"gseq": int(m.group(1)), "status": m.group(2)})
# capture the '-> ' output lines that follow
entries = []
i = 0
lines = open("/home/z/my-project/recovered/replay_log.txt").readlines()
for idx, line in enumerate(lines):
    m = re.match(r"\[(?:SED|HEREDOC) gseq=(\d+)\]", line)
    if m:
        gseq = int(m.group(1))
        out = ""
        if idx + 1 < len(lines) and lines[idx + 1].startswith("    -> "):
            out = lines[idx + 1][6:]
        sz = re.search(r"index\.html (\d+) KB", out)
        entries.append((gseq, sz.group(1) if sz else None, out[:80]))

# original results per gseq
rows = {}
for l in open("/home/z/my-project/recovered/all_calls.jsonl"):
    r = json.loads(l)
    rows[r["gseq"]] = r

with open("/home/z/my-project/recovered/share_4bf687fb_messages.json") as f:
    data = json.load(f)
orig_results = {}
for mid, m in data["messages"].items():
    for b in (m.get("content_blocks") or []):
        if not isinstance(b, dict) or b.get("type") != "tool_calls":
            continue
        for c in (b.get("content") or []):
            if not isinstance(c, dict):
                continue
            cid = c.get("id")
        # map call id -> gseq via all_calls
for l in open("/home/z/my-project/recovered/all_calls.jsonl"):
    pass  # ids not stored; use gseq ordering only

# simpler: pull original results by matching commands
orig_by_cmd = {}
for mid, m in data["messages"].items():
    for b in (m.get("content_blocks") or []):
        if not isinstance(b, dict) or b.get("type") != "tool_calls":
            continue
        results = {r.get("tool_call_id"): r.get("content", "") for r in (b.get("results") or [])}
        for c in (b.get("content") or []):
            if not isinstance(c, dict):
                continue
            cmd = c.get("function", {}).get("arguments", "")
            try:
                args = json.loads(cmd) if isinstance(cmd, str) else cmd
            except Exception:
                continue
            command = args.get("command", "")
            if "write_text" in command or "sed -i" in command or "dedemo" in command.split("|")[0]:
                res = str(results.get(c.get("id"), ""))
                orig_by_cmd[command[:80]] = res

print(f"{'gseq':>5} {'mine KB':>8} {'orig KB':>8}  match")
for gseq, mysz, out in entries:
    # find original result by command prefix — approximate via gseq->call lookup in all_calls
    r = rows.get(gseq)
    if not r:
        continue
    command = r["args"].get("command", "")
    key = command[:80]
    res = orig_by_cmd.get(key, "")
    osz = re.search(r"index\.html (\d+) KB", res)
    osz = osz.group(1) if osz else None
    status = "SAME" if mysz == osz and mysz else ("mine-only" if mysz and not osz else "??")
    print(f"{gseq:>5} {str(mysz):>8} {str(osz):>8}  {status}   {out[:60]}")
