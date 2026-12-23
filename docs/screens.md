# 画面一覧

| 画面 | ルート | 内容 |
|---|---|---|
| ログイン | `/login` | 静的 SSR フォーム(Cookie 認証) |
| ダッシュボード | `/` | サマリーカード 4 枚(稼働 日/週・バッテリー小・警告/異常)、検索 / 更新 / メニュー(端末の追加)、端末リスト(13 列)。リアルタイム更新 |
| ログ | `/logs` | 端末 / 最小レベルのフィルタ、最新 200 件、レベル色 Chip、例外表示。リアルタイム追記。`?deviceId=` で端末絞り込み |
| エラーレポート | `/reports` | 端末フィルタ、サーバーサイドページング、詳細ダイアログ、削除(Administrator) |
| ストレージ | `/storage/{*path}` | パンくず、アップロード(進捗)、フォルダ作成、更新、一覧(アイコン / 名前 / サイズ / 更新日 / DL / 削除) |
| メッセージ | `/messages` | 端末フィルタ、履歴(方向 / 種別 / 内容 / 状態)、送信ダイアログ(端末指定 or 全体) |
| Function | `/functions` | 一覧(名前 / 呼出回数 / 更新日時)、JSON 編集ダイアログ(構文検証付き)、削除 |
| 設定 | `/config` | タブ: 共通 / 端末別 / 変更履歴。キー・値・説明の CRUD、保存時に端末へ ConfigReload 配信 |
| エラー / NotFound | `/error` `/not-found` | 静的 SSR |

## ダイアログ

| ダイアログ | 用途 |
|---|---|
| DeviceEditDialog | 端末の追加 / 編集(ID は編集時読み取り専用、有効無効スイッチ) |
| DeviceLogDialog | 端末の直近ログ 50 件 + ログ画面へのリンク |
| SendMessageDialog | メッセージ送信(宛先未選択 = 全体送信) |
| ConfigEditDialog | コンフィグの追加 / 編集 |
| FunctionEditDialog | Function の追加 / 編集(JSON 検証) |
| ReportDetailDialog | エラーレポート詳細(スタックトレースのスクロール表示) |
| TextInputDialog | フォルダ名入力 |
| AppMessageBox | 汎用の情報 / 確認ダイアログ |
