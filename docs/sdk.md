# SDK 機能一覧(DeviceManager.Client)

MAUI 等の端末アプリに組み込むクライアントライブラリ。通信部分のみを提供し、端末固有情報の取得はプロバイダー(コールバック)方式で利用側が実装する。

## 通信方式

| 経路 | 方式 |
|---|---|
| テレメトリ(メトリクス / ログ / クラッシュレポート) | gRPC(`Telemetry.GrpcUrl`、HTTP/2) |
| 登録 / メッセージ送受 / コンフィグ配信 | SignalR(`ServerUrl` + `/hubs/device`) |
| ストレージ(ファイル送受信)/ コンフィグ取得 | HTTP(`ServerUrl` + REST) |

## 構成

| 型 | 内容 |
|---|---|
| `DeviceManagerClient` | 接続 / メッセージ / ストレージ / コンフィグ + テレメトリへのパススルー(IAsyncDisposable) |
| `DeviceManagerTelemetry` | テレメトリ送信の本体。非同期チャネル + タンキング + 自動再送(IAsyncDisposable) |
| `DeviceManagerClientOptions` | ServerUrl / ApiKey / AutoReconnect / MaxReconnectIntervalSeconds / StatusIntervalSeconds / ApiTimeoutSeconds / `Telemetry`(下記) |
| `TelemetryOptions` | GrpcUrl / QueueSize / BatchSize / FlushIntervalSeconds / MaxBackoffSeconds / LogMinLevel / `Store`(タンキングプロバイダー設定) |
| `IDeviceInfoProvider` | DeviceId / DeviceName / Platform を利用側が実装 |
| `IDeviceStatusProvider` | `GetStatusAsync` で `DeviceStatusReport` を返す(取得方法は利用側の実装) |
| `DeviceManagerLoggerProvider` | Microsoft.Extensions.Logging の ILoggerProvider 実装(ログをテレメトリへ転送) |
| `ServiceCollectionExtensions` | `AddDeviceManagerClient(options)` / `AddDeviceManagerLogging()` |

## テレメトリ(メトリクス / ログ / クラッシュレポート)

OSS のクラッシュレポーター(Sentry / App Center 等)と同型のチャネル構成。

- **非同期・非ブロッキング**: `ReportStatus` / `SendLog` / `ReportCrash` は有界キューへの投入のみ(メインスレッドを妨げない)。送信はバックグラウンドループが gRPC で行う
- **persist-then-send(at-least-once)**: 送信前にタンキングプロバイダーへ退避し、**送信成功時にのみ削除**する。送信中の中断・プロセス停止でも失われない
- **自動復旧・再送**: 送信エラー(接続不可 / 認証エラー等)時は指数バックオフ(上限 `MaxBackoffSeconds`)で自動リトライ。SignalR の再接続検知や `TriggerFlush()` で即時再送も可能
- **クラッシュレポートは即時フラッシュ**: `ReportCrash` は投入と同時にフラッシュを要求する
- 順序は投入順(FIFO)を維持。壊れたペイロードは破棄(ポイズンメッセージ対策)。計測時刻を保持したまま再送される
- `GetPendingCountAsync()` で未送信件数(キュー + タンク)を確認できる

### タンキングプロバイダー(プロバイダーモデル)

`TelemetryOptions.Store` に設定クラスを指定する。設定クラスが `ITelemetryStore` 実装を生成するため、独自プロバイダーは `TelemetryStoreOptions` を継承して差し替えられる。

| プロバイダー | 設定クラス | 特徴 |
|---|---|---|
| オンメモリ(既定) | `MemoryTelemetryStoreOptions` | 軽量。プロセス終了で消える |
| SQLite | `SqliteTelemetryStoreOptions`(`FilePath`) | プロセス再起動後も未送信分を再送できる |

共通設定: `MaxItems`(最大保持件数。超過は古い順に破棄)/ `RetentionHours`(保持期間。超過分は再送せず破棄)

### ログ転送(Microsoft.Extensions.Logging ベース)

- `DeviceManagerLoggerProvider` を LoggerFactory / DI に追加すると、ログがテレメトリ経由(gRPC)で転送される
- `LogMinLevel` 未満は転送しない。SDK 自身のログ(`DeviceManager.Client` カテゴリ)はフィードバックループ防止のため転送しない

## 接続(SignalR)

- `ConnectAsync` — 接続 + `Register`(端末登録)。登録応答として解決済みコンフィグが `ConfigReloaded` イベントで届く
- 自動再接続(指数バックオフ、上限で頭打ち)+ 再接続時の自動再登録 + タンク済みテレメトリの即時フラッシュ要求
- `State` / `StateChanged`(Disconnected / Connecting / Connected / Reconnecting)

## ステータス(メトリクス)

- `ReportStatus(report)` — 非ブロッキング送信(gRPC)
- `StartStatusReporting(interval)` / `StopStatusReportingAsync` — `IDeviceStatusProvider` による定期報告(既定 30 秒)。取得例外は握り潰してログ出力(ブロックしない)

## メッセージ

- `SendMessageAsync(type, content)` — 端末→サーバー(SignalR)
- `MessageReceived` イベント — サーバー→端末(個別 / 全体)

## ストレージ(HTTP)

- `UploadAsync(path, stream)` / `DownloadAsync(path)`(存在しない場合 null)/ `ListAsync(path)` / `DeleteAsync(path)`

## クラッシュレポート

- `ReportCrash(exception, appVersion, osVersion)` / `ReportCrash(request)` — 非ブロッキング(gRPC、即時フラッシュ)

## コンフィグ

- `GetConfigAsync()` — 解決済み(共通 + 端末別上書き)の取得(HTTP)
- `ConfigReloaded` イベント — サーバー側の変更時に自動配信(SignalR)

## 利用例

```csharp
services.AddSingleton<IDeviceInfoProvider, MyDeviceInfoProvider>();
services.AddSingleton<IDeviceStatusProvider, MyStatusProvider>();
services.AddDeviceManagerClient(options =>
{
    options.ServerUrl = "http://server:8082/";
    options.ApiKey = "...";
    options.Telemetry.GrpcUrl = "http://server:8083/";
    options.Telemetry.Store = new SqliteTelemetryStoreOptions
    {
        FilePath = Path.Combine(FileSystem.AppDataDirectory, "telemetry.db"),
        RetentionHours = 72,
        MaxItems = 10000
    };
});
services.AddDeviceManagerLogging();

var client = provider.GetRequiredService<DeviceManagerClient>();
await client.ConnectAsync();
client.StartStatusReporting();
```
