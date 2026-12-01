#!/usr/bin/env bash
# 에피소드 생성(그림→영상). 사용: bash generate.sh img|vid [키...]
# 15화(11/29): 펠트 질감 시험 — 잔털 문구 대신 매끈한 벨벳 펠트 문구. 밤 장면이라 등불·별빛으로 밝게
# 11/29 규칙 초기화: 공통 문장의 금지 문구 전부 삭제. 남긴 것 = 캐릭터 생김새 + 14화 그림 톤(빈 배경 없이 채우기·밝게). 새 규칙은 만들면서 사용자와 정함
# (구) 10/6: 4화 05(부엉이 작음·빈 배경) / 6화 05·06·11(빈 배경) 07·11·12(콩이 큼) — 전부 새로 생성
# 사용: bash fix.sh img [키...]  (그림)   |  bash fix.sh vid [키...]  (영상, 그림 있는 컷만)
set -u
cd "$(dirname "$0")"
STAGE=${1:-img}
REF=../../ref/gomgom_master_s2c.png
LOG=fix.log
GOM="Gomgom, a small round cream-colored needle-felted wool bear made of smooth densely felted wool with a soft velvety matte surface and fine short fibers, small round ears with pale pink inner ears, bright round black bead eyes, a small dark brown nose, soft pink blush on the cheeks and a gentle warm smile, wearing a small matte yellow felt star badge on its chest and a tiny brown felt satchel bag across its body"
KONG="Kong, a tiny round yellow needle-felted baby chick of smooth velvety felt with pink blush cheeks, a small orange beak and one small green bean sprout with two round leaves on top of its head"
OWL="Grandpa Owl, a kind old round grey-brown felt owl with a cream chest, fluffy white eyebrows and small round spectacles, wearing a mustard knitted cardigan, Grandpa Owl is slightly taller than Gomgom, about a quarter head taller, never shorter than Gomgom and never twice as big"
FRIENDS="small felt animal friends such as a rabbit, a squirrel and a hedgehog, each about as tall as Gomgom"
SIZE="Gomgom is a palm-sized needle-felted doll about three heads tall"
STYLE="richly detailed handmade miniature world filling the whole background with layered foreground, midground and background full of cute tiny handmade props, never a plain empty wall, white haze or empty backdrop, detailed scenery receding deep into the distance, a magical bright starry evening lit by warm glowing paper lanterns and fairy lights, bright cozy exposure with soft warm golden light on the characters, gentle depth of field that keeps the detailed background readable, cozy warm pastel palette with natural soft greens, handmade felt, knit, wood and ceramic textures, characters made of smooth densely felted wool with a soft velvety matte finish like a premium handmade plush, high quality 3D animated film render, cinematic composition, vertical 9:16, warm and cozy mood"
VTAIL="smooth gentle camera motion with a clear change of viewpoint, bright airy pastel light, light cheerful colors"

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

