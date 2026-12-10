#!/usr/bin/env bash
# 16화 「두 번째 화살」 그림 생성 (12/8). 사용: bash generate.sh img [키...]
# 15화 generate.sh 구조·캐릭터 문장(매끈한 벨벳 펠트) 그대로, 배경은 낮 봄 꽃길(14화 낮 STYLE 기반)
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
ARROWS="soft squishy plush felt arrows like stuffed toys, thick and rounded with completely round blunt soft tips and no sharp points, little felt feather fletching"
YEL="a soft plush yellow felt toy arrow that clearly looks like an arrow: a long straight thin yellow felt stick shaft, a small soft round felt ball tip at the front end instead of a sharp point, and three small yellow felt feather fins at the back end"
GRY="a soft plush grey felt toy arrow that clearly looks like an arrow: a long straight thin grey felt stick shaft, a small soft round felt ball tip at the front end instead of a sharp point, and three small grey felt feather fins at the back end"
SIZE="Gomgom is a palm-sized needle-felted doll about three heads tall"
STYLE="richly detailed handmade miniature world filling the whole background with layered foreground, midground and background full of cute tiny handmade props, never a plain empty wall, white haze or empty backdrop, detailed scenery receding deep into the distance, a bright spring day with soft warm golden daylight, bright cheerful exposure, gentle depth of field that keeps the detailed background readable, cozy warm pastel palette with natural soft leafy greens and colorful felt spring flowers, handmade felt, knit, wood and ceramic textures, characters made of smooth densely felted wool with a soft velvety matte finish like a premium handmade plush, high quality 3D animated film render, cinematic composition, vertical 9:16, warm and cozy mood"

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
NOREF[07]=1
NOREF[05]=1
IMG[01]="medium close shot of Gomgom sitting in the grass beside a flower path, hugging its knees with both arms, a teary pouting sad face with trembling lips, tiny Kong sitting at the very top center of Gomgom's head looking down worriedly, colorful felt spring flowers, a winding flower path, rolling green hills and a tiny village far behind"
CH[01]="$GOM; $KONG"
IMG[02]="side view at low ground level of Gomgom on a spring flower path tripping over a small round pebble, its foot caught, its body tipping forward off balance with both arms flung out and a surprised face, tiny Kong flapping its little wings just above Gomgom's head in surprise, felt flowers along both sides of the path, green hills and blue sky behind"
CH[02]="$GOM; $KONG"
IMG[03]="close-up of Gomgom's felt knee as it sits in the grass, a tiny red scrape mark on the cream felt knee, Gomgom's two paws cupped gently around the knee, Gomgom's face partly visible blowing softly on it, felt daisies and clover around, the flower path blurred softly behind"
CH[03]="$GOM"
IMG[04]="low angle shot of Gomgom sitting in the grass with its head hanging down low, chin toward its chest, shoulders slumped and drooping, looking sad and gloomy, a small grey felt rain cloud floating directly above the top of its head dripping a few tiny raindrops onto it, tiny Kong sitting on top of a small round tree stump next to Gomgom looking at it worriedly, the sunny spring flower field, path and hills all around"
CH[04]="$GOMSAD; $KONG"
IMG[05]="a large open handmade felt picture book lying on the soft grass of a sunny felt flower meadow, on the left page a stitched felt illustration of $YEL, on the right page a stitched felt illustration of $GRY, both arrows drawn pointing to the right, the pages have no text and no letters at all, flowers around the book, the winding path, rolling green hills and a tiny village far behind, no characters at all"
CH[05]=""
IMG[06]="low shot at grass level from the side of Gomgom sitting on the grass of the sunny flower meadow with both legs stretched out flat in front of it, looking down sadly at the tiny red scrape on its knee, teary eyes, droopy eyebrows and a small frown, not smiling, $YEL in mid flight in the air on the left side of the frame flying down toward an empty patch of grass a little in front of the scraped knee, its round ball tip at the front pointing down and its feather fins at the back, clear sky with no clouds at all above Gomgom, felt flowers and the path softly blurred behind"
CH[06]="$GOMSAD"
IMG[07]="the same low ground level shot of the same patch of soft green grass in the felt flower meadow, $YEL already stuck at a slant in the grass with its ball tip in the ground and its feather fins up, $GRY in mid flight just above the grass on the left side of the frame flying down toward the exact same spot right next to the yellow arrow, a few felt petals in the air, flowers and the winding path in the distance, no characters at all"
CH[07]=""
IMG[08]="wide shot of Gomgom sitting in the flower meadow holding $GRY, a big puffy grey felt rain cloud swelling directly above its head dropping tiny felt raindrops only on Gomgom, Gomgom looking down sadly, while everywhere else is bright sunny spring with flowers, tiny Kong sitting at the very top center of Gomgom's head"
CH[08]="$GOMSAD; $KONG"
IMG[09]="close shot at Kong's height: $GRY lying across the flat top of a small round tree stump, tiny Kong standing on the stump beside the arrow and pecking the middle of the arrow shaft with its little beak so the shaft snaps and bends in half, Gomgom sitting beside the stump watching with wide surprised eyes and an open mouth, sunbeams breaking through clouds, flowers all around"
CH[09]="$GOM; $KONG"
IMG[10]="slightly high angle shot of Gomgom sitting in the grass with a small pink felt heart-shaped bandage on its knee, beaming a big bright happy smile, tiny Kong sitting at the very top center of Gomgom's head smiling, sunny flower meadow and path around"
CH[10]="$GOM; $KONG"
IMG[11]="wide shot from directly behind of Gomgom walking away along a bright sunny spring flower path, only Gomgom's plain cream back visible with a short round tail, the yellow star badge is on its front chest so it cannot be seen from behind, nothing on its back except the thin satchel strap, its face not visible, tiny Kong sitting at the very top center of Gomgom's head, felt petals drifting in the air, the path winding over rolling green hills toward a tiny village far away, clear blue sky"
CH[11]="$GOM; $KONG"

