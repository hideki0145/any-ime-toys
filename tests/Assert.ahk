;------------------------------------------------------------
; テストの結果の比較
;------------------------------------------------------------
#Requires AutoHotkey v2.0

class Assert {
    ; 値 及び 型が一致しない場合は、呼び出し元の行を示すエラーを発生させる
    ; 文字列は大文字小文字を区別する
    static Equal(actual, expected) {
        ; 型を比べないと、文字列の"50"と数値の50が一致する
        if (Type(actual) != Type(expected) || !(actual == expected)) {
            throw Error("期待値: " this.Describe(expected) " / 実際の値: " this.Describe(actual), -1)
        }
    }

    ; actionの実行で発生したエラーを返す(発生しない場合は失敗にする)
    static Throws(action) {
        try {
            action()
        } catch as e {
            return e
        }
        throw Error("エラーが発生しませんでした", -1)
    }

    static Describe(value) {
        return (value is Primitive ? '"' value '"' : "") "(" Type(value) ")"
    }
}
