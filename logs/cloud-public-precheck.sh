echo '=== README lines ==='; grep -nE 'private|Private|logs/|Privacy|Sanit' /opt/denial-op6-notes/README.md | cut -c1-240 | head -12
echo '=== battery jsonl sample line ==='; head -1 /opt/denial-op6-notes/logs/battery-hours-20261226.jsonl | cut -c1-300
echo '=== first 15digit context ==='; grep -oE '.{0,25}[0-9]{15}.{0,25}' /opt/denial-op6-notes/logs/battery-hours-20261226.jsonl | head -2