declare -A IMG MOV CH DUR
IMG[01]="medium close shot of Gomgom on a grassy hilltop at a starry evening, an awkward embarrassed smile and one small felt sweat drop on its forehead, tiny Kong sitting at the very top center of Gomgom's head, picnic lanterns glowing on wooden poles, a checkered picnic blanket, the starry sky and distant village lights behind"
MOV[01]="Gomgom gives a stiff awkward smile and glances sideways, the little sweat drop slides down, Kong blinks, the camera slowly circles a little around Gomgom from the front to a three-quarter view"
CH[01]="$GOM; $KONG"; DUR[01]=4
IMG[02]="wide high angle shot of a checkered picnic blanket on a hilltop at a starry evening, the raccoon friend and the rabbit friend pointing up at the sky and looking at Gomgom with curious faces, Gomgom sitting with them, tiny Kong on top of Gomgom's head, a picnic basket, cups of cocoa, glowing paper lanterns, a big starry sky over rolling hills"
MOV[02]="the friends point up at the stars and turn to Gomgom expectantly, the camera slowly moves down from high above toward the blanket"
CH[02]="$GOM; $KONG; a felt raccoon friend and a felt rabbit friend, each about as tall as Gomgom"; DUR[02]=4
IMG[03]="medium shot of Gomgom sitting on the picnic blanket nodding as if it knows, one paw on its chin, eyes darting nervously to the side, tiny Kong on top of Gomgom's head, the friends' blurred shoulders in the foreground, lanterns and stars"
MOV[03]="Gomgom nods slowly with its paw on its chin while its eyes dart left and right, the camera slides slowly sideways past the friends' shoulders toward Gomgom"
CH[03]="$GOM; $KONG; a felt raccoon friend and a felt rabbit friend, each about as tall as Gomgom"; DUR[03]=4
IMG[04]="dramatic low angle close-up of Gomgom's face outdoors on the grassy picnic hilltop at a starry evening, the same hill and lanterns as the reference picture, its cheeks blushing deep pink with embarrassment, a shy wobbly smile, only one Kong in the picture: tiny Kong sitting at the very top center of Gomgom's head tilting its head curiously, behind Gomgom the open night sky full of bright twinkling stars, glowing paper lanterns on wooden poles and string lights, a corner of the red and white checkered picnic blanket, everything outdoors on the hill"
MOV[04]="Gomgom feels shy and embarrassed: it slowly raises both front paws and presses them against its pink cheeks, lowers its head and looks down at its feet, its ears droop a little and it wiggles shyly from side to side, tiny Kong on top of its head leans over to peek down at Gomgom's face and tilts its head, the camera does not orbit, it slowly pushes in straight toward Gomgom's face to show the shy reaction"
CH[04]="$GOM; $KONG"; DUR[04]=4
IMG[05]="low angle shot from the grass of Teacher Crane walking up the lantern path toward the picnic holding the small scroll, wildflowers and tall grass in the foreground, the starry sky, far up on the hilltop exactly three small figures standing side by side: Gomgom with one tiny yellow chick sitting on its head, the raccoon friend and the rabbit friend, nothing else standing beside them"
MOV[05]="the camera starts low in the grass behind the wildflowers and sweeps up and forward in a big rising arc past Teacher Crane, revealing the glowing lantern path and the friends waiting on the hilltop, Teacher Crane walks up the path with long gentle steps, its feet on the ground"
CH[05]="$GOM; $KONG; a felt raccoon friend and a felt rabbit friend, each about as tall as Gomgom; Teacher Crane, a kind elegant needle-felted white crane of smooth velvety felt with a small red felt crown patch on its head, soft white feathers with grey-black wing tips, long thin legs, holding a small rolled paper scroll tied with a red string, a little taller than Gomgom"; DUR[05]=4
IMG[06]="medium two-shot of Teacher Crane gently patting Gomgom's shoulder with its wing tip, Gomgom looking up at the crane, tiny Kong on top of Gomgom's head, warm smiles, lanterns and the picnic blanket around them, stars above"
MOV[06]="Teacher Crane gently pats Gomgom's shoulder with its wing tip and speaks kindly, Gomgom looks up and its shoulders relax, the camera orbits slowly around the two of them"
CH[06]="$GOM; $KONG; Teacher Crane, a kind elegant needle-felted white crane of smooth velvety felt with a small red felt crown patch on its head, soft white feathers with grey-black wing tips, long thin legs, holding a small rolled paper scroll tied with a red string, a little taller than Gomgom"; DUR[06]=4
IMG[07]="close shot of the small paper scroll being unrolled in Teacher Crane's wing tips, the blank cream paper glowing softly in starlight, tiny sparkles of starlight drifting above it, the night hill and lanterns softly blurred behind"
MOV[07]="Teacher Crane slowly unrolls the blank scroll and soft starlight shines onto the paper, tiny sparkles drift, the camera moves slowly up and over the scroll toward the starry sky"
CH[07]="Teacher Crane, a kind elegant needle-felted white crane of smooth velvety felt with a small red felt crown patch on its head, soft white feathers with grey-black wing tips, long thin legs, holding a small rolled paper scroll tied with a red string, a little taller than Gomgom"; DUR[07]=4
IMG[08]="medium shot of Gomgom standing on the picnic blanket raising one paw shyly and speaking to its friends with a brave small smile, tiny Kong on top of Gomgom's head, the raccoon and rabbit friends listening warmly, lanterns, cocoa cups, stars"
MOV[08]="Gomgom raises its paw shyly and speaks, the friends lean in and smile and nod, the camera moves slowly from behind the friends around to Gomgom's face"
CH[08]="$GOM; $KONG; a felt raccoon friend and a felt rabbit friend, each about as tall as Gomgom"; DUR[08]=6
IMG[09]="dramatic top-down overhead shot looking straight down at a red and white checkered picnic blanket on the grassy hilltop, Gomgom, the raccoon friend, the rabbit friend and Teacher Crane all lying on their backs side by side on the blanket with their heads close together, smiling and pointing up at the stars, Teacher Crane lying with its long neck stretched and wings softly open, only one Kong in the picture: tiny Kong flying just above them toward the camera pointing at a star with its little wing, glowing lanterns and fairy lights around the blanket, cocoa cups and a picnic basket"
MOV[09]="the camera rises straight up from just above them while turning in a slow wide spiral, revealing the whole glowing hilltop, the lanterns and the rolling hills, they point at the stars and trace them together, Kong flutters happily above them"
CH[09]="$GOM; $KONG; a felt raccoon friend and a felt rabbit friend, each about as tall as Gomgom; Teacher Crane, a kind elegant needle-felted white crane of smooth velvety felt with a small red felt crown patch on its head, soft white feathers with grey-black wing tips, long thin legs, holding a small rolled paper scroll tied with a red string, a little taller than Gomgom"; DUR[09]=4
IMG[10]="spectacular wide shot of the big starry night sky over the rolling hills, bright stars connected one by one by thin glowing golden lines into gentle constellations, a tiny picnic blanket with glowing lanterns on the hilltop below, a little village with warm windows far away"
MOV[10]="the camera pans slowly sideways from left to right across the starry night sky at the same height, following the stars as they connect one by one with thin glowing golden lines into constellations, the camera does not tilt up or down, the hills and village lights stay along the bottom of the frame"
CH[10]="tiny far away figures of Gomgom and friends on the hilltop"; DUR[10]=4
IMG[11]="wide view from behind of Gomgom, the raccoon friend, the rabbit friend and Teacher Crane sitting together on the grassy hilltop looking up, the sky above them completely filled with countless bright twinkling stars, a glowing milky way and a few shooting stars, Gomgom seen from directly behind, its back is plain smooth cream felt wool with only the thin brown satchel strap crossing it, the raccoon faces away from the camera toward the sky so only the plain grey back of its head, its round ears and its striped ringed tail are visible, the rabbit seen from behind with its long ears, Teacher Crane standing on the right, only one Kong in the picture sitting on top of Gomgom's head, glowing lanterns beside them on the grass"
MOV[11]="the camera moves slowly sideways from left to right behind them at the same height, gliding past their backs, a bright shooting star streaks across the milky way, the stars twinkle, they sit still side by side looking up, the camera does not rise or tilt up"
CH[11]="$GOM; $KONG; a felt raccoon friend and a felt rabbit friend, each about as tall as Gomgom; Teacher Crane, a kind elegant needle-felted white crane of smooth velvety felt with a small red felt crown patch on its head, soft white feathers with grey-black wing tips, long thin legs, holding a small rolled paper scroll tied with a red string, a little taller than Gomgom"; DUR[11]=6

