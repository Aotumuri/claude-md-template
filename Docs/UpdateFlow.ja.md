# テンプレート更新フロー

[English](UpdateFlow.md)

ルールは `CLAUDE.md` が import する `.claude/Instructions/UserRequests.md` にあり、1 行目にバージョン（`# User Requests v1.0.0`）を持ちます。このテンプレートから作ったプロジェクトは、テンプレートリポジトリにより高いバージョンがないかを確認します。フックはルールを直接書き換えず、新しいファイルを保存して Claude に手順を渡すだけなので、ルール変更は必ずあなたの承認を経ます。

```mermaid
sequenceDiagram
  participant U as User
  participant CC as Claude Code
  participant H as CheckUpstreamUpdate.sh
  participant R as claude-md-template repo
  U->>CC: claude 起動（新規セッション）
  CC->>H: SessionStart (matcher: startup)
  alt .claude/State/UserRequests.latest.md が存在
    H-->>CC: リマインド（未適用の更新）
  else 7 日以内にチェック済み
    H-->>CC: （何もしない）
  else
    H->>R: gh api（または raw.githubusercontent.com）
    R-->>H: UserRequests.md vX.Y.Z
    H->>H: .claude/State/LastUpstreamCheck を記録
    alt リモート > ローカル
      H->>H: .claude/State/UserRequests.latest.md を保存
      H-->>CC: 通知 + 手順（セッションコンテキスト）
    else
      H-->>CC: （何もしない）
    end
  end
  CC->>U: 差分を要約し適用するか確認
  U->>CC: はい
  CC->>CC: Instructions/UserRequests.md を置き換え、commit (docs:)
```

## 詳細

- テンプレートの更新方法: ルールを編集し、1 行目のバージョンを上げて `main` に push。
- 取得は `gh api` を優先（ログイン済みなら private リポジトリでも可）、失敗時は公開 raw URL。
- バージョンは `sort -V` で比較し、リモートが厳密に高いときだけ通知します。
- ネットワーク／認証エラー時は何も出さず、タイムスタンプも更新しないため次のセッションで再試行します。
- `.claude/State/` は git 管理外で、マシン／clone ごとにチェック時刻と保留ファイルを持ちます。
- 更新を断ると保留ファイルを削除し、次の週次チェックで再検出されます。
- matcher が `startup` なので、resume / clear / compact では実行されません。
- 同期されるのはルールファイルのみです。フック・settings・サブエージェント・スキルの変更は、`Scripts/Install.sh` を再実行する（または [SetupPrompt.ja.md](SetupPrompt.ja.md) の更新プロンプトを貼る）と反映されます。
