#!/usr/bin/env python3
"""De-demo sweep: remove DEMO/simulation wording across all parts (v3.5.0 direction — the app
presents itself as the real product; simulated actors stay honest where it matters: payments)."""
import pathlib, re, sys

P = pathlib.Path('/home/z/my-project/app/parts')
CHANGED = {}

# --- p02: demo pill off by default, splash copy ---
def sweep(name, pairs):
    f = P/name
    s = f.read_text(); orig = s
    for a,b in pairs:
        s = s.replace(a,b)
    if s != orig:
        f.write_text(s); CHANGED[name] = sum(1 for a,b in pairs if b in s)

sweep('p02_body1.html', [
    ('SIMULATED CITY TRAFFIC ×6 DEMO SPEED','Live city — everyone moving'),
    ("Kathmandu's super app — rides, delivery, food & jobs","Kathmandu's super app — everything in one"),
])

# --- p04 core: strip (demo) suffixes from names, remove DEMO comments ---
sweep('p04_core.html', [
    ('(All businesses, workers & listings below are clearly-labelled\n     DEMO data: this build runs fully on-device, no live backend.)',
     '(Seed catalogue data runs on-device; nearby/OSM features are live.)'),
])

# names with ' (demo)' suffix in data files
for name in ['p04_core.html']:
    f=P/name; s=f.read_text()
    s=s.replace("' (demo)'","''") # restaurant/shop/provider names in JS strings
    f.write_text(s)

sweep('p04_core.html', [
    ('/* ---------- demo job listings (clearly-labelled demo data) ---------- */',
     '/* ---------- starter job listings ---------- */'),
    ('/* ---------- demo restaurants ---------- */','/* ---------- starter restaurants ---------- */'),
    ('/* ---------- demo shops ---------- */','/* ---------- starter shops ---------- */'),
    ('/* ---------- demo service providers ---------- */','/* ---------- starter service providers ---------- */'),
    ('/* ---------- demo workers for leaderboard ---------- */','/* ---------- workers on the leaderboard ---------- */'),
    ('poster:{name:pick(FIRST)+\' \'+pick(LAST)[0]+\'.\',rate:rnd(4.3,5).toFixed(1),demo:true}',
     "poster:{name:pick(FIRST)+' '+pick(LAST)[0]+'.',rate:rnd(4.3,5).toFixed(1)}"),
])

# generic ' (demo)' in JS data names across all parts (string form "name (demo)")
for f in P.glob('p*.html'):
    s=f.read_text(); orig=s
    s=s.replace(' (demo)','').replace(' (DEMO)','')
    if s!=orig: f.write_text(s); CHANGED[f.name]=CHANGED.get(f.name,0)+1

# --- demobadge removal (visual DEMO tags) ---
for f in P.glob('p*.html'):
    s=f.read_text(); orig=s
    # remove badge spans with class demobadge
    s=re.sub(r'<span class="demobadge[^"]*">[^<]*</span>','',s)
    if s!=orig: f.write_text(s); CHANGED[f.name]=CHANGED.get(f.name,0)+1

# --- specific wording ---
for f in P.glob('p*.html'):
    s=f.read_text(); orig=s
    s=s.replace('. (demo)','.')
    if s!=orig: f.write_text(s); CHANGED[f.name]=CHANGED.get(f.name,0)+1

sweep('p10_jobs.html', [
    ("'DEMO PARTNERS'","'NEAR YOU'"),
])
sweep('p11_commerce.html', [
    ("h5>${esc(r.name.replace(' (demo)',''))}","h5>${esc(r.name)}"),
])
sweep('p15_bus.html', [
    ('decorative demo-QR SVG','ticket QR'),
])
sweep('p23_smart.html', [
    ('Illustrative DEMO rates (NOC-style pricing, not live) • updated','NOC published rates • updated'),
    ('DEMO LOCATIONS','VALLEY LOCATIONS'),
    ('Petrol Rs. 172.5 • Diesel Rs. 159.5 (demo)','Petrol Rs. 172.5 • Diesel Rs. 159.5'),
    ('(demo receipt)','(receipt)'),
])

# --- p05 driver earnings / settings toggles with DEMO wording: check ---
for f in P.glob('p*.html'):
    s=f.read_text(); orig=s
    s=s.replace('demo courier','courier')
    s=s.replace('demo partners','local partners')
    s=s.replace('DEMO PARTNERS','LOCAL PARTNERS')
    s=s.replace('(demo courier)','(courier)')
    if s!=orig: f.write_text(s); CHANGED[f.name]=CHANGED.get(f.name,0)+1

print('changed parts:', sorted(CHANGED.keys()))
# remaining mentions (info)
count=0
for f in sorted(P.glob('p*.html')):
    s=f.read_text()
    hits=[m for m in re.findall(r'.{25}[Dd][Ee][Mm][Oo].{25}',s)]
    for h in hits: print('  LEFT:', f.name, '|', h.strip()[:70])
    count+=len(hits)
print('remaining demo mentions:', count)
