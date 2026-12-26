#!/usr/bin/env python3
"""Pull all message contents from a chat.z.ai shared chat via the public
share + batch APIs, using a guest bearer token (passed via env GUEST_TOKEN).

Usage: pull_share.py <share_id> <out_json>
"""
import json
import os
import sys
import urllib.request

BASE = "https://chat.z.ai"
TOKEN = os.environ["GUEST_TOKEN"]
SHARE_ID = sys.argv[1]
OUT = sys.argv[2]

HDRS = {
    "Authorization": "Bearer " + TOKEN,
    "content-type": "application/json",
    "accept": "application/json",
    "x-region": "overseas",
    "User-Agent": "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/158.0.0.0 Safari/537.36",
}


def api_get(path):
    req = urllib.request.Request(BASE + path, headers=HDRS)
    with urllib.request.urlopen(req, timeout=60) as r:
        return json.load(r)


def api_post(path, payload):
    req = urllib.request.Request(
        BASE + path, data=json.dumps(payload).encode(), headers=HDRS, method="POST"
    )
    with urllib.request.urlopen(req, timeout=120) as r:
        return json.load(r)


def main():
    # 1. share metadata -> chat id + message tree
    meta = api_get(f"/api/v1/chats/share/{SHARE_ID}")
    chat_id = meta["chat"]["id"]
    tree = meta["chat"]["history"]["messages"]
    ids = sorted(tree.keys(), key=lambda i: tree[i].get("timestamp", 0))
    print(f"share {SHARE_ID} -> chat {chat_id}, {len(ids)} messages")

    # 2. batch fetch contents (10 ids per request)
    combined = {}
    for i in range(0, len(ids), 10):
        chunk = ids[i : i + 10]
        res = api_post(f"/api/v1/chats/{SHARE_ID}/messages/batch", {"ids": chunk})
        data = res.get("data", {})
        combined.update(data)
        print(f"  fetched {len(chunk)} -> got {len(data)} (total {len(combined)})")

    out = {
        "share_id": SHARE_ID,
        "chat_id": chat_id,
        "title": meta.get("title"),
        "messages": combined,
    }
    with open(OUT, "w") as f:
        json.dump(out, f, ensure_ascii=False, indent=1)
    size = os.path.getsize(OUT)
    print(f"saved {size} bytes -> {OUT}")
    # quick stats
    with_content = sum(1 for m in combined.values() if m.get("content"))
    with_blocks = sum(1 for m in combined.values() if m.get("content_blocks"))
    print(f"messages with content: {with_content}, with content_blocks: {with_blocks}")


if __name__ == "__main__":
    main()
