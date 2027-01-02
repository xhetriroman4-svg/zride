/* v6.6 worker harness — latency-aware routing (health map, fast lane) run locally. */
import { readFileSync } from 'fs';
const src = readFileSync('/home/z/my-project/zride/app/worker/_worker.js', 'utf8');
const mod = await import('data:text/javascript;base64,' + Buffer.from(src).toString('base64'));

let mode = 'ok';           /* ok | busy(all) | busy45(only 4.5 busy) | slowzai */
let hits = [];             /* every upstream attempt: host|model */
const up = url => new URL(url).host.includes('z.ai') ? 'z.ai' : 'bigmodel';

globalThis.fetch = async (url, init) => {
  const body = JSON.parse(init.body);
  hits.push(up(url) + '|' + body.model);
  if (mode === 'busy' || (mode === 'busy45' && body.model === 'glm-4.5-flash'))
    return new Response(JSON.stringify({ error: { code: '1305', message: 'busy' } }), { status: 429, headers: { 'content-type': 'application/json' } });
  if (mode === 'slowzai' && new URL(url).host.includes('z.ai')) await new Promise(r => setTimeout(r, 5500));
  return new Response(JSON.stringify({ choices: [{ message: { content: 'OK-' + body.model } }] }), { status: 200, headers: { 'content-type': 'application/json' } });
};

const req = (path, body, method) => new Request('https://zride.test' + path, { method: method || 'POST', body, headers: { 'content-type': 'application/json', 'cf-connecting-ip': '1.2.3.4' } });
const env = { ASSETS: { fetch: async () => new Response('asset') } };
const post = q => req('/api/brain/chat/completions' + (q || ''), JSON.stringify({ model: 'glm-4.5-flash', messages: [{ role: 'user', content: 'hi' }], max_tokens: 10 }));

/* 1 — health endpoint advertises v6.6 routing */
let r = await mod.default.fetch(req('/api/brain/chat/completions/health', null, 'GET'), env);
const h = JSON.parse(await r.text());
console.log('health:', r.status, 'v' + h.v, '| routing:', h.routing, '| laneFast:', h.laneFast);
if (!/^6\.[67]$/.test(h.v) || h.laneFast !== 'on') { console.log('FAIL: health payload'); process.exit(1); }

/* 2 — first success: tries the requested model, reports Ms + lane headers */
hits = [];
r = await mod.default.fetch(post(), env);
console.log('std-ok:', r.status, await r.text(), '| up:', r.headers.get('x-zbrain-upstream'), '| model:', r.headers.get('x-zbrain-model'), '| ms:', r.headers.get('x-zbrain-ms'), '| lane:', r.headers.get('x-zbrain-lane'));
if (r.status !== 200 || !r.headers.get('x-zbrain-ms')) { console.log('FAIL: std headers'); process.exit(1); }

/* 3 — health map learns: z.ai goes SLOW (5.5s) → the next std request must try bigmodel first */
mode = 'slowzai';
hits = [];
r = await mod.default.fetch(post(), env); await r.text();
if (!hits[0].startsWith('z.ai|')) { console.log('FAIL: expected z.ai first, got:', JSON.stringify(hits)); process.exit(1); }
hits = [];
r = await mod.default.fetch(post(), env); await r.text();
console.log('learned latency → first rung now:', hits[0]);
if (!hits[0].startsWith('bigmodel|')) { console.log('FAIL: latency-aware sorting did not demote the slow upstream'); process.exit(1); }

/* 4 — busy wave on the requested model, calm 4.6v pool answers; then the boxed rungs
       are SKIPPED entirely on the next request (healthy alternative exists) */
mode = 'busy45';   /* only the 4.5 pools are busy; the calm 4.6v pool answers */
hits = [];
r = await mod.default.fetch(post(), env);
console.log('4.5-busy fallback:', r.status, await r.text(), '| order:', hits.join(' , '));
if (r.status !== 200 || !hits.some(x => x.includes('glm-4.6v-flash'))) { console.log('FAIL: did not reach the calm 4.6v rung'); process.exit(1); }
hits = [];
r = await mod.default.fetch(post(), env); await r.text();
console.log('next request goes straight to:', hits.join(' , '));
if (!hits[0].includes('glm-4.6v-flash') || hits.some(x => x.includes('glm-4.5-flash'))) { console.log('FAIL: boxed 4.5 rungs should be demoted below the healthy 4.6v pool'); process.exit(1); }

/* 5 — fast lane: no jitter naps, boxed models skipped straight to the calm pool */
hits = [];
const t0 = Date.now();
r = await mod.default.fetch(post('?lane=fast'), env);
const fastMs = Date.now() - t0;
console.log('fast-lane:', r.status, '| first rung:', hits[0], '| total attempts:', hits.length, '| wall ms:', fastMs);
if (!hits.every(x => x.includes('glm-4.6v-flash'))) { console.log('FAIL: fast lane should skip the boxed model'); process.exit(1); }

/* 6 — model allowlist still enforced */
r = await mod.default.fetch(req('/api/brain/chat/completions', JSON.stringify({ model: 'gpt-4o', messages: [] })), env);
console.log('allowlist:', r.status, await r.text());
if (r.status !== 400) { console.log('FAIL: allowlist'); process.exit(1); }

/* 7 — boxes hold 90s by design (recovery by time, not instantly) — but the map reports them */
mode = 'ok';
r = await mod.default.fetch(req('/api/brain/chat/completions/health', null, 'GET'), env);
const h2 = JSON.parse(await r.text());
const boxes = Object.entries(h2.health).filter(([k, v]) => v.boxed).map(([k]) => k);
console.log('boxed rungs (with countdown):', boxes.join(', ') || '(none)');
if (!boxes.some(k => k.includes('glm-4.5-flash'))) { console.log('FAIL: 4.5 rungs should be boxed for ' + '90s'); process.exit(1); }
if (src.includes('const BOX_MS = 90000') === false) { console.log('FAIL: BOX_MS must be 90000'); process.exit(1); }

/* 8 — RSS proxy allowlist intact */
r = await mod.default.fetch(req('/api/brain/fetch?url=https%3A%2F%2Fevil.example.com', null, 'GET'), env);
console.log('rss allowlist:', r.status);
if (r.status !== 403) { console.log('FAIL: rss allowlist'); process.exit(1); }

console.log('ALL v6.6 WORKER HARNESS CHECKS DONE');
