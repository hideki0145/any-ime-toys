;------------------------------------------------------------
; VimIme: Ctrl+[ 又は Escキーイベント実行時、同時にIMEをOFF
;
; 対象アプリがアクティブな場合のみIMEをOFFにする
; 対象アプリは設定ファイルでexe名をカンマ区切りで指定する(既定はVS Code 及び VS Code Insiders)
; キーイベント自体はそのままアプリケーションへ渡す
;------------------------------------------------------------
#Requires AutoHotkey v2.0

#Include %A_LineFile%\..\..\lib\Ime.ahk
#Include %A_LineFile%\..\..\lib\Settings.ahk

class VimIme {
    static Name := "VimIme"
    static Enabled := false

    static DefaultTargetApps := "Code.exe,Code - Insiders.exe"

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
        this.Enabled := Settings.ReadBool(this.Name, "Enabled", true)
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
    }

    ; 対象アプリが無い場合はウィンドウグループが作成されないため、判定しない
    static IsTargetActive() {
        return this.HasTarget && WinActive("ahk_group " this.TargetGroup)
    }
}

#HotIf VimIme.Enabled && VimIme.IsTargetActive()

; キーイベントは乗っ取らない
~^[::
~Esc::Ime.SetOpen(false)

#HotIf
