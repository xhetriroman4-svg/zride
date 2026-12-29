#!/usr/bin/env python3
"""Syntax-check every <script> block of the built single-file app with node --check."""
import pathlib, re, subprocess, sys, tempfile

I = pathlib.Path(__file__).resolve().parent.parent / 'app' / 'index.html'
html = I.read_text()
blocks = re.findall(r'<script>(.*?)</script>', html, re.S)
print(f'{len(blocks)} inline script blocks found')
bad = 0
with tempfile.TemporaryDirectory() as td:
    for n, b in enumerate(blocks):
        f = pathlib.Path(td) / f'blk{n}.js'
        f.write_text(b)
        r = subprocess.run(['node', '--check', str(f)], capture_output=True, text=True)
        if r.returncode != 0:
            bad += 1
            print(f'--- block {n} FAILED ({len(b)} chars) ---')
            print(r.stderr[:1200])
print('SYNTAX OK' if bad == 0 else f'{bad} BAD BLOCKS')
sys.exit(1 if bad else 0)
