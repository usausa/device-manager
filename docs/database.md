# データベース構造

SQLite 単一 DB(`data.db`)。日時は TEXT(ローカル時刻)。DDL の正本は各 Accessor の `Create.sql`(参照用に [Database.sql](../Database.sql) を同期維持)。

| テーブル | 内容 | 主キー |
|---|---|---|
| Device | 端末(名称 / Platform / GroupName / Note / IsEnabled / Status / 登録・最終接続日時) | DeviceId |
| DeviceStatus | 現在値(Level / Battery / WifiRssi / ApName / Moving / ScanCount / Progress1・2 / 緯度経度 / 更新日時)。報告ごとに upsert | DeviceId |
| StatusHistory | ステータス報告の履歴(DeviceStatus と同項目)。稼働台数(日/週)の集計元。保持期間で削除 | Id |
| ConnectionLog | 接続 / 切断イベント。保持期間で削除 | Id |
| Message | メッセージ履歴(DeviceId NULL = 全体送信、Direction、配送 Status) | MessageId |
| DeviceLog | 端末ログ(Level 0-5 / Category / Message / Exception)。保持期間で削除 | LogId |
| ErrorReport | エラーレポート(例外種別 / スタックトレース / アプリ・OS バージョン / 発生・受信日時)。保持期間で削除 | ReportId |
| CommonConfig | 共通コンフィグ(Key / Value / Description) | Key |
| DeviceConfig | 端末別コンフィグ(共通への上書き) | DeviceId + Key |
| ConfigHistory | コンフィグ変更履歴(Scope = `common` / `device:{id}`) | Id |
| FunctionDefinition | Function(モック JSON、呼出回数) | Name |
| Account | 管理画面アカウント(PBKDF2 ハッシュ) | Id |

## 値の意味

- Device.Status / DeviceState: 0=停止 / 1=稼働 / 2=警告 / 3=異常(報告 Level 0/1/2 と接続状態から遷移)
- DeviceLog.Level / DeviceLogLevel: 0=Trace 〜 5=Critical(Microsoft.Extensions.Logging.LogLevel と同値)
- Message.Direction: 0=サーバー→端末 / 1=端末→サーバー、Message.Status: 0=送信済 / 1=配送済 / 2=失敗
