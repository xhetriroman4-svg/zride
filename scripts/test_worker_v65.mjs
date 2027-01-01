import { readFileSync } from 'fs';
const src = readFileSync('/home/z/my-project/zride/app/worker/_worker.js', 'utf8');
const mod = await import('data:text/javascript;base64,' + Buffer.from(src).toString('base64'));
let hits = 0;
const seen = [];
globalThis.fetch = async (url, init) => {
  const body = JSON.parse(init.body);
  seen.push(new URL(url).host + ' ' + body.model); hits++;
  if (hits <= 3) return new Response(JSON.stringify({ error: { code: '1305', message: 'busy' } }), { status: 429, headers: { 'content-type': 'application/json' } });
  return new Response(JSON.stringify({ choices: [{ message: { role: 'assistant', content: 'OK-' + body.model } }] }), { status: 200, headers: { 'content-type': 'application/json' } });
};
const req = (path, body, method) => new Request('https://zride.test' + path, { method: method || 'POST', body, headers: { 'content-type': 'application/json', 'cf-connecting-ip': '1.2.3.4' } });
const env = { ASSETS: { fetch: async () => new Response('asset') } };
let r = await mod.default.fetch(req('/api/brain/chat/completions/health', null, 'GET'), env);
console.log('health:', r.status, await r.text());
r = await mod.default.fetch(req('/api/brain/chat/completions', JSON.stringify({ model: 'glm-4.5-flash', messages: [{ role: 'user', content: 'hi' }], max_tokens: 10 })), env);
console.log('busy-retry:', r.status, await r.text(), '| up:', r.headers.get('x-zbrain-upstream'), '| model:', r.headers.get('x-zbrain-model'));
console.log('attempts:', seen.join(' ; '));
r = await mod.default.fetch(req('/api/brain/chat/completions', JSON.stringify({ model: 'gpt-4o', messages: [] })), env);
console.log('allowlist:', r.status, await r.text());
hits = 0; seen.length = 0;
globalThis.fetch = async (url, init) => {
  const body = JSON.parse(init.body); seen.push(new URL(url).host + ' ' + body.model);
  if (body.model === 'glm-4.6v-flash' && new URL(url).host.includes('bigmodel'))
    return new Response(JSON.stringify({ choices: [{ message: { content: 'FB-WIN' } }] }), { status: 200, headers: { 'content-type': 'application/json' } });
  return new Response(JSON.stringify({ error: { code: '1305', message: 'busy' } }), { status: 429, headers: { 'content-type': 'application/json' } });
};
r = await mod.default.fetch(req('/api/brain/chat/completions', JSON.stringify({ messages: [{ role: 'user', content: 'hi' }], max_tokens: 10 })), env);
console.log('4.6v-fallback:', r.status, await r.text(), '| model:', r.headers.get('x-zbrain-model'));
console.log('ladder:', seen.join(' ; '));
let n = 0;
globalThis.fetch = async () => { n++; return new Response(JSON.stringify({ error: { code: '1113', message: 'balance' } }), { status: 402, headers: { 'content-type': 'application/json' } }); };
r = await mod.default.fetch(req('/api/brain/chat/completions', JSON.stringify({ model: 'glm-4.5-flash', messages: [] })), env);
console.log('hard-error stop:', r.status, 'attempts:', n, await r.text());
r = await mod.default.fetch(new Request('https://zride.test/api/brain/fetch?url=https://x.dev/feed'), env);
console.log('rss-allowlist:', r.status);
console.log('ALL WORKER HARNESS CHECKS DONE');