mkdir -p img clips
KEYS="01 02 03 04 05 06 07 08 09 10 11"
[ $# -ge 2 ] && KEYS="${*:2}"
for k in $KEYS; do
  if [ "$STAGE" = img ]; then
    f="img/$k.png"; [ -s "$f" ] && { log "건너뜀 $f"; continue; }
    log "그림 $k"
    id=$(create_job seedream_v5_lite --prompt "${IMG[$k]}, ${CH[$k]}, $SIZE, $STYLE" --image-references "$REF" --aspect_ratio 9:16 --quality high) || true
    if [ -n "$id" ] && fetch "$id" "$f"; then log "완료 $f"; else log "실패 그림 $k"; fi
  else
    f="clips/$k.mp4"; [ -s "$f" ] && { log "건너뜀 $f"; continue; }
    [ -s "img/$k.png" ] || { log "그림 없음 $k"; continue; }
    log "영상 $k (${DUR[$k]}초)"
    id=$(create_job veo3_1_lite --prompt "${MOV[$k]}, $SIZE, $VTAIL" --start-image "img/$k.png" --aspect_ratio 9:16 --duration ${DUR[$k]} --generate_audio false) || true
    if [ -n "$id" ] && fetch "$id" "$f"; then log "완료 $f"; else log "실패 영상 $k"; fi
  fi
done
log "끝($STAGE)"
