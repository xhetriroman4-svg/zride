/* Zride — Z-BRAIN proxy (Cloudflare Pages Function, advanced mode via _worker.js)
   Why: open.bigmodel.cn / api.z.ai answer the CORS preflight without Access-Control headers, so a browser
   can never call them directly. This function (same-origin with zride.pages.dev) answers CORS for any origin
   (website, localhost dev, APK file://), injects the API key server-side and forwards the OpenAI-style body.
   v6.5 REALTIME FAILOVER (live-tested 2027-01-02): every free flash pool 1305s ("访问量过大") in waves,
   but the pools flip independently — z.ai, bigmodel and the glm-4.6v-flash pool are rarely busy together.
   So the worker now retries upstream×upstream and (text models) falls back to glm-4.6v-flash, all
   server-side in one client round-trip. The app just sees a green completion.                        */
const UP = {
  zai: 'https://api.z.ai/api/paas/v4/chat/completions',
  bm : 'https://open.bigmodel.cn/api/paas/v4/chat/completions'
};
const KEY = '5dd94d6bbd34438997c4003f4e976e54.KJeJw1Lpdl1rZZdU';
const CORS = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'POST, GET, OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type, Authorization',
  'Access-Control-Max-Age': '86400'
};
const MODELS = /^(glm-4\.[5-7](v)?-flash)$/;         /* free models this key may use */
const TEXT_FB = 'glm-4.6v-flash';                      /* free vision model — calm pool, also answers text + tools */
/* soft per-IP limit: 600 brain calls / 10 min (per isolate; the free pool is the real cap) */
const buckets = new Map();
function limited(ip) {
  const now = Date.now();
  let b = buckets.get(ip);
  if (!b || now - b.t > 600000) { b = { n: 0, t: now }; buckets.set(ip, b); }
  b.n++;
  if (buckets.size > 5000) buckets.clear();
  return b.n > 600;
}
const json = (obj, status) => new Response(JSON.stringify(obj), { status: status || 200, headers: { ...CORS, 'Content-Type': 'application/json' } });
const sleep = (ms) => new Promise(r => setTimeout(r, ms));

/* one upstream attempt — returns {ok, status, txt, code} */
async function hit(up, body) {
  const ctl = new AbortController();
  const to = setTimeout(() => ctl.abort(), 28000);   /* client aborts at 22s; just past it the client drives the retry */
  try {
    const r = await fetch(UP[up], { method: 'POST', headers: { 'Content-Type': 'application/json', 'Authorization': 'Bearer ' + KEY }, body, signal: ctl.signal });
    const txt = await r.text();
    let code = null;
    try { const j = JSON.parse(txt); code = j && j.error ? String(j.error.code) : null; } catch (e) {}
    return { ok: r.ok && !code, status: r.status, txt, code, up };
  } catch (e) {
    return { ok: false, status: 0, txt: '', code: 'net:' + String((e && e.message) || e).slice(0, 60) };
  } finally { clearTimeout(to); }
}
const BUSY = c => c === '1305' || c === '429' || /overload|too many|访问量/i.test(String(c || ''));

