set -u
mkdir -p /tmp/ghcheck
for pair in denialwm/linux-perpetua:215 denialwm/linux-perpetua:217 denialwm/phonewave:89; do
  repo=${pair%:*}; num=${pair#*:}; r=${repo#*/}
  for ep in "pr" "issue_comments" "reviews" "review_comments"; do
    case $ep in
      pr) url="https://api.github.com/repos/$repo/pulls/$num";;
      issue_comments) url="https://api.github.com/repos/$repo/issues/$num/comments?per_page=100";;
      reviews) url="https://api.github.com/repos/$repo/pulls/$num/reviews?per_page=100";;
      review_comments) url="https://api.github.com/repos/$repo/pulls/$num/comments?per_page=100";;
    esac
    curl -sS --max-time 30 -H 'Accept: application/vnd.github+json' -H 'User-Agent: dsh-check' "$url" -o "/tmp/ghcheck/$r-$num-$ep.json"
  done
done
python3 - <<'PY'
import json,glob,os
base='/tmp/ghcheck'
for f in sorted(glob.glob(base+'/*-pr.json')):
    d=json.load(open(f))
    print('PR',d.get('number'),d.get('title'),'| state',d.get('state'),'merged',d.get('merged'),'| draft',d.get('draft'),'| comments',d.get('comments'),'review_comments',d.get('review_comments'),'commits',d.get('commits'),'| updated',d.get('updated_at'),'| user',d.get('user',{}).get('login'),'| base',d.get('base',{}).get('ref'))
    print('  url',d.get('html_url'))
for f in sorted(glob.glob(base+'/*-issue_comments.json')):
    a=json.load(open(f)); print('\nISSUE COMMENTS',os.path.basename(f),'count',len(a))
    for c in a[-8:]:
        print(' ',c.get('created_at'),'|',c.get('user',{}).get('login'),'|',c.get('author_association'),'|',(c.get('body') or '').replace('\r','')[:700].replace('\n',' / '))
for f in sorted(glob.glob(base+'/*-reviews.json')):
    a=json.load(open(f)); print('\nREVIEWS',os.path.basename(f),'count',len(a))
    for c in a[-8:]:
        print(' ',c.get('submitted_at'),'|',c.get('user',{}).get('login'),'|',c.get('state'),'|',(c.get('body') or '').replace('\r','')[:700].replace('\n',' / '))
for f in sorted(glob.glob(base+'/*-review_comments.json')):
    a=json.load(open(f)); print('\nREVIEW COMMENTS',os.path.basename(f),'count',len(a))
    for c in a[-10:]:
        print(' ',c.get('created_at'),'|',c.get('user',{}).get('login'),'|',c.get('path'),'|',(c.get('body') or '')[:500].replace('\n',' / '))
PY