#!/usr/bin/env bash
# Start the MCP server with the Node.js recorded by scripts/update-runtime.sh.
# Never falls back to the Node.js found on PATH.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
record="$repo_root/.runtime-node"

if [ ! -s "$record" ]; then
  echo "start-mcp.sh: ${record} がありません。scripts/update-runtime.sh を Node.js の絶対パス付きで実行してください" >&2
  exit 1
fi
IFS= read -r node_bin < "$record" || true
case "$node_bin" in
  /*) ;;
  *) echo "start-mcp.sh: ${record} の内容が絶対パスではありません: ${node_bin}" >&2; exit 1 ;;
esac
if [ ! -x "$node_bin" ]; then
  echo "start-mcp.sh: 記録された Node.js を実行できません: ${node_bin}。scripts/update-runtime.sh を再実行してください" >&2
  exit 1
fi

exec "$node_bin" "$repo_root/dist/index.js" "$@"