async function brain(request) {
  if (request.method === 'OPTIONS') return new Response(null, { status: 204, headers: CORS });
  const url = new URL(request.url);
  if (url.pathname.endsWith('/health')) return json({ ok: true, worker: 'zride-brain', failover: 'z.ai→bigmodel→4.6v', upstreams: Object.keys(UP) });
  if (request.method !== 'POST') return json({ error: { code: 'zb-method', message: 'POST an OpenAI-style chat/completions JSON body' } }, 400);
  const ip = (request.headers.get('cf-connecting-ip') || request.headers.get('x-forwarded-for') || 'anon').split(',')[0].trim();
  if (limited(ip)) return json({ error: { code: 'zb-rate', message: 'too many brain requests from this address — wait a few minutes' } }, 429);
  let body;
  try { body = await request.text(); JSON.parse(body); } catch (e) { return json({ error: { code: 'zb-body', message: 'invalid JSON body' } }, 400); }

  /* model gate: inject default, enforce the free allowlist */
  let model = 'glm-4.5-flash';
  try {
    const parsed = JSON.parse(body);
    model = String(parsed.model || 'glm-4.5-flash');
    if (!MODELS.test(model)) return json({ error: { code: 'zb-model', message: 'model not allowed: ' + model + ' (use glm-4.5-flash / glm-4.7-flash / glm-4.6v-flash)' } }, 400);
    if (!parsed.model) { parsed.model = model; body = JSON.stringify(parsed); }
  } catch (e) { /* keep the raw body — upstream will complain */ }

  /* v6.5 failover ladder:
     1–4: requested model on z.ai → bigmodel → z.ai → bigmodel (jittered pauses; 1305s answer in ~150ms)
     5–6: text models only — the calm 4.6v pool on both upstreams.
     Permanent errors (1211 unknown model, 1113 balance, 400/401) return immediately. */
  const plan = ['zai', 'bm', 'zai', 'bm'].map(up => ({ up, mo: model }));
  if (model !== TEXT_FB) plan.push({ up: 'zai', mo: TEXT_FB }, { up: 'bm', mo: TEXT_FB });
  const pauses = [0, 140, 320, 560, 420, 420];

  let lastErr = null;
  for (let i = 0; i < plan.length; i++) {
    const { up, mo } = plan[i];
    if (pauses[i]) await sleep(pauses[i]);
    let b = body;
    if (mo !== model) { try { const p = JSON.parse(body); p.model = mo; b = JSON.stringify(p); } catch (e) {} }
    const r = await hit(up, b);
    if (r.ok) return new Response(r.txt, { status: 200, headers: { ...CORS, 'Content-Type': 'application/json', 'X-ZBrain-Upstream': up, 'X-ZBrain-Model': mo } });
    lastErr = r;
    if (!BUSY(r.code) && r.status !== 0 && r.status !== 500 && r.status !== 502 && r.status !== 503 && r.status !== 504) break;   /* hard error — do not spin */
  }
  /* every rung failed: give the client the last upstream answer so it can retry on its own chain */
  const msg = lastErr && lastErr.txt ? lastErr.txt.slice(0, 4000) : JSON.stringify({ error: { code: 'zb-upstream', message: String((lastErr && lastErr.code) || 'no answer') } });
  return new Response(msg, { status: (lastErr && lastErr.status) || 502, headers: { ...CORS, 'Content-Type': 'application/json', 'X-ZBrain-Upstream': (lastErr && lastErr.up) || 'none' } });
}

/* RSS/HTML proxy for Nepali news feeds (they send no CORS headers). Allowlist only. */
const FETCH_OK = ['feeds.bbci.co.uk', 'www.onlinekhabar.com', 'www.ratopati.com', 'www.setopati.com', 'www.nepalitimes.com'];
async function proxyFetch(request) {
  if (request.method === 'OPTIONS') return new Response(null, { status: 204, headers: CORS });
  const raw = new URL(request.url).searchParams.get('url');
  let u; try { u = new URL(raw || ''); } catch (e) { return json({ error: { code: 'zb-url', message: 'missing or invalid url' } }, 400); }
  if (!FETCH_OK.includes(u.hostname)) return json({ error: { code: 'zb-host', message: 'host not allowlisted: ' + u.hostname } }, 403);
  try {
    const r = await fetch(u.href, { headers: { 'User-Agent': 'ZrideBrain/6.5 (+https://zride.pages.dev)', 'Accept': 'application/rss+xml, application/xml, text/xml, text/html' } });
    const txt = (await r.text()).slice(0, 200000);
    return new Response(txt, { status: r.status, headers: { ...CORS, 'Content-Type': 'text/plain; charset=utf-8' } });
  } catch (e) {
    return json({ error: { code: 'zb-fetch', message: String((e && e.message) || e) } }, 502);
  }
}

export default {
  async fetch(request, env, ctx) {
    const url = new URL(request.url);
    if (url.pathname.startsWith('/api/brain/fetch')) return proxyFetch(request);
    if (url.pathname.startsWith('/api/brain')) return brain(request);
    return env.ASSETS.fetch(request);   /* everything else = the static Zride app */
  }
};
