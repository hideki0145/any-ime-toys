;------------------------------------------------------------
; VimIme: Ctrl+[ 又は Escキーイベント実行時、同時にIMEをOFF
;
; VS Code(Insiders版を含む)がアクティブな場合のみIMEをOFFにする
; キーイベント自体はそのままアプリケーションへ渡す
;------------------------------------------------------------
#Requires AutoHotkey v2.0

#Include %A_LineFile%\..\..\lib\Ime.ahk
#Include %A_LineFile%\..\..\lib\Settings.ahk

class VimIme {
    static Name := "VimIme"
    static Enabled := false

    ; IMEをOFFにする対象アプリのウィンドウグループ名
    static TargetGroup := "VimImeTarget"

    static Start() {
        GroupAdd(this.TargetGroup, "ahk_exe Code.exe")
        GroupAdd(this.TargetGroup, "ahk_exe Code - Insiders.exe")
        this.Enabled := Settings.ReadBool(this.Name, "Enabled", true)
    }

    ; 有効/無効を切り替えて設定ファイルに保存する
    static SetEnabled(value) {
        this.Enabled := value
        Settings.WriteBool(this.Name, "Enabled", value)
    }

    static IsTargetActive() {
        return WinActive("ahk_group " this.TargetGroup)
    }
}

#HotIf VimIme.Enabled && VimIme.IsTargetActive()

; キーイベントは乗っ取らない
~^[::
~Esc::Ime.SetOpen(false)

#HotIf
