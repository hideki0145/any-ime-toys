;------------------------------------------------------------
; 日本語の文言
;------------------------------------------------------------
#Requires AutoHotkey v2.0

class LocaleJa {
    ; トレイメニュー
    static Settings := "設定"
    static Reload := "再読み込み"
    static ShowChatterLog := "チャタリングの記録を表示"
    static Suspend := "一時停止"
    static RunAtStartup := "スタートアップに登録"
    static About := "バージョン情報"
    static CheckForUpdates := "更新を確認"
    static OpenReleases := "リリースページを開く"
    static Exit := "終了"
    static SuspendedTip := "(一時停止中)"

    ; 設定ウィンドウ
    static GeneralTab := "全般"
    static LanguageLabel := "言語"
    static ThemeLabel := "メニューの色"
    static UseWindowsSetting := "Windowsの設定に合わせる"
    static LightTheme := "ライト"
    static DarkTheme := "ダーク"
    static EnableFeature := "{1}を有効にする"
    static LongPressTimeLabel := "長押しとみなす時間"
    static LongPressTimeHint := "ミリ秒で指定します。この時間を超えて押下した場合は切り替えません。0で長押しを判定しません。"
    static ExcludeAppsLabel := "除外アプリ"
    static ExcludeAppsHint := "exe名をカンマ区切りで指定します。例: mstsc.exe,vmconnect.exe"
    static TargetAppsLabel := "対象アプリ"
    static TargetAppsHint := "exe名をカンマ区切りで指定します。"
    static TargetKeysLabel := "対象キー"
    static TargetKeysHint := "カンマ区切りで指定します。^はCtrl、!はAlt、+はShift、#はWinを表します。`n例: ^[ はCtrl+["
    static DownUpDownTimeLabel := "チャタリングとみなす間隔"
    static DownUpDownTimeHint := "ミリ秒で指定します。同じキーをこの時間未満で再び押下した場合に破棄します。"
    static LogChatterLabel := "破棄した押下を記録する"
    static LogMaxLabel := "記録の最大件数"
    static LogMaxHint := "0で制限しません。"
    static OpenKeysLabel := "メニューを開くキー"
    static OpenKeysHint := "カンマ区切りで指定します。^はCtrl、!はAlt、+はShift、#はWinを表します。`n例: ^!l はCtrl+Alt+L"
    static OpenMonitorLabel := "表示するモニタ"
    static OpenMonitorHint := "キーで開いたときに、メニューを表示するモニタです。"
    static FocusMonitor := "アクティブウィンドウがあるモニタ"
    static CursorMonitor := "マウスカーソルがあるモニタ"
    static PrimaryMonitor := "メインのモニタ"
    static LauncherMenuLabel := "メニューの項目"
    static LauncherMenuHint := "項目の追加と内容の変更は、左下の[設定ファイルを開く]から行います。"
    static DeleteButton := "削除"
    static MoveUpButton := "上へ"
    static MoveDownButton := "下へ"
    static ConfirmDeleteSubmenu := "「{1}」と、その中の項目を全て削除しますか?"
    static OpenSettingsFile := "設定ファイルを開く"
    static OkButton := "OK"
    static CancelButton := "キャンセル"

    ; チャタリングの記録
    static ChatterLogTitle := "チャタリングの記録"
    static ChatterLogTime := "日時"
    static ChatterLogKey := "キー"
    static ChatterLogInterval := "間隔(ms)"
    static ChatterLogClear := "クリア"

    ; バージョン情報
    static CopyButton := "コピー(&C)"

    ; エラーメッセージ
    static SaveSettingsFailed := "設定の保存に失敗しました。"
    static LauncherMenuConflict := "設定ウィンドウを開いた後に、設定ファイルのメニューの項目が変更されています。設定ウィンドウを開き直してください。"
    static OpenSettingsFailed := "設定ファイルを開けませんでした。"
    static ChangeStartupFailed := "スタートアップの変更に失敗しました。"
    static UpdateFailed := "更新できませんでした。"
    static OpenReleasesFailed := "リリースページを開けませんでした。"
    static StartChatterCancelFailed := "ChatterCancelを開始できませんでした。"
    static InvalidTargetKeys := "VimImeの対象キーに使用できないキーがあります。"
    static InvalidOpenKeys := "Launcherのメニューを開くキーに使用できないキーがあります。"

    ; 更新
    static Updated := "{1}に更新しました。"
    static UpToDate := "最新のバージョンを使用しています。`n`n現在のバージョン: {1}"
    static UpdateAvailable := "新しいバージョンがあります。更新して再起動しますか?`n`n現在のバージョン: {1}`n新しいバージョン: {2}"
    static GetLatestVersionFailed := "最新のバージョンを取得できませんでした。"
    static ZipNotFound := "{1}が見つかりませんでした。"
    static Sha256Mismatch := "ダウンロードしたファイルのSHA256が一致しませんでした。"
    static ExtractZipFailed := "ZIPを展開できませんでした(終了コード: {1})。"
    static ServerError := "サーバがエラーを返しました(HTTP {1})。"
    static CalculateSha256Failed := "SHA256を計算できませんでした({1})。"
}
