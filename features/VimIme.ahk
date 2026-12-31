;------------------------------------------------------------
; VimIme: 対象アプリで対象キーを押下するとIMEをOFF
;
; 対象アプリがアクティブな場合のみIMEをOFFにする
; 対象アプリは設定ファイルでexe名をカンマ区切りで指定する(既定はVS Code 及び VS Code Insiders)
; 対象キーは設定ファイルでAutoHotkeyのホットキーの表記をカンマ区切りで指定する(既定はEsc 又は Ctrl+[)
; キーイベント自体はそのままアプリケーションへ渡す
;------------------------------------------------------------
#Requires AutoHotkey v2.0

#Include %A_LineFile%\..\..\lib\I18n.ahk
#Include %A_LineFile%\..\..\lib\Ime.ahk
#Include %A_LineFile%\..\..\lib\Settings.ahk

class VimIme {
    static Name := "VimIme"
    static Enabled := false

    static DefaultTargetApps := "Code.exe,Code - Insiders.exe"
    static DefaultTargetKeys := "Esc,^["

    ; IMEをOFFにする対象アプリのウィンドウグループ名
    static TargetGroup := "VimImeTarget"

    ; 対象アプリが1つも指定されていない場合はfalse
    static HasTarget := false

    static Start() {
        apps := Settings.ReadString(this.Name, "TargetApps", this.DefaultTargetApps)
        for exe in StrSplit(apps, ",", " `t") {
            if (exe != "") {
                GroupAdd(this.TargetGroup, "ahk_exe " exe)
                this.HasTarget := true
            }
        }
        this.RegisterHotkeys()
        this.Enabled := Settings.ReadBool(this.Name, "Enabled", true)
    }

    ; 対象アプリがアクティブな場合のみ動作するホットキーを登録する
    static RegisterHotkeys() {
        invalidKeys := ""
        HotIf((*) => this.Enabled && this.IsTargetActive())
        for key in StrSplit(Settings.ReadString(this.Name, "TargetKeys", this.DefaultTargetKeys), ",", " `t") {
            if (key = "") {
                continue
            }
            try {
                ; ~を付けて、キーイベントを乗っ取らないようにする
                Hotkey("~" key, (*) => Ime.SetOpen(false))
            } catch {
                invalidKeys .= "`n" key
            }
        }
        HotIf()
        if (invalidKeys != "") {
            MsgBox(I18n.T("InvalidTargetKeys") invalidKeys, "AnyImeToys", "Icon!")
        }
    }

    ; 有効/無効を切り替えて設定ファイルに保存する
    static SetEnabled(value) {
        this.Enabled := value
        Settings.WriteBool(this.Name, "Enabled", value)
    }

    ; 設定ファイルに存在しない項目を既定値で書き込む
    static WriteDefaultSettings() {
        Settings.WriteIfMissing(this.Name, "Enabled", "1")
        Settings.WriteIfMissing(this.Name, "TargetApps", this.DefaultTargetApps)
        Settings.WriteIfMissing(this.Name, "TargetKeys", this.DefaultTargetKeys)
    }

    ; 設定ウィンドウに項目を追加する
    static AddSettings(window) {
        window.AddCheck(I18n.T("EnableFeature", this.Name), this.Name, "Enabled", true)
        window.AddString(I18n.T("TargetAppsLabel"), this.Name, "TargetApps", this.DefaultTargetApps, I18n.T("TargetAppsHint"))
        window.AddKeys(I18n.T("TargetKeysLabel"), this.Name, "TargetKeys", this.DefaultTargetKeys, I18n.T("TargetKeysHint"), I18n.T("InvalidTargetKeys"))
    }

    ; 対象アプリがない場合はウィンドウグループが作成されないため、判定しない
    static IsTargetActive() {
        return this.HasTarget && WinActive("ahk_group " this.TargetGroup)
    }
}
