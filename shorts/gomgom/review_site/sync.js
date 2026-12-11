// review_site/public → 비공개 버킷(gs://emeraldworks-gomgom-review) 동기화 (12/12)
// 바뀐 파일만 올리고(md5 비교), 로컬에 없는 파일은 버킷에서도 지움.
// 토큰은 firebase CLI 로그인 토큰을 씀 → 실행 전 `firebase projects:list` 한 번으로 갱신(deploy.sh가 해줌)
const fs = require('fs'), path = require('path'), crypto = require('crypto');
const BUCKET = 'emeraldworks-gomgom-review';
const ROOT = path.join(__dirname, 'public');
const tok = () => JSON.parse(fs.readFileSync('C:/Users/cine1/.config/configstore/firebase-tools.json', 'utf8')).tokens.access_token;
const TYPES = { '.html': 'text/html; charset=utf-8', '.htm': 'text/html; charset=utf-8', '.css': 'text/css', '.js': 'text/javascript',
  '.json': 'application/json', '.jpg': 'image/jpeg', '.jpeg': 'image/jpeg', '.png': 'image/png', '.gif': 'image/gif', '.webp': 'image/webp',
  '.svg': 'image/svg+xml', '.mp4': 'video/mp4', '.webm': 'video/webm', '.mp3': 'audio/mpeg', '.wav': 'audio/wav', '.m4a': 'audio/mp4',
  '.txt': 'text/plain; charset=utf-8', '.pdf': 'application/pdf', '.ico': 'image/x-icon', '.xml': 'application/xml' };

function walk(d, out = []) {
  for (const e of fs.readdirSync(d, { withFileTypes: true })) {
    const p = path.join(d, e.name);
    if (e.isDirectory()) walk(p, out); else out.push(p);
  }
  return out;
}

async function listRemote() {
  const m = new Map(); let pageToken = '';
  do {
    const r = await fetch(`https://storage.googleapis.com/storage/v1/b/${BUCKET}/o?fields=items(name,md5Hash),nextPageToken&maxResults=1000${pageToken ? '&pageToken=' + pageToken : ''}`,
      { headers: { Authorization: 'Bearer ' + tok() } });
    const j = await r.json(); if (j.error) throw new Error(j.error.message);
    for (const it of j.items || []) m.set(it.name, it.md5Hash);
    pageToken = j.nextPageToken || '';
  } while (pageToken);
  return m;
}

async function upload(name, file) {
  const ct = TYPES[path.extname(file).toLowerCase()] || 'application/octet-stream';
  for (let i = 0; i < 4; i++) {
    try {
      const r = await fetch(`https://storage.googleapis.com/upload/storage/v1/b/${BUCKET}/o?uploadType=media&name=${encodeURIComponent(name)}`,
        { method: 'POST', headers: { Authorization: 'Bearer ' + tok(), 'Content-Type': ct }, body: fs.readFileSync(file) });
      if (r.ok) return; console.log('재시도', name, r.status, (await r.text()).slice(0, 120));
    } catch (e) { console.log('재시도', name, e.message); }
    await new Promise(s => setTimeout(s, 2000 * (i + 1)));
  }
  throw new Error('업로드 실패 ' + name);
}

(async () => {
  const local = walk(ROOT).map(f => [path.relative(ROOT, f).split(path.sep).join('/'), f]);
  const remote = await listRemote();
  const todo = local.filter(([n, f]) => remote.get(n) !== crypto.createHash('md5').update(fs.readFileSync(f)).digest('base64'));
  const names = new Set(local.map(([n]) => n));
  const gone = [...remote.keys()].filter(n => !names.has(n));
  console.log(`로컬 ${local.length}개 · 올릴 것 ${todo.length}개 · 지울 것 ${gone.length}개`);
  let done = 0, i = 0;
  await Promise.all(Array.from({ length: 8 }, async () => {
    while (i < todo.length) { const [n, f] = todo[i++]; await upload(n, f); if (++done % 50 === 0) console.log(`  ${done}/${todo.length}`); }
  }));
  for (const n of gone) await fetch(`https://storage.googleapis.com/storage/v1/b/${BUCKET}/o/${encodeURIComponent(n)}`, { method: 'DELETE', headers: { Authorization: 'Bearer ' + tok() } });
  console.log('SYNC DONE');
})().catch(e => { console.error('SYNC FAIL', e.message); process.exit(1); });
