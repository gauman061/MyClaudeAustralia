#!/usr/bin/env bash
# ~/.claude に設定をインストールする（既存ファイルは .bak としてバックアップ）
set -euo pipefail
SRC="$(cd "$(dirname "$0")" && pwd)"
DST="$HOME/.claude"
mkdir -p "$DST/agents"
backup() { [ -e "$1" ] && cp "$1" "$1.bak.$(date +%Y%m%d%H%M%S)" && echo "backup: $1" || true; }

# settings.json: 既存の設定とマージする（jq が必要）
if [ -f "$DST/settings.json" ]; then
  backup "$DST/settings.json"
  jq -s '.[0] * .[1]' "$DST/settings.json" "$SRC/settings.json" > "$DST/settings.json.tmp"
  mv "$DST/settings.json.tmp" "$DST/settings.json"
else
  cp "$SRC/settings.json" "$DST/settings.json"
fi

for f in search grep docs; do
  backup "$DST/agents/$f.md"; cp "$SRC/agents/$f.md" "$DST/agents/$f.md"
done

# CLAUDE.md: 上書きせずに末尾へ追記する
if ! grep -q "claude-setup:advisor-rules" "$DST/CLAUDE.md" 2>/dev/null; then
  [ -f "$DST/CLAUDE.md" ] && printf '\n' >> "$DST/CLAUDE.md"
  cat "$SRC/CLAUDE.md" >> "$DST/CLAUDE.md"
fi
echo "完了。'claude' で起動し、/advisor と /agents で確認してください。"
