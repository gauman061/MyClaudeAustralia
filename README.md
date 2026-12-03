# claude-setup

Claude Code の設定キット：メインのセッションは Sonnet、相談役（advisor）は Opus、調査は読み取り専用の Haiku サブエージェント（search / grep / docs）が担当する。

## インストール

**Windows（PowerShell）**

```powershell
git clone https://github.com/gauman061/MyClaudeAustralia.git
cd MyClaudeAustralia
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

**Mac / Linux / Git Bash**（jq が必要）

```bash
git clone https://github.com/gauman061/MyClaudeAustralia.git && cd MyClaudeAustralia && ./install.sh
```

- 既存の `~/.claude/settings.json` とマージする
- 既存ファイルはバックアップを取ってから置き換える
- `CLAUDE.md` は上書きせず、末尾に追記する

インストール後は `claude` を起動し、`/advisor` と `/agents` で設定を確認する。
