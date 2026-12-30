;------------------------------------------------------------
; 画面の文言の取得
;------------------------------------------------------------
#Requires AutoHotkey v2.0

#Include %A_LineFile%\..\..\locales\Ja.ahk

class I18n {
    static Locale := LocaleJa

    ; 文言を返す
    ;   name    文言の名前
    ;   values  文言の{1}や{2}に入れる値
    static T(name, values*) {
        return Format(this.Locale.%name%, values*)
    }
}
