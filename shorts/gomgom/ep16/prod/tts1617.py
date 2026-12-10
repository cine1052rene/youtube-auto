# -*- coding: utf-8 -*-
import json, pathlib, sys, shutil
sys.path.insert(0, 'C:/project/youtube/shorts/gomgom')
_a = sys.argv[:]; sys.argv = ['x']  # tts_redo의 인자 처리 루프가 아무것도 안 하도록
import tts_redo as T
EPN = _a[1] if len(_a) > 1 else '16'
H = pathlib.Path(f'C:/project/youtube/shorts/gomgom/ep{EPN}')
out = H / 'audio/luna'; out.mkdir(parents=True, exist_ok=True)
shots = json.load(open(H / 'lines.json', encoding='utf-8'))['shots']
res = {}
for s in shots:
    sid, want = s['id'], s['narrator']
    f = out / f'{sid}.mp3'
    if f.exists(): print(sid, '있음', flush=True); continue
    best = None
    for i in range(3):
        c = out / f'{sid}_cand{i}.mp3'
        if not T.gen(want, c): print(sid, '생성 실패', flush=True); continue
        sc = T.score(c, want); print(f'{sid} 후보{i} {sc[1]:.2f}/{sc[2]:.2f} {sc[3]}', flush=True)
        if best is None or sc[0] > best[0][0]: best = (sc, c)
        if sc[1] >= 0.95 and sc[2] >= 0.6: break
    if best: shutil.copy(best[1], f); res[sid] = [round(best[0][1], 2), round(best[0][2], 2), best[0][3]]
json.dump(res, open(H / 'audio/tts_check.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print('ALL DONE', flush=True)
