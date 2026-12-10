#!/usr/bin/env bash
# 17화 「킨츠기」 그림 생성 (12/8). 사용: bash generate.sh img [키...]
# 15화 generate.sh 구조·캐릭터 문장(매끈한 벨벳 펠트) 그대로, 배경은 아늑한 방·도자기 공방(14화 낮 STYLE 기반)
# 영상 단계는 그림 승인 후 추가
# 12/8 재생성 7장: 슬픈 컷은 GOMSAD(미소 문구 제거), 인물 없는 컷은 NOREF(기준 그림 없이), 화살 모양 구체화, 뒷모습 배지 위치 명시
set -u
cd "$(dirname "$0")"
export PATH="/c/Users/cine1/AppData/Roaming/npm:/c/Users/cine1/AppData/Local/Programs/Python/Python312:$PATH"
STAGE=${1:-img}
REF=../../ref/gomgom_master_s2c.png
LOG=gen.log
GOM="Gomgom, a small round cream-colored needle-felted wool bear made of smooth densely felted wool with a soft velvety matte surface and fine short fibers, small round ears with pale pink inner ears, bright round black bead eyes, a small dark brown nose, soft pink blush on the cheeks and a gentle warm smile, wearing a small matte yellow felt star badge on its chest and a tiny brown felt satchel bag across its body"
KONG="Kong, a tiny round yellow needle-felted baby chick of smooth velvety felt with pink blush cheeks, a small orange beak and one small green bean sprout with two round leaves on top of its head"
SIZE="Gomgom is a palm-sized needle-felted doll about three heads tall"
STYLE="richly detailed handmade miniature world filling the whole background with layered foreground, midground and background full of cute tiny handmade props, never a plain empty wall, white haze or empty backdrop, detailed scenery receding deep into the distance, warm golden afternoon sunlight streaming through windows, bright cheerful exposure, gentle depth of field that keeps the detailed background readable, cozy warm pastel palette with natural soft leafy greens and warm wood, handmade felt, knit, wood and ceramic textures, characters made of smooth densely felted wool with a soft velvety matte finish like a premium handmade plush, high quality 3D animated film render, cinematic composition, vertical 9:16, warm and cozy mood"

