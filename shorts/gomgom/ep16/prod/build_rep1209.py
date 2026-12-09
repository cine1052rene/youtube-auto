base = 'C:/project/youtube/shorts/gomgom/'
head = open(base + 'review_site/public/ep14img/index.html', encoding='utf-8').read()
head = head[:head.index('<h1>')].replace('14화 그림 확인', '16·17화 영상 점검 보고서')

def v(src, cap, bad=True):
    return (f'<div class="c {"bad" if bad else "now"}"><video controls muted playsinline preload="metadata" src="{src}"></video>'
            f'<div class="t">{cap}</div></div>')

body = '''<h1>📋 16·17화 영상 점검 보고서 (12/9)</h1>
<p class="soft">사용자 검수 의견(16-05 화살 방향·16화 카메라·17-02 머리 사라짐·17화 맨몸 인형)에 대한 원인 분석과 다시 만드는 계획이에요. 아직 크레딧은 쓰지 않았어요.</p>

<section class="rule"><h2>골라 주실 것</h2>
<p><b>1. 아래 "다시 만들 목록"(약 187크레딧)으로 진행할까요?</b> 16화 05·06·07 새 구성 + 17화 02·08·11.</p>
<p><b>2. 16화 화살 장면 새 구성(05→06→07)이 괜찮을까요?</b> — 05 두 화살이 같은 방향으로 날아옴 → 06 노란 화살이 땅에 꽂힘 → 07 회색 화살이 <b>같은 자리</b>에 한 번 더 꽂힘. 원래 07(곰곰이가 회색 화살을 들고 시무룩)은 08(먹구름 아래 회색 화살을 든 곰곰이)과 겹쳐서 빼요.</p>
<p><b>3. 17-10</b>(콩이가 곰곰이 머리만큼 크게 들어옴)은 말씀이 없어서 보류로 뒀어요. 같이 다시 만들까요?(+28크레딧)</p>
<p><b>4. 17-06</b>은 말씀대로 보류예요(선반 위 작은 흰 인형 — 같은 원인).</p></section>

<section class="rule"><h2>① 17화 맨몸 인형이 나온 원인 — 제 프롬프트 실수</h2>
<p>힉스필드에 실제로 보낸 영상 문장을 꺼내 확인했어요. 모든 컷의 문장 끝에 아래 두 문장을 <b>똑같이</b> 붙였어요.</p>
<ul><li><b>"Gomgom is a palm-sized needle-felted doll about three heads tall"</b> (곰곰이는 손바닥만 한 3등신 펠트 인형) — 곰곰이 크기를 맞추려고 넣은 문장</li>
<li><b>"smooth gentle camera motion with a clear change of viewpoint"</b> (시점이 분명히 바뀌는 카메라 움직임) — 15화에서 쓰던 공통 꼬리 문장</li></ul>
<p><b>그런데 인물이 없는 컷</b>(16-05 하늘의 화살, 17-06 선반, 17-07 창가 그릇, 17-08 정원, 17-11 노을 찻잔)에도 첫 문장이 들어갔어요. 그림에 곰곰이가 없으니 모델이 "펠트 인형"을 화면 어딘가에 <b>새로 만들어 넣었고</b>, 곰곰이의 생김새(배지·가방·분홍 귀)는 설명하지 않았으니 <b>민무늬 맨몸 인형</b>이 된 거예요. 그래서 인물 없는 컷에만 정확히 나타났어요.</p>
<p class="soft">15화는 11컷 모두 인물이 있는 컷이라 이 문제가 드러나지 않았어요. 실제로 보낸 17-08 문장: "a few maple leaves drift slowly down onto the mossy stones…, the camera glides slowly sideways through the quiet garden, <b>Gomgom is a palm-sized needle-felted doll about three heads tall</b>, smooth gentle camera motion with a clear change of viewpoint…"</p>
<p><b>고칠 방법:</b> 크기 문장은 곰곰이가 나오는 컷에만 넣고, 인물 없는 컷엔 "no characters, no dolls, no figures appear"를 넣어요. 콩이가 나오는 컷엔 콩이 크기("tiny, much smaller than Gomgom's head")도 넣어요(17-10 원인).</p>
<img src="stray.jpg" style="max-width:100%;width:720px;border-radius:8px"><p class="soft">위에서부터 16-05 · 17-08 · 17-10 · 17-11 (0.5초 간격)</p></section>

<section class="rule"><h2>② 16화 카메라를 이야기 흐름으로 계산하지 않은 문제</h2>
<p>말씀이 맞아요. 컷마다 카메라를 따로 정했고, 공통 꼬리 문장 "시점이 분명히 바뀌는 카메라"가 모든 컷에 붙어서 <b>내용과 상관없이 카메라를 움직이게</b> 했어요. 16-05는 그 결과 카메라만 옆으로 흐르고 화살은 허공에 멈춰 있어요. 게다가 그림 단계에서 화살 방향을 정하지 않아 <b>노란 화살은 오른쪽, 회색 화살은 왼쪽</b>을 보고 있어요.</p>
<img src="e16_05.jpg" style="max-width:100%;width:720px;border-radius:8px"><p class="soft">16-05 — 두 화살 방향이 반대, 카메라만 옆으로 이동, 뒤에 맨몸 인형</p>
<p><b>새 카메라 원칙(16화):</b> 화면 방향을 하나로 정해요 — 곰곰이가 걷는 방향과 화살이 날아가는 방향 모두 <b>왼쪽 → 오른쪽</b>. 카메라는 "움직이는 대상을 따라가거나, 감정을 보여줄 땐 멈춤/천천히 다가감"만 써요. 공통 꼬리 문장의 "시점이 분명히 바뀌는"은 빼요.</p>
<table style="border-collapse:collapse;font-size:13px;width:100%"><tr style="background:#F3E9D9"><th>컷</th><th>내레이션</th><th>카메라 (새 계획)</th><th>처리</th></tr>
<tr><td>01~04</td><td>넘어짐·아픔·먹구름</td><td>다가감 / 낮게 옆에서 따라감 / 거의 정지 / 천천히 올라감 — 지금 영상이 이 흐름에 맞음</td><td>그대로</td></tr>
<tr><td><b>05</b></td><td>두 개의 화살 이야기</td><td>넓은 하늘. 노란·회색 화살이 <b>같은 방향(왼→오)</b>으로 차례로 날아가고, 카메라는 화살을 따라 같은 방향으로 팬</td><td>그림+영상 새로</td></tr>
<tr><td><b>06</b></td><td>첫 번째 화살은 어쩔 수 없는 아픔</td><td>땅 높이 고정. 노란 화살이 왼쪽에서 날아와 곰곰이 무릎 옆 땅에 <b>톡 꽂히는 순간</b>(지금은 이미 꽂혀 있고 거의 안 움직임)</td><td>그림+영상 새로</td></tr>
<tr><td><b>07</b></td><td>두 번째 화살은 내가 쏘는 화살</td><td>같은 땅 높이·같은 구도. 회색 화살이 <b>같은 자리</b>(노란 화살 바로 옆)에 한 번 더 꽂힘 → 꽃잎이 더 크게 튐</td><td>그림+영상 새로</td></tr>
<tr><td>08~11</td><td>먹구름·꺾기·밴드·뒷모습</td><td>뒤로 빠짐 / 콩이 높이 / 위에서 내려다봄 / 뒤에서 멀어짐 — 흐름에 맞음</td><td>그대로</td></tr></table>
</section>

<section class="rule"><h2>③ 17-02 곰곰이 머리가 사라진 원인 — 그림 지시 실수</h2>
<p>그림을 다시 그릴 때 "찻잔 클로즈업"을 맞추려고 <b>"no face visible, only the paws and the cup"(얼굴 안 보이게, 손과 찻잔만)</b>이라고 넣었어요. 그런데 몸통·배지·가방은 화면에 남아서 <b>머리 없는 곰</b>처럼 보이게 됐어요. 영상이 아니라 그림 단계부터 잘못이에요.</p>
<img src="e17_02.jpg" style="max-width:100%;width:480px;border-radius:8px"><p class="soft">왼쪽: 그림 · 오른쪽: 영상</p>
<p><b>고칠 방법:</b> 곰곰이 어깨 너머에서 내려다보는 클로즈업 — 고개 숙인 곰곰이의 귀·볼 일부가 보이고 두 손 위 금 간 찻잔이 화면 중심. 슬픈 얼굴(GOMSAD) 사용.</p></section>

<section class="rule"><h2>다시 만들 목록과 크레딧</h2>
<table style="border-collapse:collapse;font-size:13px;width:100%"><tr style="background:#F3E9D9"><th>컷</th><th>할 일</th><th>크레딧</th></tr>
<tr><td>16-05</td><td>그림(화살 같은 방향) + 영상 4초</td><td>1 + 28</td></tr>
<tr><td>16-06</td><td>그림(꽂히기 직전) + 영상 4초</td><td>1 + 28</td></tr>
<tr><td>16-07</td><td>그림(같은 자리 두 번째 화살) + 영상 4초</td><td>1 + 28</td></tr>
<tr><td>17-02</td><td>그림(어깨 너머 클로즈업) + 영상 4초</td><td>1 + 28</td></tr>
<tr><td>17-08</td><td>영상만 4초 (그림 그대로, 인형 없음 지시)</td><td>28</td></tr>
<tr><td>17-11</td><td>영상만 6초 (그림 그대로, 인형 없음 지시)</td><td>42</td></tr>
<tr style="font-weight:bold"><td colspan="2">합계 (잔액 1968)</td><td>187</td></tr>
<tr><td>17-10 (선택)</td><td>영상만, 콩이 크기 지시</td><td>+28</td></tr></table>
<p class="soft">그림은 먼저 보여드리고 승인받은 뒤 영상으로 넘어가요.</p></section>

<section><h2>지금 영상 (참고)</h2><div class="row">''' + ''.join([
    v('16_05.mp4', '<b>16-05</b> 화살 반대 방향·인형'), v('16_06.mp4', '<b>16-06</b> 이미 꽂혀 거의 정지'),
    v('16_07.mp4', '<b>16-07</b> 새 구성에서 빠짐'), v('17_02.mp4', '<b>17-02</b> 머리 없음'),
    v('17_08.mp4', '<b>17-08</b> 흰 인형'), v('17_10.mp4', '<b>17-10</b> 콩이 거대(선택)'),
    v('17_11.mp4', '<b>17-11</b> 창틀 인형'), v('17_06.mp4', '<b>17-06</b> 보류')]) + '''</div></section>
</div></body></html>'''
open(base + 'review_site/public/rep1209/index.html', 'w', encoding='utf-8').write(head + body)
idx = base + 'review_site/public/index.html'
s = open(idx, encoding='utf-8').read()
if 'rep1209/' not in s:
    i = s.index('<a href="ep1617vid/">')
    s = s[:i] + '<a href="rep1209/">📋 16·17화 영상 점검 보고서 — 맨몸 인형 원인·16화 카메라<small>다시 만들 6컷 약 187cr · 허락 대기 · 12/9</small></a>\n' + s[i:]
    open(idx, 'w', encoding='utf-8').write(s)
print('ok')
