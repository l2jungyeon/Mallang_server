# ~/.bashrc 에서 불린다. 터미널이 /home/ubuntu/work/<이름>/... 에서 열리면(VS Code 터미널 포함) 그 사람 환경을 자동 적용.
if [ -z "${MALLANG_USER:-}" ] && __mn=$(/home/ubuntu/mallang/bin/mallang-cwd-name 2>/dev/null); then
  while IFS= read -r __kv; do export "$__kv"; done < <(/home/ubuntu/mallang/bin/mallang-env "$__mn")
  /home/ubuntu/mallang/bin/mallang-agent-files "$__mn" >/dev/null 2>&1
fi
unset __mn __kv
