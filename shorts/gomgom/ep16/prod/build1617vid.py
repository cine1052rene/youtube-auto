import json, html
base = 'C:/project/youtube/shorts/gomgom/'
head = open(base + 'review_site/public/ep14img/index.html', encoding='utf-8').read()
head = head[:head.index('<h1>')].replace('14화 그림 확인', '16·17화 영상 확인')

notes = {
 ('16', '05'): '⚠ 2.5초쯤부터 오른쪽 언덕에 계획에 없는 맨몸 인형이 걸어 나옴(앞 2.4초는 깨끗)',
 ('16', '06'): '화살이 거의 움직이지 않음(꽃잎만 조금)',
 ('17', '02'): '찻잔 돌리기가 아주 작게만 움직임',
 ('17', '05'): '단지의 영어 "GOLD" 글자는 그림 그대로 남음',
 ('17', '06'): '선반 위에 작은 흰 인형이 보임(작아서 눈에 잘 안 띔)',
 ('17', '08'): '⚠ 2초쯤부터 인물 없는 정원에 흰 인형이 나타나 앉아 있음(앞 1.9초는 깨끗)',
 ('17', '10'): '⚠ 2초쯤부터 옆에서 콩이가 곰곰이 머리만큼 크게 들어옴(콩이 크기가 안 맞음)',
 ('17', '11'): '⚠ 3.5초쯤부터 창틀에 작은 분홍 인형이 나타남(앞 3.4초는 깨끗)',
}

def cards(ep):
    d = json.load(open(f'{base}ep{ep}/lines.json', encoding='utf-8'))
    out = []
    for s in d['shots']:
        k = s['id']; n = notes.get((ep, k))
        cls = 'c bad' if n and n.startswith('⚠') else 'c now'
        out.append(f'<div class="{cls}"><video controls muted playsinline preload="metadata" src="{ep}_{k}.mp4"></video>'
                   f'<div class="t"><b>{k}</b> · {html.escape(s["narrator"])}</div>'
                   f'<div class="l">{html.escape(s["plan_mov"])}</div>'
                   + (f'<div class="l" style="color:#C0392B">{html.escape(n)}</div>' if n else '<div class="l" style="color:#2E7D32">계획대로</div>') + '</div>')
    return d['title'], ''.join(out)

t16, c16 = cards('16'); t17, c17 = cards('17')
body = f'''<h1>🎬 16·17화 영상 확인 (씨댄스 2.5)</h1>
<p class="soft">12/8~12/9 · 22컷 모두 완성(644크레딧, 잔액 약 1968) · 720p 고화질, 그림을 시작 장면으로. 아래 영상은 확인용으로 작게 줄인 것이고 소리는 없어요(내레이션은 조립 때 넣어요).</p>
<section class="rule"><h2>골라 주실 것</h2>
<p><b>계획에 없는 인형·콩이가 중간에 나타나는 컷이 4개예요.</b> 컷마다 둘 중 하나를 골라 주세요.</p>
<ul><li><b>16-05</b> 하늘의 두 화살 — 2.5초쯤부터 맨몸 인형이 걸어 나옴</li>
<li><b>17-08</b> 고요한 정원 — 2초쯤부터 흰 인형이 나타남</li>
<li><b>17-10</b> 코코아 마시는 곰곰이 — 2초쯤부터 콩이가 곰곰이 머리만큼 크게 들어옴</li>
<li><b>17-11</b> 노을 창가 찻잔 — 3.5초쯤부터 창틀에 작은 인형이 나타남</li></ul>
<p>① <b>앞부분만 쓰기(0크레딧)</b> — 인형이 나오기 전까지만 잘라 써요. 대신 그 컷이 짧아져서 내레이션 길이에 따라 살짝 느리게 늘리거나 다음 컷이 일찍 시작돼요.<br>
② <b>다시 만들기</b> — 16-05·17-08·17-10은 28크레딧씩, 17-11은 42크레딧(4컷 모두면 126크레딧). 다시 만들 땐 "다른 캐릭터·인형 없음"을 움직임 문장에 넣고, 17-10은 콩이를 처음부터 작게 탁자 위에 두는 지시를 넣어요.</p>
<p><b>제 추천:</b> 16-05·17-08·17-11은 ① 앞부분만(배경 컷이라 짧아도 자연스러움), 17-10은 ② 다시 만들기(콩이 크기가 눈에 띄어요) → 28크레딧.</p>
<img src="stray.jpg" style="max-width:100%;width:720px;border-radius:8px"><p class="soft">위에서부터 16-05 · 17-08 · 17-10 · 17-11, 0.5초 간격 장면</p></section>
<section><h2>16화 — {html.escape(t16)}</h2><div class="row">{c16}</div></section>
<section><h2>17화 — {html.escape(t17)}</h2><div class="row">{c17}</div></section>
</div></body></html>'''
open(base + 'review_site/public/ep1617vid/index.html', 'w', encoding='utf-8').write(head + body)
idx = base + 'review_site/public/index.html'
s = open(idx, encoding='utf-8').read()
if 'ep1617vid/' not in s:
    i = s.index('<a href="ep1617img/">')
    s = s[:i] + '<a href="ep1617vid/">🎬 16·17화 영상 확인 — 씨댄스 2.5 22컷<small>644cr · 인형 끼어든 4컷 고르기 · 12/9</small></a>\n' + s[i:]
    open(idx, 'w', encoding='utf-8').write(s)
print('ok')
