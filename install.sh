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
  # オブジェクトは深くマージし、permissions.deny は既存のものと合わせる（上書きしない）
  jq -s '.[0] as $a | .[1] as $b | ($a * $b)
    | .permissions.deny = ((($a.permissions.deny // []) + ($b.permissions.deny // [])) | unique)' \
    "$DST/settings.json" "$SRC/settings.json" > "$DST/settings.json.tmp"
  mv "$DST/settings.json.tmp" "$DST/settings.json"
else
  cp "$SRC/settings.json" "$DST/settings.json"
fi

for f in search grep docs; do
  backup "$DST/agents/$f.md"; cp "$SRC/agents/$f.md" "$DST/agents/$f.md"
done

# CLAUDE.md: このキットの管理ブロック（目印の行で挟まれた部分）だけを入れ替え、ほかの内容には触れない
# 管理ブロックがまだなければ末尾に追記する。終了の目印がない旧版のブロックは、末尾まで入れ替える
M_START='<!-- claude-setup:advisor-rules -->'
M_END='<!-- /claude-setup:advisor-rules -->'
CMD="$DST/CLAUDE.md"
if [ -f "$CMD" ] && grep -qF "$M_START" "$CMD"; then
  backup "$CMD"
  awk -v s="$M_START" -v e="$M_END" -v f="$SRC/CLAUDE.md" '
    $0==s { while ((getline l < f) > 0) print l; skip=1; next }
    skip && $0==e { skip=0; next }
    !skip { print }' "$CMD" > "$CMD.tmp" && mv "$CMD.tmp" "$CMD"
else
  [ -s "$CMD" ] && printf '\n' >> "$CMD"
  cat "$SRC/CLAUDE.md" >> "$CMD"
fi
echo "完了。'claude' で起動し、/advisor と /agents で確認してください。"
