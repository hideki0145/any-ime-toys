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
#Include %A_LineFile%\..\I18n.ahk
#Include %A_LineFile%\..\MenuTheme.ahk
#Include %A_LineFile%\..\Settings.ahk
#Include %A_LineFile%\..\Startup.ahk
#Include %A_LineFile%\..\Updater.ahk
#Include %A_LineFile%\..\VersionDialog.ahk

class TrayMenu {
    static AppName := "AnyImeToys"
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
        tray.Add(I18n.T("OpenSettings"), ObjBindMethod(this, "OpenSettings"))
        tray.Add(I18n.T("Reload"), (*) => Reload())
        tray.Add()
        tray.Add(I18n.T("ShowChatterLog"), (*) => ChatterLog.Show())
        tray.Add()
        tray.Add(I18n.T("Suspend"), ObjBindMethod(this, "ToggleSuspend"))
        tray.Add()
        tray.Add(I18n.T("RunAtStartup"), ObjBindMethod(this, "ToggleStartup"))
        tray.Add()
        tray.Add(I18n.T("About"), (*) => VersionDialog.Show(this.AppName))
        if (A_IsCompiled) {
            tray.Add(I18n.T("CheckForUpdates"), ObjBindMethod(this, "CheckForUpdate"))
        }
        tray.Add(I18n.T("OpenReleases"), ObjBindMethod(this, "OpenReleases"))
        tray.Add()
        tray.Add(I18n.T("Exit"), (*) => ExitApp())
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
            MsgBox(I18n.T("SaveSettingsFailed") "`n" e.Message, this.AppName, "Icon!")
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
            I18n.WriteDefaultSettings()
            MenuTheme.WriteDefaultSettings()
            for feature in this.Features {
                feature.WriteDefaultSettings()
            }
            Run('"' Settings.Path '"')
        } catch as e {
            MsgBox(I18n.T("OpenSettingsFailed") "`n" e.Message, this.AppName, "Icon!")
        }
    }

    ; 全てのホットキーの有効/無効を切り替える
    static ToggleSuspend(*) {
        Suspend(-1)
        if (A_IsSuspended) {
            A_TrayMenu.Check(I18n.T("Suspend"))
            A_IconTip := this.IconTip I18n.T("SuspendedTip")
        } else {
            A_TrayMenu.Uncheck(I18n.T("Suspend"))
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
            MsgBox(I18n.T("ChangeStartupFailed") "`n" e.Message, this.AppName, "Icon!")
        }
        this.UpdateStartupCheck()
    }

    static CheckForUpdate(*) {
        ; 確認中 又は 更新中に、重ねて実行されるのを防ぐ
        A_TrayMenu.Disable(I18n.T("CheckForUpdates"))
        try {
            Updater.CheckForUpdate(this.AppName)
        } catch as e {
            MsgBox(I18n.T("UpdateFailed") "`n" e.Message, this.AppName, "Icon!")
        }
        A_TrayMenu.Enable(I18n.T("CheckForUpdates"))
    }

    static OpenReleases(*) {
        try {
            Run(this.ReleasesUrl)
        } catch as e {
            MsgBox(I18n.T("OpenReleasesFailed") "`n" e.Message, this.AppName, "Icon!")
        }
    }

    static UpdateStartupCheck() {
        if (Startup.IsRegistered()) {
            A_TrayMenu.Check(I18n.T("RunAtStartup"))
        } else {
            A_TrayMenu.Uncheck(I18n.T("RunAtStartup"))
        }
    }
}
