#!/bin/bash
# 리뷰 사이트 배포 (12/12부터 비공개): public/ → 비공개 버킷 동기화. 로그인 화면·문지기 함수는 바뀔 때만 따로 배포
#   bash review_site/deploy.sh            # 페이지 올리기(평소)
#   bash review_site/deploy.sh --gate     # gate/login.html·firebase.json 바꿨을 때 호스팅도 다시 배포
cd "$(dirname "$0")"
F=/c/Users/cine1/AppData/Roaming/npm/firebase.cmd
$F projects:list >/dev/null 2>&1   # 로그인 토큰 갱신
node sync.js || exit 1
[ "$1" = "--gate" ] && $F deploy --only hosting:gomgom-review --project emeraldworks --non-interactive
echo "Hosting URL: https://gomgom-review.web.app (로그인 필요)"
