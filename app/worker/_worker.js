/* Zride — Z-BRAIN proxy (Cloudflare Pages Function, advanced mode via _worker.js)
   Why: open.bigmodel.cn / api.z.ai answer the CORS preflight without Access-Control headers, so a browser
   can never call them directly. This function (same-origin with zride.pages.dev) answers CORS for any origin
   (website, localhost dev, APK file://), injects the API key server-side and forwards the OpenAI-style body.
   v6.5 FAILOVER: every free flash pool 1305s ("访问量过大") in waves; upstream×upstream retries server-side.
   v6.6 LATENCY-AWARE (live-tested 2027-01-02): the fixed ladder burned 14–30s when the FIRST rungs were busy
   and the calm one was last. Now each isolate keeps a health map (rolling EWMA latency + failures per
   upstream|model, 90s penalty box) and tries rungs FASTEST-HEALTHY-FIRST, so a calm glm-4.6v-flash on z.ai
   (~0.3s live) wins immediately. Casual chat opts into the FAST LANE (?lane=fast): 9s fail-fast, no jitter
   naps, model flipped straight to the calm pool. Response headers X-ZBrain-Upstream/-Model/-Ms make every
   round-trip auditable from the app.
   v6.7 RATE WAVES: 1302 "您的账户已达到速率限制" (account rate limit) arrives in per-minute waves and was
   treated as a HARD error — the ladder stopped instead of trying the other upstream, and callers got a
   dead end. Now 1302/429/速率限制 are BUSY: the rung gets a SHORT 25s box (it clears within a minute) and the
   ladder moves on. And when a fast-lane sweep finds every rung busy, it takes one 700ms breath and sweeps
   the calm 4.6v pool once more before giving up — the waves pass in seconds.                       */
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

/* ---- v6.6 health map: per (upstream|model) EWMA latency + failures. Lives per isolate; that is fine —
   every edge POP learns its own pools. A boxed rung (recent hard failure) is skipped for BOX_MS.        */
const BOX_MS = 90000;
const BOX_RATE_MS = 25000;        /* v6.7: rate-limit (1302) clears within a minute — short box */
const health = new Map();          /* key 'zai|glm-4.5-flash' -> { ms:ewma, bad:n, box:until } */
function hkey(up, mo) { return up + '|' + mo; }
function hnote(key, ok, ms, rate) {
  const now = Date.now();
  let h = health.get(key);
  if (!h) { h = { ms: 0, bad: 0, box: 0 }; health.set(key, h); }
  if (ok) {
    const ewma = h.ms ? h.ms * 0.6 + ms * 0.4 : Math.max(ms, 1);
    h.ms = Math.max((ms > (h.ms || 0) * 2 && ms - (h.ms || 0) > 2000) ? ms : ewma, 1);   /* sudden big slowdown: JUMP, don't crawl; never 0 (0 would read as unknown) */
    h.bad = Math.max(0, h.bad - 1); h.box = 0;
  } else { h.bad++; h.box = now + (rate ? BOX_RATE_MS : BOX_MS); h.ms = h.ms * 0.7 + Math.max(rate ? 3000 : 12000, ms) * 0.3; }
}
function hboxed(key) { const h = health.get(key); return !!(h && h.box > Date.now()); }
function hscore(key) {              /* lower = try sooner. boxed rungs sink to the bottom */
  const h = health.get(key);
  if (!h) return 4500;              /* unknown ≈ assume ~4.5s: measured rungs slower than that get demoted below it */
  if (hboxed(key)) return 100000 + h.bad * 1000;
  return (h.ms > 0 ? h.ms : 6000) + h.bad * 1500;   /* 0 or never-ok = unknown latency */
}
function hgood(key) { const h = health.get(key); return !h || (h.bad === 0 && !hboxed(key)); }
function hstat() {
  const out = {};
  for (const [k, v] of health) out[k] = { ms: Math.round(v.ms || 0), bad: v.bad, boxed: v.box > Date.now() ? Math.round((v.box - Date.now()) / 1000) + 's' : 0 };
  return out;
}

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