log() { echo "[$(date +%H:%M:%S)] $*" | tee -a "$LOG"; }
create_job() {
  local tries=0 out id
  while [ $tries -lt 10 ]; do
    out=$(higgsfield generate create "$@" --json </dev/null 2>&1)
    id=$(echo "$out" | python -c "import sys,json
try:
  d=json.loads(sys.stdin.read()); print(d[0] if isinstance(d,list) else '')
except Exception: print('')" 2>/dev/null)
    if [ -n "$id" ]; then echo "$id"; return 0; fi
    if echo "$out" | grep -qi "rate_limit\|concurrent"; then tries=$((tries+1)); sleep 30; continue; fi
    log "생성 오류: $(echo "$out" | tr -d '\n' | head -c 250)"; echo ""; return 1
  done
  echo ""; return 1
}
fetch() {
  local url
  url=$(higgsfield generate wait "$1" --json </dev/null 2>/dev/null | python -c "import sys,json;print(json.load(sys.stdin).get('result_url',''))" 2>/dev/null)
  [ -n "$url" ] && curl -s -o "$2" "$url" && [ -s "$2" ]
}

declare -A IMG CH
GOMSAD="${GOM/soft pink blush on the cheeks and a gentle warm smile/soft pink blush on the cheeks, sad droopy eyebrows, a small downturned frown and teary eyes, clearly not smiling}"
declare -A NOREF
POT="Raccoon Potter, a kind gentle needle-felted raccoon of smooth velvety grey felt with a dark eye mask, a striped bushy tail and a calm warm smile, wearing a brown felt apron, holding a tiny paintbrush, about as tall as Gomgom"
CUP="a small sky-blue ceramic teacup"
IMG[01]="medium shot of Gomgom standing by a cozy room window holding $CUP with a crack in both paws, looking down at it with a sad droopy face, tiny Kong sitting at the very top center of Gomgom's head, a knitted curtain, potted plants on the windowsill, a little felt town and green hills visible far outside the window"
CH[01]="$GOM; $KONG"
IMG[02]="close-up from just behind and above Gomgom's shoulder looking down: Gomgom's head is bowed and visible at the side of the frame with its round ear and soft pink cheek, its two paws hold $CUP with a jagged lightning-shaped crack in the center of the frame, a sad quiet moment, soft window light on the glaze, the cozy room softly blurred behind"
CH[02]="$GOMSAD"
IMG[03]="shot of a wooden table by the window with $CUP with a crack sitting on it, Gomgom sitting at the table with its chin resting on its paws staring at the cup, tiny Kong standing on the tabletop next to the cup also staring at it with its head tilted, a little vase of felt flowers, the window and a far view of hills behind"
CH[03]="$GOM; $KONG"
IMG[04]="cozy pottery workshop with shelves of handmade bowls and a potter's wheel, Raccoon Potter opening the lid of a small jar full of shimmering gold powder that glows softly, Gomgom standing beside it holding $CUP with a crack and watching with wide eyes, tiny Kong sitting at the very top center of Gomgom's head, sunlight through the workshop windows"
CH[04]="$GOM; $KONG; $POT"
IMG[05]="extreme close-up of a tiny paintbrush tip tracing gold along the crack line of $CUP, the crack turning into a shiny gold line, a little jar of gold powder beside it on a wooden workbench, warm sunlight, the workshop blurred behind"
CH[05]=""
IMG[06]="pottery workshop shelves filled with many handmade bowls and cups each mended with shiny gold seams, warm sunbeams slanting through a window with sparkling dust in the light, wooden beams, plants, a doorway showing a garden outside, no characters"
CH[06]=""
IMG[07]="close-up of a handmade ceramic bowl mended with glowing gold seams sitting on a sunny windowsill, a ray of sunlight making the gold lines sparkle, a felt garden and distant hills softly visible through the window"
CH[07]=""
IMG[08]="empty quiet Japanese style garden behind a pottery workshop with no animals and no characters at all: mossy stones, an old chipped ceramic bowl resting among the moss, a few fallen autumn maple leaves, a small bamboo fence, maple trees and soft distant mountains far away, warm calm golden light, peaceful and still"
CH[08]=""
IMG[09]="low angle shot of Gomgom happily holding up the mended $CUP in both paws, a shiny gold line winding across the cup like a river, Gomgom's eyes sparkling with a big bright smile, tiny Kong sitting at the very top center of Gomgom's head, Raccoon Potter standing beside smiling warmly, the sunny pottery workshop behind"
CH[09]="$GOM; $KONG; $POT"
IMG[10]="cozy room by the window, Gomgom sitting at the wooden table sipping cocoa from the mended $CUP with a shiny gold seam, soft steam rising, rosy cheeks, tiny Kong standing on the tabletop peering closely at the gold line on the cup, knitted curtains, plants, hills outside the window"
CH[10]="$GOM; $KONG"
IMG[11]="the mended $CUP with a shiny gold seam sitting alone on a wooden windowsill table at golden sunset, warm orange sunset light glowing on the gold line, through the window a far felt village with tiny warm lights and rolling hills under an orange and pink sky, no characters"
CH[11]=""
NOREF[08]=1

# 12/8 영상 문장(씨댄스 2.5, 생성은 C:/tmp/vid1617.py)
VTAIL="smooth gentle camera motion, bright airy pastel light, light cheerful colors"
declare -A MOV DUR
MOV[01]="Gomgom looks down at the cracked teacup and lets out a small sigh, its shoulders droop, Kong on its head peeks down at the cup, the camera slowly pushes in"
DUR[01]=4
MOV[02]="Gomgom slowly turns the cracked teacup in its paws and looks down at the crack sadly, its ear droops a little, the camera stays close over its shoulder with a very slow push in"
DUR[02]=4
MOV[03]="Gomgom blinks slowly while resting its chin on its paws, Kong tilts its head left and right looking at the cup, the camera stays still with only a very slight drift"
DUR[03]=4
MOV[04]="Raccoon Potter lifts the lid of the gold powder jar and a soft golden sparkle glows out, Gomgom's eyes go wide and round, Kong leans forward, the camera slides sideways past the workbench"
DUR[04]=4
MOV[05]="the tiny brush slowly paints gold along the crack line of the cup, the gold line spreads and gleams, the camera follows the brush tip closely"
DUR[05]=4
MOV[06]="golden dust motes sparkle and drift slowly in the warm sunbeams, the gold seams on the bowls glint, the camera rises slowly up along the shelves"
DUR[06]=4
MOV[07]="a ray of sunlight slides across the bowl and the gold seams sparkle one after another, the camera stays almost still with a very slow push in"
DUR[07]=4
MOV[08]="a few maple leaves drift slowly down onto the mossy stones and into the chipped bowl, the camera glides slowly sideways through the quiet garden"
DUR[08]=4
MOV[09]="Gomgom lifts the mended cup up with both paws, its eyes sparkle and it breaks into a big happy smile, Raccoon Potter nods warmly, Kong bounces on Gomgom's head, the camera looks up from below and slowly rises"
DUR[09]=4
MOV[10]="soft steam curls up from the cocoa, Gomgom takes a small sip and its cheeks blush rosy, Kong peers closely at the gold line on the cup, the camera slowly slides sideways"
DUR[10]=4
MOV[11]="the warm sunset light slowly brightens and the gold seam on the teacup glimmers, a gentle breeze moves the curtain, the camera slowly pulls back from the cup revealing the window and the sunset village"
DUR[11]=6

# 12/9: 인물 없는 컷은 영상 문장에 SIZE를 넣지 않음(맨몸 인형 원인) — vid1617c.py가 읽음
NOCHARV="05 06 07 08 11"
mkdir -p img
KEYS="01 02 03 04 05 06 07 08 09 10 11"
[ $# -ge 2 ] && KEYS="${*:2}"
for k in $KEYS; do
  f="img/$k.png"; [ -s "$f" ] && { log "건너뜀 $f"; continue; }
  log "그림 $k"
  P="${IMG[$k]}"; [ -n "${CH[$k]}" ] && P="$P, ${CH[$k]}, $SIZE"
  if [ -n "${NOREF[$k]:-}" ]; then
    id=$(create_job seedream_v5_lite --prompt "$P, $STYLE" --aspect_ratio 9:16 --quality high) || true
  else
    id=$(create_job seedream_v5_lite --prompt "$P, $STYLE" --image-references "$REF" --aspect_ratio 9:16 --quality high) || true
  fi
  if [ -n "$id" ] && fetch "$id" "$f"; then log "완료 $f"; else log "실패 그림 $k"; fi
done
log "끝($STAGE)"
