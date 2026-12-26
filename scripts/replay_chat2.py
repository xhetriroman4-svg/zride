#!/usr/bin/env python3
"""Replay the second chat's (4bf687fb) tool calls chronologically to rebuild
the final Zride v4.1 source tree at /home/z/my-project.

Rules:
- Write  -> write file
- Edit / MultiEdit -> apply patch (assert old_string present, like the originals)
- Bash   -> execute only file-modifying segments:
    * python/python3 heredoc patches containing write_text / open(..,'w')
    * sed -i commands
    * dedemo_sweep.py runs
    * cp/rm/mv/mkdir on app/, scripts/ vendor restore
  Skip: agent-browser, git, builds, tests, inspection, downloads, deliverable staging.

Usage: replay_chat2.py <all_calls.jsonl> <logfile>
"""
import json
import os
import re
import subprocess
import sys

CALLS = sys.argv[1]
LOG = sys.argv[2]
ROOT = "/home/z/my-project"

SKIP_MARKERS = (
    "agent-browser",
    "git ",
    "git\n",
    "build_app.py",
    "build_apk.sh",
    "setup_sdk.sh",
    "aapt2",
    "apksigner",
    "zip ",
    "unzip ",
    "curl ",
    "wget ",
    "soffice",
    "sleep ",
    "which ",
    "node -e",
    "node --",
    "npm ",
    "echo ",
    "printf ",
    "ls",
    "cat ",
    "head ",
    "tail ",
    "grep ",
    "wc ",
    "du ",
    "find ",
    "test ",
    "true",
    "false",
    "date",
    "pwd",
    "cd ",
    "env",
    "python3 -c",
    "python -c",
)

MOD_PATTERNS = (
    re.compile(r"sed\s+(-(--in-place|i)\b|.*\s-i\b)"),  # sed -i
    re.compile(r"dedemo_sweep"),
    re.compile(r"python3?\s+-\s*<<"),  # heredoc patch (validated below)
)


def heredoc_blocks(cmd):
    """Split command into (pre_heredoc, [(marker, body)])."""
    blocks = []
    # find <<'MARK' or <<"MARK" or <<MARK
    m = re.search(r"<<-?\s*['\"]?(\w+)['\"]?", cmd)
    if not m:
        return cmd, blocks
    marker = m.group(1)
    start = m.start()
    head = cmd[:start]
    rest = cmd[m.end():]
    # body runs until a line that is exactly the marker
    lines = rest.split("\n")
    body = []
    end_idx = None
    for i, ln in enumerate(lines):
        if ln.strip() == marker or ln.strip() == marker.strip("'\""):
            end_idx = i
            break
        body.append(ln)
    if end_idx is None:
        return cmd, blocks
    blocks.append((marker, "\n".join(body)))
    tail = "\n".join(lines[end_idx + 1:])
    return head, blocks, tail


def segment_modifies(seg):
    """Decide if a segment modifies project files."""
    if re.search(r"sed\s+.*(-i|--in-place)\b", seg):
        return True
    if "dedemo_sweep" in seg:
        return True
    if re.search(r"python3?\s+-\s*<<", seg) and (
        "write_text" in seg or "open(" in seg and "'w'" in seg
    ):
        return True
    return False


def should_skip_segment(seg):
    stripped = seg.strip()
    if not stripped:
        return True
    for marker in SKIP_MARKERS:
        # markers are literal prefixes/words; avoid matching inside sed expressions
        if stripped.startswith(marker) or re.search(r"(?:^|[;&\|]\s*|\b)" + re.escape(marker), stripped):
            return True
    return False


def execute(cmd, log, tag):
    proc = subprocess.run(
        ["bash", "-c", cmd], cwd=ROOT, capture_output=True, text=True, timeout=120
    )
    status = "OK" if proc.returncode == 0 else f"EXIT{proc.returncode}"
    out = (proc.stdout + proc.stderr).strip().replace("\n", " ⏎ ")[:300]
    log.write(f"[{tag}] [{status}] {cmd[:160]}\n    -> {out}\n")
    log.flush()
    return proc.returncode


