"""HappyWan / HappyWan Prime 비교 시험 (12/11) — 씨댄스 2.5와 같은 시작 그림·같은 문장, 720p 4초, 소리 없음
결과: shorts/gomgom/test_hw/{ep}_{key}_{model}.mp4
"""
import re, subprocess, json, os, concurrent.futures as cf
G = 'C:/project/youtube/shorts/gomgom'
OUT = f'{G}/test_hw'; os.makedirs(OUT, exist_ok=True)
HF = 'C:/Users/cine1/AppData/Roaming/npm/higgsfield.cmd'
run = lambda a: subprocess.run(a, capture_output=True, text=True, encoding='utf-8', errors='replace', stdin=subprocess.DEVNULL)

def prompt(ep, k):
    t = open(f'{G}/ep{ep}/prod/generate.sh', encoding='utf-8').read()
    var = lambda n: re.search(r'^' + n + r'="(.*?)"\s*$', t, re.M | re.S).group(1)
    MOV = dict(re.findall(r'^MOV\[(\d\d)\]="(.*)"$', t, re.M))
    noc = set(re.search(r'^NOCHARV="(.*)"', t, re.M).group(1).split())
    if k in noc: return f'{MOV[k]}, no characters, no animals, no dolls or figures appear anywhere, {var("VTAIL")}'
    return f'{MOV[k]}, {var("SIZE")}, {var("VTAIL")}'

def job(ep, k, model):
    out = f'{OUT}/{ep}_{k}_{model}.mp4'
    if os.path.exists(out): return out, 'skip'
    a = [HF, 'generate', 'create', model, '--prompt', prompt(ep, k), '--start-image', f'{G}/ep{ep}/prod/img/{k}.png',
         '--aspect_ratio', '9:16', '--duration', '4', '--resolution', '720p', '--generate_audio', 'false', '--json']
    for _ in range(4):
        r = run(a)
        try: jid = json.loads(r.stdout)[0]; break
        except Exception: jid = None
    if not jid: return out, 'create fail ' + (r.stdout + r.stderr)[:200]
    url = ''
    for cmd in (['wait'], ['get']):
        try: url = json.loads(run([HF, 'generate', *cmd, jid, '--json']).stdout).get('result_url', '')
        except Exception: pass
        if url: break
    if not url: return out, 'no result ' + jid
    run(['curl', '-sL', url, '-o', out]); return out, 'ok ' + jid

jobs = [(e, k, m) for e, k in (('16', '02'), ('16', '07'), ('17', '05')) for m in ('happy_wan', 'happy_wan_prime')]
with cf.ThreadPoolExecutor(6) as ex:
    for f in cf.as_completed([ex.submit(job, *j) for j in jobs]):
        print(*f.result(), flush=True)
print('ALL DONE', flush=True)
