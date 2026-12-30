;------------------------------------------------------------
; タスクトレイのアイコンとメニュー
;
; 右クリックメニューで各機能の有効/無効、一時停止、スタートアップへの登録を切り替える
; 設定ファイルを開く 及び スクリプトを再読み込みする
; チャタリングの記録を表示する
; バージョン情報を表示する
; アプリを更新する
; リリースページをブラウザで開く
;------------------------------------------------------------
#Requires AutoHotkey v2.0

#Include %A_LineFile%\..\BuildInfo.ahk
#Include %A_LineFile%\..\ChatterLog.ahk
#Include %A_LineFile%\..\MenuTheme.ahk
#Include %A_LineFile%\..\Settings.ahk
#Include %A_LineFile%\..\Startup.ahk
#Include %A_LineFile%\..\Updater.ahk
#Include %A_LineFile%\..\VersionDialog.ahk

class TrayMenu {
    static AppName := "AnyImeToys"
    static SuspendItem := "一時停止"
    static StartupItem := "スタートアップに登録"
    static UpdateItem := "更新を確認"
    static ReleasesUrl := "https://github.com/" BuildInfo.Repository "/releases"

    ; 機能のクラスの配列
    static Features := []

    ; トレイアイコンのツールチップ(一時停止中以外)
    static IconTip := ""

    ; タスクトレイのアイコンとメニューを設定する
    ;   features  機能のクラスの配列(Enabledがある機能は、メニューで有効/無効を切り替えられる)
    static Start(features) {
        ; コンパイル済みの場合はexeのアイコンが使われる
        if (!A_IsCompiled) {
            TraySetIcon(A_ScriptDir "\images\AnyImeToys.ico")
        }
        this.IconTip := this.AppName this.GetVersionText()
        A_IconTip := this.IconTip
        this.Features := features

        tray := A_TrayMenu
        tray.Delete()
        for feature in features {
            if (feature.HasProp("Enabled")) {
                tray.Add(feature.Name, ObjBindMethod(this, "ToggleFeature", feature))
                this.UpdateFeatureCheck(feature)
            }
        }
        tray.Add()
        tray.Add("設定ファイルを開く", ObjBindMethod(this, "OpenSettings"))
        tray.Add("再読み込み", (*) => Reload())
        tray.Add()
        tray.Add("チャタリングの記録を表示", (*) => ChatterLog.Show())
        tray.Add()
        tray.Add(this.SuspendItem, ObjBindMethod(this, "ToggleSuspend"))
        tray.Add()
        tray.Add(this.StartupItem, ObjBindMethod(this, "ToggleStartup"))
        tray.Add()
        tray.Add("バージョン情報", (*) => VersionDialog.Show(this.AppName))
        if (A_IsCompiled) {
            tray.Add(this.UpdateItem, ObjBindMethod(this, "CheckForUpdate"))
        }
        tray.Add("リリースページを開く", ObjBindMethod(this, "OpenReleases"))
        tray.Add()
        tray.Add("終了", (*) => ExitApp())
        this.UpdateStartupCheck()

        ; トレイアイコンの通知(AHK_NOTIFYICON)を受け取る
        OnMessage(0x404, ObjBindMethod(this, "OnTrayNotify"))

        Updater.Start(this.AppName)
    }

    static GetVersionText() {
        version := BuildInfo.GetVersion()
        return (version = "" ? "" : " " version) " (AutoHotkey " A_AhkVersion ")"
    }

    ; メニューを開く前に、色と登録状態を更新する
    static OnTrayNotify(_wParam, lParam, _msg, _hwnd) {
        ; WM_RBUTTONUP(0x205)
        if (lParam = 0x205) {
            MenuTheme.Apply()
            ; タスクマネージャーなどで変更されている場合がある
            this.UpdateStartupCheck()
        }
    }

    static ToggleFeature(feature, *) {
        try {
            feature.SetEnabled(!feature.Enabled)
        } catch as e {
            MsgBox("設定の保存に失敗しました。`n" e.Message, this.AppName, "Icon!")
        }
        this.UpdateFeatureCheck(feature)
    }

    static UpdateFeatureCheck(feature) {
        if (feature.Enabled) {
            A_TrayMenu.Check(feature.Name)
        } else {
            A_TrayMenu.Uncheck(feature.Name)
        }
    }

    ; 編集できるように、存在しない項目を既定値で書き込んでから開く
    static OpenSettings(*) {
        try {
            MenuTheme.WriteDefaultSettings()
            for feature in this.Features {
                feature.WriteDefaultSettings()
            }
            Run('"' Settings.Path '"')
        } catch as e {
            MsgBox("設定ファイルを開けませんでした。`n" e.Message, this.AppName, "Icon!")
        }
    }

    ; 全てのホットキーの有効/無効を切り替える
    static ToggleSuspend(*) {
        Suspend(-1)
        if (A_IsSuspended) {
            A_TrayMenu.Check(this.SuspendItem)
            A_IconTip := this.IconTip "(一時停止中)"
        } else {
            A_TrayMenu.Uncheck(this.SuspendItem)
            A_IconTip := this.IconTip
        }
    }

    static ToggleStartup(*) {
        try {
            if (Startup.IsRegistered()) {
                Startup.Unregister()
            } else {
                Startup.Register()
            }
        } catch as e {
            MsgBox("スタートアップの変更に失敗しました。`n" e.Message, this.AppName, "Icon!")
        }
        this.UpdateStartupCheck()
    }

    static CheckForUpdate(*) {
        ; 確認中 又は 更新中に、重ねて実行されるのを防ぐ
        A_TrayMenu.Disable(this.UpdateItem)
        try {
            Updater.CheckForUpdate(this.AppName)
        } catch as e {
            MsgBox("更新できませんでした。`n" e.Message, this.AppName, "Icon!")
        }
        A_TrayMenu.Enable(this.UpdateItem)
    }

    static OpenReleases(*) {
        try {
            Run(this.ReleasesUrl)
        } catch as e {
            MsgBox("リリースページを開けませんでした。`n" e.Message, this.AppName, "Icon!")
        }
    }

    static UpdateStartupCheck() {
        if (Startup.IsRegistered()) {
            A_TrayMenu.Check(this.StartupItem)
        } else {
            A_TrayMenu.Uncheck(this.StartupItem)
        }
    }
}
