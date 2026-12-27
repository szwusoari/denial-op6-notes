cd '/mnt/c/Users/szwusoari/Downloads/文档/deepseek-harness/default-workspace'
echo '=== token-like strings in project docs/scripts/logs (paths only) ==='
grep -rIlE --exclude='*.so' --exclude='*.img' 'ghp_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|gho_[A-Za-z0-9]{20,}' AGENTS.md WORKLOG.md out README.md tools enchilada 2>/dev/null | head -10
echo '=== files containing @github.com URL (paths only) ==='
grep -rIlE --exclude='*.so' --exclude='*.img' 'https://[^ /]+@github\.com' AGENTS.md WORKLOG.md out tools enchilada 2>/dev/null | head -12
echo '=== filenames in out/logs mentioning gh/token ==='
find out/logs -maxdepth 2 -type f \( -iname '*gh-*' -o -iname '*token*' -o -iname '*secret*' \) | head -15
echo '=== README size ==='; wc -c out/README.md README.md 2>/dev/null