# 12/8 영상 문장(씨댄스 2.5, 생성은 C:/tmp/vid1617.py)
VTAIL="smooth gentle camera motion, bright airy pastel light, light cheerful colors"
declare -A MOV DUR
MOV[01]="Gomgom's shoulders shake gently as it sniffles, its lips pout and tremble, Kong on its head peeks down worriedly, the camera slowly pushes in toward Gomgom from the front"
DUR[01]=4
MOV[02]="Gomgom trips on the pebble and wobbles forward, flailing its arms, then tumbles softly onto the path, Kong flaps its tiny wings and flutters up above its head, the camera stays low at the side and tracks the fall"
DUR[02]=4
MOV[03]="Gomgom gently blows on its scraped knee with puffed cheeks and flinches a little, its paws cupping the knee, the camera stays almost still with a very slow push in"
DUR[03]=4
MOV[04]="the little grey rain cloud puffs up and swells above Gomgom's head while its shoulders sink lower and its ears droop, a few tiny raindrops fall, Kong on the stump leans toward it, the camera slowly rises from low to a slightly higher angle"
DUR[04]=4
MOV[05]="the camera slowly pushes in toward the open felt picture book, a soft breeze gently lifts the corner of a page, a few felt petals drift past"
DUR[05]=4
MOV[06]="the yellow felt arrow flies in from the left and lands softly in the grass a little in front of Gomgom's scraped knee, sticking at a slant, a few felt petals pop up, Gomgom flinches and looks at it sadly, the camera stays still at grass level"
DUR[06]=4
MOV[07]="Gomgom keeps looking down sadly at its scraped knee and the yellow arrow, then a small grey felt rain cloud slowly gathers above Gomgom's head for the first time, the cloud swirls and squeezes itself into a grey felt arrow with a round ball tip and feather fins, the grey arrow drops straight down and lands right beside the yellow arrow in the very same spot, Gomgom's shoulders droop, the camera slowly rises a little to show the cloud and then follows the grey arrow down"
DUR[07]=4
MOV[08]="the grey rain cloud above Gomgom grows bigger and darker, tiny raindrops patter down on Gomgom only, Gomgom hunches sadly holding the arrow, the camera slowly pulls back to a wide shot showing the sunny meadow all around"
DUR[08]=4
MOV[09]="Kong pecks the grey arrow and it snaps softly in half, Gomgom's eyes widen in surprise, the clouds part and warm sunbeams pour down, the camera stays at Kong's height and pushes in slightly"
DUR[09]=4
MOV[10]="Gomgom presses the pink heart bandage on its knee with two little taps and breaks into a big happy smile, Kong on its head bounces happily, the camera looks down from slightly above and slowly circles"
DUR[10]=4
MOV[11]="Gomgom walks slowly away along the sunny flower path with Kong on its head, felt petals drift through the air, the camera slowly pulls back and rises behind them, keeping them small in the wide bright landscape"
DUR[11]=6

# 12/10 화살 재구성: 05 그림책·06 노란 화살이 곰곰이 무릎 옆에·07은 06 영상 끝 장면을 시작 그림으로(먹구름이 회색 화살이 되어 같은 자리에)
# 12/9: 인물 없는 컷은 영상 문장에 SIZE를 넣지 않음(맨몸 인형 원인) — vid1617c.py가 읽음
NOCHARV="05"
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
