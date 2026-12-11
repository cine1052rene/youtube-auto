#!/usr/bin/env bash
# 18화 「휘게」 그림·영상 문장 (12/11, 영상 모델 HappyWan). 사용: bash generate.sh img [키...]
set -u
cd "$(dirname "$0")"
export PATH="/c/Users/cine1/AppData/Roaming/npm:/c/Users/cine1/AppData/Local/Programs/Python/Python312:$PATH"
STAGE=${1:-img}
REF=../../ref/gomgom_master_s2c.png
LOG=gen.log
GOM="Gomgom, a small round cream-colored needle-felted wool bear made of smooth densely felted wool with a soft velvety matte surface and fine short fibers, small round ears with pale pink inner ears, bright round black bead eyes, a small dark brown nose, soft pink blush on the cheeks and a gentle warm smile, wearing a small matte yellow felt star badge on its chest and a tiny brown felt satchel bag across its body"
KONG="Kong, a tiny round yellow needle-felted baby chick of smooth velvety felt with pink blush cheeks, a small orange beak and one small green bean sprout with two round leaves on top of its head"
SIZE="Gomgom is a palm-sized needle-felted doll about three heads tall"
STYLE="richly detailed handmade miniature world filling the whole background with layered foreground, midground and background full of cute tiny handmade props, never a plain empty wall, white haze or empty backdrop, detailed scenery receding deep into the distance, a magical snowy winter evening with soft falling snow outside and glowing warm candlelight, fireplace and lamp light inside, bright cozy exposure with soft warm golden light on the characters, bright cheerful exposure, gentle depth of field that keeps the detailed background readable, cozy warm pastel palette with natural soft leafy greens and warm wood, handmade felt, knit, wood and ceramic textures, characters made of smooth densely felted wool with a soft velvety matte finish like a premium handmade plush, high quality 3D animated film render, cinematic composition, vertical 9:16, warm and cozy mood"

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
# 18화 조연 — 문장은 13·14·15·17화에서 그대로, 기준 그림은 이미 있는 그림(XREF)
TURTLE="Grandpa Turtle, a kind old felt turtle with olive green felt skin on its face, arms and legs (not cream, not a bear), a dark green felt shell on its back, a long soft white beard and a small woven straw conical hat, standing upright, slightly taller than Gomgom"
BUFFALO="Grandpa Buffalo, a kind old felt water buffalo with soft grey wool, long white droopy eyebrows, small curved horns and a tiny cloth bundle tied on its back, standing upright, a quarter head taller than Gomgom"
CRANE="Teacher Crane, a kind elegant needle-felted white crane with a small red felt crown patch, long thin neck, long beak, white feathers with black wing tips, long thin legs, a little taller than Gomgom"
POT="Raccoon Potter, a kind gentle needle-felted raccoon of smooth velvety grey felt with a dark eye mask, a striped bushy tail and a calm warm smile, wearing a brown felt apron, about as tall as Gomgom"
CUP="the small sky-blue ceramic teacup mended with shiny gold seams"
R_K=../../ep16/prod/img/10.png; R_T=../../ep13/prod/img/09.png; R_B=../../ep14/prod/img/06.png; R_C=../../ep15/prod/img/06.png; R_P=../../ep17/prod/img/04.png
declare -A XREF
NOREF[01]=1; NOREF[10]=1; NOREF[11]=1
IMG[01]="wide shot of a small cozy wooden cottage on a snowy hill in a felt forest at a snowy winter evening, every window glowing with warm golden light, thick snow on the roof and a curl of chimney smoke, snow-covered pine trees around, a tiny village with warm lights far away in the valley, gentle falling snow, no characters, no animals, no dolls at all"
CH[01]=""
IMG[02]="view from outside the cottage looking through a frosty wooden window with snow piled on the sill, inside a warm glowing cozy room with a fireplace, Gomgom seen softly through the glass, the warm light spilling onto the snow"
CH[02]="$GOM"
IMG[03]="cozy cottage living room at a snowy winter evening, Gomgom lighting a small candle on a low wooden table with a tiny felt match and spreading out a soft red and cream checkered blanket, tiny Kong sitting at the very top center of Gomgom's head, a crackling fireplace, knitted cushions, a window showing falling snow outside"
CH[03]="$GOM; $KONG"
IMG[04]="view from inside the cozy cottage toward the open wooden front door, snowy night outside, exactly four guests stepping inside with a little snow on their heads, each one appearing only once: one Grandpa Turtle and one Teacher Crane in front, one Grandpa Buffalo and one Raccoon Potter right behind them, no duplicate characters, Gomgom standing at the door welcoming them with open arms, tiny slim Kong sitting at the very top center of Gomgom's head exactly like the small egg-shaped chick in the reference picture, warm light from inside"
CH[04]="$GOM; $KONG; $TURTLE; $CRANE; $BUFFALO; $POT"; XREF[04]="$R_T $R_C $R_B $R_P $R_K"
IMG[05]="cozy cottage living room, the friends greeting each other standing in a gentle row, from left to right Grandpa Turtle, Teacher Crane, Gomgom in the middle, Grandpa Buffalo and Raccoon Potter, all smiling and waving, tiny Kong sitting at the very top center of Gomgom's head, fireplace glow, garlands of felt pine branches"
CH[05]="$GOM; $KONG; $TURTLE; $CRANE; $BUFFALO; $POT"; XREF[05]="$R_T $R_C $R_B $R_P"
IMG[06]="high angle shot looking down at a round knitted rug in front of a glowing fireplace, Gomgom, Grandpa Turtle, Teacher Crane, Grandpa Buffalo and Raccoon Potter all sitting together in a circle, a candle and a tray of cocoa cups in the middle, tiny Kong sitting at the very top center of Gomgom's head, warm cozy light"
CH[06]="$GOM; $KONG; $TURTLE; $CRANE; $BUFFALO; $POT"; XREF[06]="$R_T $R_C $R_B $R_P"
IMG[07]="close shot of Gomgom, Teacher Crane and Raccoon Potter sitting side by side sharing one big soft checkered blanket over their laps, a small candle flickering in the foreground, warm smiles, tiny Kong sitting at the very top center of Gomgom's head, the fireplace glowing softly behind"
CH[07]="$GOM; $KONG; $CRANE; $POT"; XREF[07]="$R_C $R_P"
IMG[08]="medium shot of Gomgom pouring warm cocoa from a small felt pot into $CUP and handing it to Grandpa Turtle sitting on the right, soft steam rising, a plate of cookies, tiny Kong sitting at the very top center of Gomgom's head, fireplace glow"
CH[08]="$GOM; $KONG; $TURTLE"; XREF[08]="$R_T"
IMG[09]="close shot of tiny slim Kong drowsy with half-closed eyes, nodding off while sitting on the soft checkered blanket on Gomgom's lap, Kong is exactly the same small slim egg-shaped yellow chick as in the reference picture, not chubby, not round, much smaller than Gomgom's head, only Gomgom's cream felt paws and lap visible around Kong for scale, the warm fireplace glow softly blurred behind"
CH[09]="$KONG"; XREF[09]="$R_K"
IMG[10]="view through a frosty cottage window of a quiet snowy felt forest at night: a small crooked old tree and a little paper boat on a frozen pond both gently covered with fresh snow, snow falling softly, a tiny village with warm lights far away, no characters, no animals, no dolls at all"
CH[10]=""
IMG[11]="wide shot of the same small cozy wooden cottage on a snowy hill in a felt forest at a snowy winter evening, every window glowing with warm golden light, snow on the roof and chimney smoke, snow-covered pine trees, a tiny village with warm lights far away, gentle falling snow, no characters, no animals, no dolls at all"
CH[11]=""
VTAIL="smooth gentle camera motion, bright airy pastel light, light cheerful colors"
NOCHARV="01 10 11"
declare -A MOV DUR
MOV[01]="the camera slowly moves in toward the glowing cottage across the snow, snowflakes falling gently, chimney smoke curling"; DUR[01]=4
MOV[02]="the camera keeps slowly moving closer to the frosty window toward the warm room inside, snowflakes drifting past the glass"; DUR[02]=4
MOV[03]="Gomgom lights the little candle and the flame flickers up, then Gomgom shakes out the checkered blanket and spreads it, Kong bounces on its head, the camera stays almost still at candle height"; DUR[03]=4
MOV[04]="the door swings open, a little snow and cold air drift in, the friends step inside one after another shaking snow off, Gomgom waves them in happily, the camera stays still facing the door"; DUR[04]=4
MOV[05]="the friends wave and bow to each other with warm smiles, the camera pans slowly from left to right across them one by one"; DUR[05]=4
MOV[06]="the fire flickers and everyone settles into the circle smiling, the camera slowly circles above them and gently lowers"; DUR[06]=4
MOV[07]="the candle flame flickers softly and the three friends snuggle under the blanket smiling, the camera glides slowly sideways past the candle"; DUR[07]=4
MOV[08]="Gomgom pours the cocoa and hands the gold-seamed cup to Grandpa Turtle on the right, steam curls up, the camera follows the cup to the right"; DUR[08]=4
MOV[09]="tiny Kong slowly nods off and its little head droops forward, then it settles into sleep, the camera stays almost still with a very slow push in"; DUR[09]=4
MOV[10]="snowflakes fall slowly and settle on the crooked tree and the little paper boat, the camera glides slowly sideways along the window"; DUR[10]=4
MOV[11]="the camera slowly pulls back away from the glowing cottage across the snowy hill, snowflakes falling, the windows glowing warmly"; DUR[11]=6

mkdir -p img
KEYS="01 02 03 04 05 06 07 08 09 10 11"
[ $# -ge 2 ] && KEYS="${*:2}"
for k in $KEYS; do
  f="img/$k.png"; [ -s "$f" ] && { log "건너뜀 $f"; continue; }
  log "그림 $k"
  P="${IMG[$k]}"; [ -n "${CH[$k]}" ] && P="$P, ${CH[$k]}, $SIZE"
  XR=(); for r in ${XREF[$k]:-}; do XR+=(--image-references "$r"); done
  if [ -n "${NOREF[$k]:-}" ]; then
    id=$(create_job seedream_v5_lite --prompt "$P, $STYLE" --aspect_ratio 9:16 --quality high) || true
  else
    id=$(create_job seedream_v5_lite --prompt "$P, $STYLE" --image-references "$REF" "${XR[@]}" --aspect_ratio 9:16 --quality high) || true
  fi
  if [ -n "$id" ] && fetch "$id" "$f"; then log "완료 $f"; else log "실패 그림 $k"; fi
done
log "끝($STAGE)"
