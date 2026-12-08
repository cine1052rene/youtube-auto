import re, subprocess, json, os, time
import sys
os.chdir(f'C:/project/youtube/shorts/gomgom/ep{sys.argv[1]}/prod')
os.makedirs('clips_raw', exist_ok=True)
t = open('generate.sh', encoding='utf-8').read()
var = lambda n: re.search(r'^' + n + r'="(.*?)"\s*$', t, re.M | re.S).group(1)
SIZE, VTAIL = var('SIZE'), var('VTAIL')
MOV = dict(re.findall(r'^MOV\[(\d\d)\]="(.*)"$', t, re.M))
DUR = dict(re.findall(r'DUR\[(\d\d)\]=(\d+)', t))
HF = 'C:/Users/cine1/AppData/Roaming/npm/higgsfield.cmd'
run = lambda a: subprocess.run(a, capture_output=True, text=True, encoding='utf-8', errors='replace', stdin=subprocess.DEVNULL)
for k in ['01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11']:
    out = f'clips_raw/{k}.mp4'
    if os.path.exists(out) and os.path.getsize(out) > 0: print('있음', k, flush=True); continue
    a = [HF, 'generate', 'create', 'seedance_2_5', '--prompt', f'{MOV[k]}, {SIZE}, {VTAIL}', '--mode', 'omni_reference',
         '--start-image', f'img/{k}.png', '--aspect_ratio', '9:16', '--duration', DUR[k], '--generate_audio', 'false',
         '--resolution', '720p', '--bitrate_mode', 'high', '--json']
    jid = None
    for _ in range(5):
        r = run(a)
        try: jid = json.loads(r.stdout)[0]; break
        except Exception:
            print('재시도', k, (r.stdout + r.stderr)[:200].replace('\n', ' '), flush=True); time.sleep(30)
    if not jid: print('실패', k, flush=True); continue
    print('시작', k, DUR[k], jid, flush=True)
    w = run([HF, 'generate', 'wait', jid, '--json'])
    try: url = json.loads(w.stdout).get('result_url', '')
    except Exception: url = ''
    if not url:
        g = run([HF, 'generate', 'get', jid, '--json'])
        try: url = json.loads(g.stdout).get('result_url', '')
        except Exception: url = ''
    if url: run(['curl', '-sL', url, '-o', out]); print('완료', k, flush=True)
    else: print('결과없음', k, jid, flush=True)
print('ALL DONE', flush=True)
