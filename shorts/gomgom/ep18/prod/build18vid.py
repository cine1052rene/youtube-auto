"""18화 영상 확인 페이지 ep18vid (12/11, HappyWan)"""
import json, html, subprocess, glob, os
base = 'C:/project/youtube/shorts/gomgom/'
FF = glob.glob('C:/Users/cine1/AppData/Local/Microsoft/WinGet/Packages/Gyan.FFmpeg*/*/bin')[0] + '/ffmpeg'
dst = base + 'review_site/public/ep18vid/'; os.makedirs(dst, exist_ok=True)
head = open(base + 'review_site/public/ep18img/index.html', encoding='utf-8').read()
head = head[:head.index('<h1>')].replace('18화 그림 확인', '18화 영상 확인')
notes = {
 '01': '카메라가 아주 조금만 다가감(눈은 내림)',
 '06': '카메라가 원을 그리며 내려오지 않고 거의 그대로(촛불·불만 흔들림)',
 '07': '창가 쪽에 눈송이가 실내로 조금 날리는 듯 보임 — 확인 필요',
 '11': '01과 같은 그림이라 비슷해 보임, 멀어지는 움직임이 작음',
}
d = json.load(open(base + 'ep18/lines.json', encoding='utf-8'))
out = []
for s in d['shots']:
    k = s['id']
    subprocess.run([FF, '-y', '-loglevel', 'error', '-i', f'{base}ep18/prod/clips_raw/{k}.mp4', '-vf', 'scale=360:-2',
                    '-c:v', 'libx264', '-crf', '26', '-pix_fmt', 'yuv420p', '-movflags', '+faststart', '-an', f'{dst}{k}.mp4'])
    n = notes.get(k)
    cls = 'c bad' if n and n.startswith('⚠') else 'c now'
    out.append(f'<div class="{cls}"><video controls muted playsinline preload="metadata" src="{k}.mp4"></video>'
               f'<div class="t"><b>{k}</b> · {html.escape(s["narrator"])}</div>'
               f'<div class="l">{html.escape(s.get("plan_mov", ""))}</div>'
               + (f'<div class="l" style="color:#B9770E">△ {html.escape(n)}</div>' if n else '<div class="l" style="color:#2E7D32">✅ 계획대로</div>') + '</div>')
body = f'''<h1>🎬 18화 영상 확인 — 휘게 (HappyWan)</h1>
<p class="soft">12/11 · 11컷 완성(720p, 4초×10 + 11번 6초) · 92크레딧, 잔액 1602 · 확정 그림을 시작 장면으로. 아래 영상은 확인용으로 작게 줄였고 소리는 없어요(내레이션은 조립 때).</p>
<section class="rule"><h2>골라 주실 것</h2>
<p><b>계획에 없던 인형이 생기거나 인물이 늘어나는 컷은 없어요.</b> 04 손님 2명, 09 날씬한 콩이 모두 그림 그대로예요.</p>
<ul><li>움직임이 약한 컷: <b>01·11</b>(카메라 조금만 다가감/멀어짐), <b>06</b>(원을 그리며 내려오지 않음). 조용한 장면이라 그대로 써도 어색하지 않다고 봐요.</li>
<li><b>07</b> 창가에 눈송이가 실내로 날리는 듯한 점 — 작아서 잘 안 보이지만 봐 주세요.</li></ul>
<p><b>이대로 내레이션·조립으로 넘어갈까요?</b> (다시 만들 컷이 있으면 번호만 알려 주세요. 4초 8크레딧)</p></section>
<section><h2>컷별 영상</h2><div class="row">{''.join(out)}</div></section>
</div></body></html>'''
open(dst + 'index.html', 'w', encoding='utf-8').write(head + body)
print('ok')
