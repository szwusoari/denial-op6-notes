set -e
cd /opt/denial-op6-notes
git add -A
git commit -q -m 'Docs: point to actual release URL and module archives'
git bundle create /opt/work/denial-op6-notes.bundle --all >/dev/null 2>&1
git archive --format=tar.gz -o /opt/work/denial-op6-notes-20261227.tar.gz HEAD
ls -lh /opt/work/denial-op6-notes.bundle /opt/work/denial-op6-notes-20261227.tar.gz
git log --oneline -2