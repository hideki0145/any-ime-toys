;------------------------------------------------------------
; Windowsのスタートアップ登録
;
; HKCUのRunキーに起動コマンドを登録する(管理者権限は不要)
;------------------------------------------------------------
#Requires AutoHotkey v2.0

class Startup {
    static RunKey := "HKCU\Software\Microsoft\Windows\CurrentVersion\Run"

    ; タスクマネージャーで設定したスタートアップの有効/無効を保持するキー
    static ApprovedKey := "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run"

    static ValueName := "AnyImeToys"

    ; 実行中のexe 又は スクリプトを起動するコマンド
    static GetLaunchCommand() {
        if (A_IsCompiled) {
            return '"' A_ScriptFullPath '"'
        }
        return '"' A_AhkPath '" "' A_ScriptFullPath '"'
    }

    ; 実行中のexe 又は スクリプトが登録済み かつ 有効かどうか
    static IsRegistered() {
        try {
            command := RegRead(this.RunKey, this.ValueName)
        } catch {
            return false
        }
        ; 大文字小文字を区別せずに比較する
        if (command != this.GetLaunchCommand()) {
            return false
        }
        return !this.IsDisabledByUser()
    }

    ; タスクマネージャーで無効にされているかどうか
    ; 値の先頭バイトが奇数の場合は無効
    static IsDisabledByUser() {
        try {
            data := RegRead(this.ApprovedKey, this.ValueName)
            return Mod(Integer("0x" SubStr(data, 1, 2)), 2) = 1
        }
        return false
    }

    ; 別のパスでの登録 及び タスクマネージャーでの無効を上書きして登録する
    static Register() {
        RegWrite(this.GetLaunchCommand(), "REG_SZ", this.RunKey, this.ValueName)
        try {
            RegDelete(this.ApprovedKey, this.ValueName)
        }
    }

    static Unregister() {
        RegDelete(this.RunKey, this.ValueName)
    }
}
