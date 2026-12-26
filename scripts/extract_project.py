#!/usr/bin/env python3
"""Extract all tool calls from pulled share message JSONs (chronological),
reconstruct files from Write calls and apply Edit calls in order.

Usage: extract_project.py <share_json>... --out <dir> [--report <file>]
"""
import argparse
import json
import os


def collect_calls(path):
    """Return chronological list of (ts, msg_id, tool_name, args_dict, results)."""
    with open(path) as f:
        data = json.load(f)
    msgs = data["messages"]
    calls = []
    for mid, m in msgs.items():
        ts = m.get("timestamp") or m.get("created_at") or 0
        blocks = m.get("content_blocks") or []
        # blocks appear in execution order already; keep file order
        for b in blocks:
            if b.get("type") != "tool_calls":
                continue
            content = b.get("content") or []
            results = {r.get("tool_call_id"): r.get("content") for r in (b.get("results") or [])}
            for c in content:
                fn = c.get("function", {})
                name = fn.get("name", "")
                raw = fn.get("arguments", "{}")
                try:
                    args = json.loads(raw) if isinstance(raw, str) else (raw or {})
                except Exception:
                    args = {"__unparsed": raw}
                calls.append(
                    {
                        "ts": ts,
                        "msg": mid,
                        "id": c.get("id"),
                        "name": name,
                        "args": args,
                        "result": results.get(c.get("id")),
                    }
                )
    # stable sort by message timestamp (messages execute in order)
    calls.sort(key=lambda c: (c["ts"],))
    return calls


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("shares", nargs="+")
    ap.add_argument("--out", required=True)
    ap.add_argument("--report", default=None)
    args = ap.parse_args()

    all_calls = []
    for s in args.shares:
        all_calls.extend(collect_calls(s))
    print(f"total tool calls: {len(all_calls)}")

    from collections import Counter

    print("by tool:", dict(Counter(c["name"] for c in all_calls)))

    outdir = args.out
    os.makedirs(outdir, exist_ok=True)

    report = []
    files = {}  # path -> content (latest Write wins; Edits applied in order)
    for i, c in enumerate(all_calls):
        name = c["name"]
        a = c["args"]
        if name == "Write":
            fp = a.get("file_path")
            content = a.get("content", "")
            if not fp:
                continue
            files[fp] = content
            report.append((i, name, fp, len(content)))
        elif name == "Edit":
            fp = a.get("file_path")
            old = a.get("old_string", "")
            new = a.get("new_string", "")
            if not fp:
                continue
            if fp in files:
                cur = files[fp]
                if old in cur:
                    if a.get("replace_all"):
                        cur = cur.replace(old, new)
                    else:
                        cur = cur.replace(old, new, 1)
                    files[fp] = cur
                    report.append((i, "Edit", fp, f"OK patched ({len(old)}->{len(new)})"))
                else:
                    report.append((i, "Edit", fp, f"MISS old_string not found ({len(old)} chars)"))
            else:
                report.append((i, "Edit", fp, "MISS file not yet written"))
        elif name == "MultiEdit":
            fp = a.get("file_path")
            if not fp:
                continue
            cur = files.get(fp)
            ok = 0
            bad = 0
            if cur is not None:
                for ed in a.get("edits", []):
                    old, new = ed.get("old_string", ""), ed.get("new_string", "")
                    if old in cur:
                        cur = cur.replace(old, new, 1)
                        ok += 1
                    else:
                        bad += 1
                files[fp] = cur
            report.append((i, "MultiEdit", fp, f"ok={ok} bad={bad}"))
        else:
            # keep Bash / other calls in report for reference
            summary = json.dumps(a, ensure_ascii=False)[:120]
            report.append((i, name, "", summary))

    # write files out
    written = 0
    for fp, content in files.items():
        # fp are absolute paths like /home/z/my-project/app/parts/p42_x.html
        rel = fp.replace("/home/z/my-project/", "")
        dest = os.path.join(outdir, rel)
        os.makedirs(os.path.dirname(dest), exist_ok=True)
        with open(dest, "w") as f:
            f.write(content)
        written += 1
    print(f"reconstructed {written} files under {outdir}")

    if args.report:
        with open(args.report, "w") as f:
            for row in report:
                f.write("\t".join(str(x).replace("\n", " ")[:200] for x in row) + "\n")
        print(f"report -> {args.report}")

    # list reconstructed tree summary
    for fp in sorted(files.keys()):
        print(f"  {len(files[fp]):>8}  {fp}")


if __name__ == "__main__":
    main()
