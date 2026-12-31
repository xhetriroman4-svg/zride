/* Zride — Z-BRAIN proxy (Cloudflare Pages Function, advanced mode via _worker.js)
   Why: open.bigmodel.cn / api.z.ai answer the CORS preflight without Access-Control headers, so a browser
   can never call them directly. This function (same-origin with zride.pages.dev) answers CORS for any origin
   (website, localhost dev, APK file://), injects the API key server-side and forwards the OpenAI-style body.
   Free models only are requested by the app (glm-4.7-flash / glm-4.5-flash / glm-4.6v-flash).           */
const UP = {
  bm : 'https://open.bigmodel.cn/api/paas/v4/chat/completions',
  zai: 'https://api.z.ai/api/paas/v4/chat/completions'
};
const KEY = '5dd94d6bbd34438997c4003f4e976e54.KJeJw1Lpdl1rZZdU';
const CORS = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'POST, GET, OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type, Authorization',
  'Access-Control-Max-Age': '86400'
};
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

async function brain(request) {
  if (request.method === 'OPTIONS') return new Response(null, { status: 204, headers: CORS });
  const url = new URL(request.url);
  if (url.pathname.endsWith('/health')) return json({ ok: true, worker: 'zride-brain', upstreams: Object.keys(UP) });
  if (request.method !== 'POST') return json({ error: { code: 'zb-method', message: 'POST an OpenAI-style chat/completions JSON body' } }, 400);
  const ip = (request.headers.get('cf-connecting-ip') || request.headers.get('x-forwarded-for') || 'anon').split(',')[0].trim();
  if (limited(ip)) return json({ error: { code: 'zb-rate', message: 'too many brain requests from this address — wait a few minutes' } }, 429);
  let body;
  try { body = await request.text(); JSON.parse(body); } catch (e) { return json({ error: { code: 'zb-body', message: 'invalid JSON body' } }, 400); }
  /* v6.4: a body without a model makes bigmodel.cn crash with a Java NPE (500
     "Cannot invoke String.toLowerCase() … getModel() is null") — inject the default. */
  try {
    const parsed = JSON.parse(body);
    if (!parsed.model) { parsed.model = 'glm-4.5-flash'; body = JSON.stringify(parsed); }
    else if (!/^(glm-4\.[5-7](v)?-flash|glm-4-flash)$/.test(String(parsed.model))) {
      return json({ error: { code: 'zb-model', message: 'model not allowed: ' + parsed.model + ' (use glm-4.5-flash / glm-4.7-flash / glm-4.6v-flash)' } }, 400);
    }
  } catch (e) { /* keep the raw body — upstream will complain */ }
  const up = url.searchParams.get('up') === 'zai' ? UP.zai : UP.bm;
  try {
    const r = await fetch(up, { method: 'POST', headers: { 'Content-Type': 'application/json', 'Authorization': 'Bearer ' + KEY }, body });
    const txt = await r.text();
    return new Response(txt, { status: r.status, headers: { ...CORS, 'Content-Type': r.headers.get('content-type') || 'application/json', 'X-ZBrain-Upstream': up === UP.zai ? 'z.ai' : 'bigmodel.cn' } });
  } catch (e) {
    return json({ error: { code: 'zb-upstream', message: String((e && e.message) || e) } }, 502);
  }
}

/* RSS/HTML proxy for Nepali news feeds (they send no CORS headers). Allowlist only. */
const FETCH_OK = ['feeds.bbci.co.uk', 'www.onlinekhabar.com', 'www.ratopati.com', 'www.setopati.com', 'www.nepalitimes.com'];
async function proxyFetch(request) {
  if (request.method === 'OPTIONS') return new Response(null, { status: 204, headers: CORS });
  const raw = new URL(request.url).searchParams.get('url');
  let u; try { u = new URL(raw || ''); } catch (e) { return json({ error: { code: 'zb-url', message: 'missing or invalid url' } }, 400); }
  if (!FETCH_OK.includes(u.hostname)) return json({ error: { code: 'zb-host', message: 'host not allowlisted: ' + u.hostname } }, 403);
  try {
    const r = await fetch(u.href, { headers: { 'User-Agent': 'ZrideBrain/6.1 (+https://zride.pages.dev)', 'Accept': 'application/rss+xml, application/xml, text/xml, text/html' } });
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
