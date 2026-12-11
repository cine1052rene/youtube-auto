// gomgom-review.web.app 문지기 (12/12) — 허용된 구글 계정으로 로그인한 사람에게만 비공개 버킷의 파일을 보내줌
const { onRequest } = require('firebase-functions/v2/https');
const admin = require('firebase-admin');
const { Storage } = require('@google-cloud/storage');
admin.initializeApp();
const bucket = new Storage().bucket('emeraldworks-gomgom-review');
const ALLOW = ['cine1052rene@gmail.com'];
const DAYS = 14;

function cookie(req, name) {
  const m = (req.headers.cookie || '').match(new RegExp('(?:^|;\\s*)' + name + '=([^;]+)'));
  return m ? decodeURIComponent(m[1]) : '';
}

exports.gomgomReview = onRequest({ region: 'asia-northeast3', memory: '256MiB', timeoutSeconds: 300, maxInstances: 5 }, async (req, res) => {
  res.set('Cache-Control', 'private, no-store');
  // 로그인 페이지가 보낸 ID 토큰 → 세션 쿠키 발급
  if (req.path === '/__session' && req.method === 'POST') {
    try {
      const t = await admin.auth().verifyIdToken(String((req.body || {}).idToken || ''));
      if (!t.email_verified || !ALLOW.includes(t.email)) return res.status(403).json({ ok: false, msg: '허용되지 않은 계정이에요' });
      const sc = await admin.auth().createSessionCookie(req.body.idToken, { expiresIn: DAYS * 864e5 });
      res.set('Set-Cookie', `__session=${sc}; Max-Age=${DAYS * 86400}; Path=/; HttpOnly; Secure; SameSite=Lax`);
      return res.json({ ok: true });
    } catch (e) { return res.status(401).json({ ok: false, msg: '로그인 확인 실패' }); }
  }
  if (req.path === '/__logout') {
    res.set('Set-Cookie', '__session=; Max-Age=0; Path=/; HttpOnly; Secure; SameSite=Lax');
    return res.redirect(302, '/login.html');
  }
  // 세션 확인
  let ok = false;
  try { const d = await admin.auth().verifySessionCookie(cookie(req, '__session')); ok = ALLOW.includes(d.email); } catch (e) {}
  if (!ok) {
    const html = /\.html?$/.test(req.path) || req.path.endsWith('/') || !/\.[a-z0-9]+$/i.test(req.path);
    return html ? res.redirect(302, '/login.html?next=' + encodeURIComponent(req.originalUrl)) : res.status(401).send('login required');
  }
  // 경로 → 버킷 파일
  let p = decodeURIComponent(req.path).replace(/^\/+/, '');
  if (p.includes('..')) return res.status(400).send('bad path');
  if (p === '' || p.endsWith('/')) p += 'index.html';
  else if (!/\.[a-z0-9]+$/i.test(p)) return res.redirect(301, req.path + '/' + (req.url.includes('?') ? req.url.slice(req.url.indexOf('?')) : ''));
  const f = bucket.file(p);
  let meta;
  try { [meta] = await f.getMetadata(); } catch (e) { return res.status(404).send('Page Not Found'); }
  const size = Number(meta.size);
  res.set('Content-Type', meta.contentType || 'application/octet-stream');
  res.set('Accept-Ranges', 'bytes');
  res.set('ETag', meta.etag);
  if (req.headers['if-none-match'] === meta.etag) return res.status(304).end();
  const range = /bytes=(\d*)-(\d*)/.exec(req.headers.range || '');
  let start = 0, end = size - 1;
  if (range) {
    if (range[1]) { start = +range[1]; if (range[2]) end = Math.min(+range[2], size - 1); }
    else if (range[2]) start = Math.max(0, size - +range[2]);
    if (start > end || start >= size) { res.set('Content-Range', `bytes */${size}`); return res.status(416).end(); }
    res.status(206).set('Content-Range', `bytes ${start}-${end}/${size}`);
  }
  res.set('Content-Length', String(end - start + 1));
  if (req.method === 'HEAD') return res.end();
  f.createReadStream({ start, end }).on('error', () => res.destroy()).pipe(res);
});
