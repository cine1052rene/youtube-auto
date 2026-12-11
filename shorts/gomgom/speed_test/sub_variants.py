"""자막 박스 진하기 비교 (12/11) — 18화 02·03·07·08 프레임에 자막 3가지 방식"""
import json, sys
from PIL import Image, ImageDraw, ImageFont, ImageFilter
G = 'C:/project/youtube/shorts/gomgom/'
font = ImageFont.truetype(G + 'fonts/GowunDodum-Regular.ttf', 66)
W, H = 1080, 1920; SUBY, SUBW = 1320, 740
nar = {s['id']: s['narrator'] for s in json.load(open(G + 'ep18/lines.json', encoding='utf-8'))['shots']}
def wrap(t):
    out, cur = [], ''
    for w in t.split(' '):
        n = (cur + ' ' + w).strip()
        if font.getlength(n) > SUBW and cur: out.append(cur); cur = w
        else: cur = n
    return out + [cur]
def sub(text, alpha, stroke, shadow):
    img = Image.new('RGBA', (W, H), (0, 0, 0, 0)); d = ImageDraw.Draw(img)
    lines = wrap(text); lh = 94; total = lh * len(lines); y0 = SUBY - total // 2
    maxw = max(font.getlength(l) for l in lines)
    if alpha: d.rounded_rectangle([W/2-maxw/2-46, y0-24, W/2+maxw/2+46, y0+total+16], radius=44, fill=(58, 40, 28, alpha))
    if shadow:
        sh = Image.new('RGBA', (W, H), (0, 0, 0, 0)); sd = ImageDraw.Draw(sh)
        for i, l in enumerate(lines):
            sd.text((W/2-font.getlength(l)/2, y0+i*lh+4), l, font=font, fill=(40, 26, 16, 170), stroke_width=stroke+6, stroke_fill=(40, 26, 16, 170))
        img = Image.alpha_composite(sh.filter(ImageFilter.GaussianBlur(10)), img); d = ImageDraw.Draw(img)
    for i, l in enumerate(lines):
        d.text((W/2-font.getlength(l)/2, y0+i*lh), l, font=font, fill=(255, 250, 240, 255), stroke_width=stroke, stroke_fill=(72, 50, 34, 255))
    return img
V = {'A': (110, 5, False), 'B': (55, 6, False), 'C': (0, 6, True)}
dst = G + 'review_site/public/sub1211/'
for k in ('02', '03', '07', '08'):
    base = Image.open(f'C:/tmp/pv18/f{k}.png').convert('RGBA')
    for v, p in V.items():
        Image.alpha_composite(base, sub(nar[k], *p)).convert('RGB').resize((540, 960)).save(f'{dst}{k}_{v}.jpg', quality=86)
print('ok')
