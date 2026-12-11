"""18화 HappyWan 영상 11컷 (12/11)
결과: ep18/prod/clips_raw/NN.mp4 (happy_wan 720p, 소리 없음)
"""
import re, subprocess, json, os, concurrent.futures as cf
G = 'C:/project/youtube/shorts/gomgom'
OUT = f'{G}/ep18/prod/clips_raw'; os.makedirs(OUT, exist_ok=True)
HF = 'C:/Users/cine1/AppData/Roaming/npm/higgsfield.cmd'
run = lambda a: subprocess.run(a, capture_output=True, text=True, encoding='utf-8', errors='replace', stdin=subprocess.DEVNULL)

def prompt(ep, k):
    t = open(f'{G}/ep{ep}/prod/generate.sh', encoding='utf-8').read()
    var = lambda n: re.search(r'^' + n + r'="(.*?)"\s*$', t, re.M | re.S).group(1)
    MOV = dict(re.findall(r'^MOV\[(\d\d)\]="(.*?)"', t, re.M))
    noc = set(re.search(r'^NOCHARV="(.*)"', t, re.M).group(1).split())
    if k in noc: return f'{MOV[k]}, no characters, no animals, no dolls or figures appear anywhere, {var("VTAIL")}'
    return f'{MOV[k]}, {var("SIZE")}, {var("VTAIL")}'

t18 = open(f'{G}/ep18/prod/generate.sh', encoding='utf-8').read()
DUR = dict(re.findall(r'DUR\[(\d\d)\]=(\d)', t18))

def job(ep, k, model):
    out = f'{OUT}/{k}.mp4'
    if os.path.exists(out): return out, 'skip'
    a = [HF, 'generate', 'create', model, '--prompt', prompt(ep, k), '--start-image', f'{G}/ep{ep}/prod/img/{k}.png',
         '--aspect_ratio', '9:16', '--duration', DUR[k], '--resolution', '720p', '--generate_audio', 'false', '--json']
    for _ in range(4):
        r = run(a)
        try: jid = json.loads(r.stdout)[0]; break
        except Exception: jid = None
    if not jid: return out, 'create fail ' + (r.stdout + r.stderr)[:200]
    url = ''
    for cmd in (['wait'], ['wait'], ['get'], ['get']):
        try: url = json.loads(run([HF, 'generate', *cmd, jid, '--json']).stdout).get('result_url', '')
        except Exception: pass
        if url: break
    if not url: return out, 'no result ' + jid
    run(['curl', '-sL', url, '-o', out]); return out, 'ok ' + jid

jobs = [('18', f'{i:02d}', 'happy_wan') for i in range(1, 12)]
with cf.ThreadPoolExecutor(11) as ex:
    for f in cf.as_completed([ex.submit(job, *j) for j in jobs]):
        print(*f.result(), flush=True)
print('ALL DONE', flush=True)