def main():
    rows = [json.loads(l) for l in open(CALLS)]
    rows = [r for r in rows if r["share"] == "4bf687fb"]
    print(f"replaying {len(rows)} calls from chat 4bf687fb")

    log = open(LOG, "w")
    files_written = {}
    edit_stats = {"ok": 0, "miss": 0}

    def apply_edit(fp, old, new, replace_all=False):
        nonlocal edit_stats
        if not fp:
            return
        try:
            cur = open(fp).read()
        except FileNotFoundError:
            log.write(f"[EDIT-MISS-NOFILE] {fp}\n")
            edit_stats["miss"] += 1
            return
        if old in cur:
            cur = cur.replace(old, new) if replace_all else cur.replace(old, new, 1)
            open(fp, "w").write(cur)
            edit_stats["ok"] += 1
            log.write(f"[EDIT-OK] {fp} ({len(old)}->{len(new)})\n")
        else:
            edit_stats["miss"] += 1
            log.write(f"[EDIT-MISS] {fp} old_string ({len(old)} chars) not found\n")

    for idx, r in enumerate(rows):
        name, args, gseq = r["name"], r["args"], r["gseq"]
        if name == "Write":
            fp = args.get("file_path") or args.get("filepath")
            content = args.get("content", "")
            if not fp:
                continue
            os.makedirs(os.path.dirname(fp), exist_ok=True)
            with open(fp, "w") as f:
                f.write(content)
            files_written[fp] = len(content)
            log.write(f"[WRITE] {fp} ({len(content)} bytes)\n")

        elif name == "Edit":
            fp = args.get("file_path") or args.get("filepath")
            apply_edit(fp, args.get("old_string", ""), args.get("new_string", ""), args.get("replace_all", False))

        elif name == "MultiEdit":
            fp = args.get("file_path") or args.get("filepath")
            for ed in args.get("edits", []):
                apply_edit(
                    fp,
                    ed.get("old_string", ""),
                    ed.get("new_string", ""),
                    ed.get("replace_all", False),
                )

        elif name == "Bash":
            cmd = args.get("command", "")
            if not any(p.search(cmd) for p in MOD_PATTERNS):
                log.write(f"[SKIP-WHOLE] gseq={gseq} {cmd[:100]}\n")
                continue
            # handle heredoc commands: keep up to end of heredoc, drop the tail
            if re.search(r"<<-?\s*['\"]?\w+['\"]?", cmd):
                m = re.search(r"<<-?\s*['\"]?(\w+)['\"]?", cmd)
                marker = m.group(1)
                lines = cmd.split("\n")
                keep = []
                in_body = False
                for ln in lines:
                    if in_body and ln.strip() == marker:
                        keep.append(ln)
                        in_body = False
                        continue
                    if not in_body:
                        keep.append(ln)
                        if re.search(r"<<-?\s*['\"]?" + marker, ln):
                            in_body = True
                    else:
                        keep.append(ln)
                if in_body:
                    log.write(f"[HEREDOC-UNTERMINATED] gseq={gseq}\n")
                    keep = lines
                cmd = "\n".join(keep)
                # only run if the body writes files
                if segment_modifies(cmd):
                    execute(cmd, log, f"HEREDOC gseq={gseq}")
                else:
                    log.write(f"[SKIP-HEREDOC] gseq={gseq} no file writes\n")
                continue
            # sed / dedemo command: split into chain segments, run modifying ones in order
            segs = re.split(r"\s*(?:&&|;|\n)\s*", cmd)
            for seg in segs:
                seg = seg.strip()
                if not seg:
                    continue
                if segment_modifies(seg) and not should_skip_segment(seg):
                    execute(seg, log, f"SED gseq={gseq}")
                else:
                    log.write(f"[SKIP-SEG] gseq={gseq} {seg[:100]}\n")

    log.write(f"\n=== summary: {len(files_written)} files written, edits ok={edit_stats['ok']} miss={edit_stats['miss']}\n")
    log.close()
    print(f"done. files written: {len(files_written)}, edits ok={edit_stats['ok']} miss={edit_stats['miss']}")
    for fp, sz in sorted(files_written.items()):
        print(f"  {sz:>7} {fp}")


if __name__ == "__main__":
    main()
