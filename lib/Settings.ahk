;------------------------------------------------------------
; 設定ファイルの読み書き
;
; %APPDATA%\AnyImeToys\AnyImeToys.ini に保存する
;------------------------------------------------------------
#Requires AutoHotkey v2.0

class Settings {
    static Dir := A_AppData "\AnyImeToys"
    static Path := this.Dir "\AnyImeToys.ini"

    ; 値が存在しない場合は既定値を返す
    ;   1:true / それ以外:false
    static ReadBool(section, key, default) {
        return IniRead(this.Path, section, key, default ? "1" : "0") = "1"
    }

    ; 値が存在しない場合は既定値を返す
    static ReadString(section, key, default) {
        return IniRead(this.Path, section, key, default)
    }

    ; 値が存在しない場合 又は 整数でない場合は既定値を返す
    static ReadInteger(section, key, default) {
        value := IniRead(this.Path, section, key, default)
        return IsInteger(value) ? Integer(value) : default
    }

    ; 値が存在しない場合のみ書き込む(フォルダが存在しない場合は作成する)
    static WriteIfMissing(section, key, value) {
        try {
            IniRead(this.Path, section, key)
        } catch {
            DirCreate(this.Dir)
            IniWrite(value, this.Path, section, key)
        }
    }

    ; フォルダが存在しない場合は作成する
    static WriteBool(section, key, value) {
        DirCreate(this.Dir)
        IniWrite(value ? "1" : "0", this.Path, section, key)
    }
}
