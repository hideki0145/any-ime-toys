;------------------------------------------------------------
; バージョンとコンパイル元のコミットの情報
;------------------------------------------------------------
#Requires AutoHotkey v2.0

class BuildInfo {
    ; GitHub Actionsでのコンパイル時に、release.ymlが値を書き込む
    static Commit := ""
    static Date := ""

    ; exeのファイルバージョン(SetFileVersion)を返す(未コンパイルの場合は空文字)
    static GetVersion() {
        if (!A_IsCompiled) {
            return ""
        }
        parts := StrSplit(FileGetVersion(A_ScriptFullPath), ".")
        return parts[1] "." parts[2] "." parts[3]
    }
}
