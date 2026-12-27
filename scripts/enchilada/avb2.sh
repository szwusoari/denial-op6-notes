#!/bin/bash
set -u
cd /opt/work
echo '== head of avb.b64 =='
head -c 200 avb.b64 | cat -v
echo
echo '== size =='
ls -l avb.b64
echo '== try pip =='
pip3 --version 2>/dev/null || apt-get install -y -qq python3-pip >/dev/null 2>&1 && echo pip-ok
pip3 install --break-system-packages --quiet avbtool 2>&1 | tail -3
which avbtool; python3 -c "import avbtool" 2>&1 | tail -1
