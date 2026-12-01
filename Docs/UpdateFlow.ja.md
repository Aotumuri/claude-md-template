# 上流更新フロー

[English](UpdateFlow.md)

ルールは 2 つの形で保持されます。上流の生スナップショット（`.claude/Upstream/UserRequests.md`）と、`CLAUDE.md` が import する Claude 向けに再構成した版（`.claude/Instructions/UserRequests.md`）です。フックはルールを直接書き換えません。新しい上流バージョンを検出して Claude に手順を渡すだけなので、ルール変更は必ずあなたの承認を経ます。

```mermaid
sequenceDiagram
  participant U as User
  participant CC as Claude Code
  participant H as CheckUpstreamUpdate.sh
  participant G as Gist
  U->>CC: claude 起動（新規セッション）
  CC->>H: SessionStart (matcher: startup)
  alt UserRequests.latest.md が存在
    H-->>CC: リマインド（未適用の更新）
  else 7 日以内にチェック済み
    H-->>CC: （何もしない）
  else
    H->>G: curl raw（5 秒タイムアウト）
    G-->>H: CLAUDE.md vX.Y.Z
    H->>H: .claude/State/LastUpstreamCheck を記録
    alt 上流バージョン > スナップショット
      H->>H: UserRequests.latest.md を保存
      H-->>CC: 通知 + 手順（セッションコンテキスト）
    else
      H-->>CC: （何もしない）
    end
  end
  CC->>U: 差分を要約し適用するか確認
  U->>CC: はい
  CC->>CC: Instructions/UserRequests.md に反映、スナップショット差し替え、commit (docs:)
```

## 詳細

- バージョンは上流ファイル 1 行目（`# CLAUDE.md v1.3.3`）から取得し、`sort -V` で比較します。
- ネットワークエラー時は何も出さず、タイムスタンプも更新しないため次のセッションで再試行します。
- `.claude/State/` は git 管理外で、マシン／clone ごとにチェック時刻を持ちます。
- 更新を断ると `UserRequests.latest.md` を削除し、次の週次チェックで再検出されます。
- matcher が `startup` なので、resume / clear / compact では実行されません。
