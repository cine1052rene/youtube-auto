"""16·17화 씨댄스 2.5 영상 생성 v3 (12/10) — 인물 없는 컷(NOCHARV)엔 SIZE 대신 "인형 없음", 로그 vid2.log
사용: python -u vid1617b.py 16 [마감HH:MM]
- clips_raw/NN.mp4 있으면 건너뜀
- vid.log에 '시작 NN ... jid'만 있고 파일이 없으면 → 새로 만들지 않고 그 jid 결과를 받아옴(크레딧 중복 방지)
- 마감 시각이 지나면 새 컷은 시작하지 않음
"""
import re, subprocess, json, os, sys, time, datetime
ep = sys.argv[1]
deadline = sys.argv[2] if len(sys.argv) > 2 and sys.argv[2] != '-' else None
os.chdir(f'C:/project/youtube/shorts/gomgom/ep{ep}/prod')
os.makedirs('clips_raw', exist_ok=True)
t = open('generate.sh', encoding='utf-8').read()
var = lambda n: re.search(r'^' + n + r'="(.*?)"\s*$', t, re.M | re.S).group(1)
SIZE, VTAIL = var('SIZE'), var('VTAIL')
MOV = dict(re.findall(r'^MOV\[(\d\d)\]="(.*)"$', t, re.M))
NOCHAR = set(re.search(r'^NOCHARV="(.*)"', t, re.M).group(1).split())
DUR = dict(re.findall(r'DUR\[(\d\d)\]=(\d+)', t))
HF = 'C:/Users/cine1/AppData/Roaming/npm/higgsfield.cmd'
run = lambda a: subprocess.run(a, capture_output=True, text=True, encoding='utf-8', errors='replace', stdin=subprocess.DEVNULL)
log = open('vid2.log', 'rb').read().decode('utf-8', 'replace') if os.path.exists('vid2.log') else ''
log += open('vid2.log', 'rb').read().decode('cp949', 'replace') if os.path.exists('vid2.log') else ''
started = {}
for k, jid in re.findall(r'(\d\d) \d+ ([0-9a-f-]{36})', log):
    started[k] = jid

def fetch(k, jid, out):
    w = run([HF, 'generate', 'wait', jid, '--json'])
    try: url = json.loads(w.stdout).get('result_url', '')
    except Exception: url = ''
    if not url:
        g = run([HF, 'generate', 'get', jid, '--json'])
        try: url = json.loads(g.stdout).get('result_url', '')
        except Exception: url = ''
    if url: run(['curl', '-sL', url, '-o', out]); print('완료', k, flush=True)
    else: print('결과없음', k, jid, flush=True)

def past_deadline():
    if not deadline: return False
    h, m = map(int, deadline.split(':'))
    now = datetime.datetime.now()
    return now.hour * 60 + now.minute >= h * 60 + m

KEYS = sys.argv[3].split(',') if len(sys.argv) > 3 else ['01','02','03','04','05','06','07','08','09','10','11']
for k in KEYS:
    out = f'clips_raw/{k}.mp4'
    if os.path.exists(out) and os.path.getsize(out) > 0: print('있음', k, flush=True); continue
    if k in started:
        print('이어받기', k, started[k], flush=True); fetch(k, started[k], out); continue
    if past_deadline():
        print('마감 — 새 컷 시작 안 함', k, flush=True); break
    a = [HF, 'generate', 'create', 'seedance_2_5', '--prompt', (f'{MOV[k]}, no characters, no animals, no dolls or figures appear anywhere, {VTAIL}' if k in NOCHAR else f'{MOV[k]}, {SIZE}, {VTAIL}'), '--mode', 'omni_reference',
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
    fetch(k, jid, out)
print('ALL DONE', flush=True)