/* one upstream attempt — returns {ok, status, txt, code, ms} */
async function hit(up, body, timeoutMs) {
  const t0 = Date.now();
  const ctl = new AbortController();
  const to = setTimeout(() => ctl.abort(), timeoutMs || 28000);
  try {
    const r = await fetch(UP[up], { method: 'POST', headers: { 'Content-Type': 'application/json', 'Authorization': 'Bearer ' + KEY }, body, signal: ctl.signal });
    const txt = await r.text();
    let code = null;
    try { const j = JSON.parse(txt); code = j && j.error ? String(j.error.code) : null; } catch (e) {}
    return { ok: r.ok && !code, status: r.status, txt, code, up, ms: Date.now() - t0 };
  } catch (e) {
    return { ok: false, status: 0, txt: '', code: 'net:' + String((e && e.message) || e).slice(0, 60), up, ms: Date.now() - t0 };
  } finally { clearTimeout(to); }
}
/* v6.7: BUSY = transient — keep moving down the ladder. 1302 rate-limit joins the club
   (per-minute account cap; the other upstream still answers, and a 25s box unblocks it). */
const RATE = c => c === '1302' || /速率限制|rate.?limit/i.test(String(c || ''));
const BUSY = c => c === '1305' || c === '429' || c === '1302' || /overload|too many|访问量|速率限制|rate.?limit/i.test(String(c || ''));

async function brain(request) {
  if (request.method === 'OPTIONS') return new Response(null, { status: 204, headers: CORS });
  const url = new URL(request.url);
  if (url.pathname.endsWith('/health')) return json({ ok: true, worker: 'zride-brain', v: '6.7', routing: 'latency-aware (fastest-healthy first)', laneFast: 'on', rateWaves: '1302 busy + 25s box + calm-pool resweep', textFallback: TEXT_FB, upstreams: Object.keys(UP), health: hstat() });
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

  /* v6.6 lanes:
     normal — health-sorted rungs of (requested model, both upstreams) then the calm 4.6v pool, 28s cap, small
              jitter naps only between DIFFERENT rungs.
     fast   — ?lane=fast: 9s fail-fast per rung, zero naps, and skip straight to the calm pool when the
              requested model is already boxed. Casual ZARA chat uses this (a human answers in ~2s).        */
  const fast = url.searchParams.get('lane') === 'fast';
  const rungTimeout = fast ? 9000 : 28000;
  let rungs = [];
  for (const up of ['zai', 'bm']) rungs.push({ up, mo: model });
  if (model !== TEXT_FB) for (const up of ['zai', 'bm']) rungs.push({ up, mo: TEXT_FB });
  if (fast && !hgood(hkey('zai', model)) && !hgood(hkey('bm', model))) {
    rungs = rungs.filter(r => r.mo === TEXT_FB);       /* requested model is hot — go straight to the calm pool */
  }
  rungs.sort((a, b) => hscore(hkey(a.up, a.mo)) - hscore(hkey(b.up, b.mo)));

  let lastErr = null;
  /* v6.7: a fast-lane sweep that found every rung busy takes ONE breath and retries the calm
     pool — the 1302/1305 waves pass within seconds, and callers (voice calls!) get their
     answer instead of a dead end. */
  const passes = fast ? 2 : 1;
  for (let pass = 0; pass < passes; pass++) {
    if (pass > 0) { await sleep(700); }
    for (let i = 0; i < rungs.length; i++) {
      const { up, mo } = rungs[i];
      if (pass > 0 && mo !== TEXT_FB) continue;                      /* second fast pass: calm pool only */
      if (!fast && i > 0 && rungs[i - 1].mo === mo) await sleep(140); /* tiny breath between same-model retries */
      let b = body;
      if (mo !== model) { try { const p = JSON.parse(body); p.model = mo; b = JSON.stringify(p); } catch (e) {} }
      const r = await hit(up, b, rungTimeout);
      hnote(hkey(up, mo), r.ok, r.ms, RATE(r.code));
      if (r.ok) return new Response(r.txt, { status: 200, headers: { ...CORS, 'Content-Type': 'application/json', 'X-ZBrain-Upstream': up, 'X-ZBrain-Model': mo, 'X-ZBrain-Ms': String(r.ms), 'X-ZBrain-Lane': fast ? 'fast' : 'std' } });
      lastErr = r;
      if (fast && BUSY(r.code)) continue;                            /* fast lane: fail fast, next rung */
      if (!BUSY(r.code) && r.status !== 0 && r.status !== 500 && r.status !== 502 && r.status !== 503 && r.status !== 504) break;   /* hard error — do not spin */
    }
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
    const r = await fetch(u.href, { headers: { 'User-Agent': 'ZrideBrain/6.6 (+https://zride.pages.dev)', 'Accept': 'application/rss+xml, application/xml, text/xml, text/html' } });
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
