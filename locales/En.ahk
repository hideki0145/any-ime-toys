;------------------------------------------------------------
; 英語の文言
;------------------------------------------------------------
#Requires AutoHotkey v2.0

class LocaleEn {
    ; トレイメニュー
    static Settings := "Settings"
    static Reload := "Reload"
    static ShowChatterLog := "Show chatter log"
    static Suspend := "Suspend"
    static RunAtStartup := "Run at startup"
    static About := "About"
    static CheckForUpdates := "Check for updates"
    static OpenReleases := "Open releases page"
    static Exit := "Exit"
    static SuspendedTip := " (Suspended)"

    ; 設定ウィンドウ
    static GeneralTab := "General"
    static LanguageLabel := "Language"
    static ThemeLabel := "Menu color"
    static UseWindowsSetting := "Use Windows setting"
    static LightTheme := "Light"
    static DarkTheme := "Dark"
    static EnableFeature := "Enable {1}"
    static LongPressTimeLabel := "Long press time"
    static LongPressTimeHint := "In milliseconds. Holding Alt longer than this does not switch the IME. 0 turns off long press detection."
    static ExcludeAppsLabel := "Excluded apps"
    static ExcludeAppsHint := "Comma-separated exe names. Example: mstsc.exe,vmconnect.exe"
    static TargetAppsLabel := "Target apps"
    static TargetAppsHint := "Comma-separated exe names."
    static TargetKeysLabel := "Target keys"
    static TargetKeysHint := "Comma-separated. ^ is Ctrl, ! is Alt, + is Shift, and # is Win.`nExample: ^[ is Ctrl+["
    static DownUpDownTimeLabel := "Chatter interval"
    static DownUpDownTimeHint := "In milliseconds. Pressing the same key again within this time is discarded."
    static LogChatterLabel := "Log discarded key presses"
    static LogMaxLabel := "Maximum log entries"
    static LogMaxHint := "0 means no limit."
    static OpenKeysLabel := "Keys to open the menu"
    static OpenKeysHint := "Comma-separated. ^ is Ctrl, ! is Alt, + is Shift, and # is Win.`nExample: ^!l is Ctrl+Alt+L"
    static OpenMonitorLabel := "Monitor"
    static OpenMonitorHint := "The monitor to show the menu on when it is opened by a key."
    static FocusMonitor := "Monitor with the active window"
    static CursorMonitor := "Monitor with the mouse cursor"
    static PrimaryMonitor := "Main monitor"
    static LauncherMenuLabel := "Menu items"
    static LauncherMenuHint := "To add or change items, click [Open settings file] at the bottom left."
    static DeleteButton := "Delete"
    static MoveUpButton := "Move up"
    static MoveDownButton := "Move down"
    static ConfirmDeleteSubmenu := "Delete `"{1}`" and all items in it?"
    static OpenSettingsFile := "Open settings file"
    static OkButton := "OK"
    static CancelButton := "Cancel"

    ; チャタリングの記録
    static ChatterLogTitle := "Chatter log"
    static ChatterLogTime := "Time"
    static ChatterLogKey := "Key"
    static ChatterLogInterval := "Interval (ms)"
    static ChatterLogClear := "Clear"

    ; バージョン情報
    static CopyButton := "&Copy"

    ; エラーメッセージ
    static SaveSettingsFailed := "Failed to save the settings."
    static LauncherMenuConflict := "The menu items in the settings file were changed after this window was opened. Close and reopen the settings window."
    static OpenSettingsFailed := "Could not open the settings file."
    static ChangeStartupFailed := "Failed to change the startup setting."
    static UpdateFailed := "Could not update."
    static OpenReleasesFailed := "Could not open the releases page."
    static StartChatterCancelFailed := "Could not start ChatterCancel."
    static InvalidTargetKeys := "The target keys of VimIme contain invalid keys."
    static InvalidOpenKeys := "The keys to open the Launcher menu contain invalid keys."

    ; 更新
    static Updated := "Updated to {1}."
    static UpToDate := "You are using the latest version.`n`nCurrent version: {1}"
    static UpdateAvailable := "A new version is available. Update and restart?`n`nCurrent version: {1}`nNew version: {2}"
    static GetLatestVersionFailed := "Could not get the latest version."
    static ZipNotFound := "{1} was not found."
    static Sha256Mismatch := "The SHA256 of the downloaded file does not match."
    static ExtractZipFailed := "Could not extract the ZIP file (exit code: {1})."
    static ServerError := "The server returned an error (HTTP {1})."
    static CalculateSha256Failed := "Could not calculate the SHA256 ({1})."
}
