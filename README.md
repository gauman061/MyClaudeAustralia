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

- 既存の `~/.claude/settings.json` とマージする（`permissions.deny` は既存のルールに足すだけで、消さない）
- 既存ファイルはバックアップを取ってから置き換える
- `CLAUDE.md` はこのキットが管理する部分（目印の行で挟まれた部分）だけを入れ替え、自分で書いた内容には触れない。何度実行しても大丈夫で、キットを更新したら再実行すれば反映される

インストール後は `claude` を起動し、`/advisor` と `/agents` で設定を確認する。
