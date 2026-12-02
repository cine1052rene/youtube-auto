# 힉스필드 커뮤니티 피드(공개 API, 디스코드 아님)에서 "Daily Soul" 당선 인증 게시물 찾기. 사용: python tools/feed_scan.py "&sort=new" 30  → hits.json (share_link → tools/share_fetch.py 로 프롬프트)
import json,urllib.request,time,sys,re
base='https://fnf-api-gw.higgsfield.ai/fnf-community/feed?limit=20'+(sys.argv[1] if len(sys.argv)>1 else '')
cur=None; hits=[]; n=0; oldest=None
for p in range(int(sys.argv[2]) if len(sys.argv)>2 else 30):
    u=base+('&cursor='+urllib.parse.quote(cur) if cur else '')
    d=json.load(urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0'}),timeout=30))
    for it in d['items']:
        n+=1; s=json.dumps(it,ensure_ascii=False); oldest=it.get('created_at')
        if re.search(r'daily soul',s,re.I): hits.append(it)
    cur=d.get('next_cursor')
    if not cur: break
    time.sleep(1)
print('scanned',n,'oldest',oldest,'hits',len(hits))
json.dump(hits,open('hits.json','w',encoding='utf-8'),ensure_ascii=False)
for h in hits[:10]:
    s=json.dumps(h,ensure_ascii=False); i=s.lower().find('daily soul'); print(h['type'],h.get('created_at'),h['author']['username'],'|',s[max(0,i-150):i+200].replace('\n',' '))
