;------------------------------------------------------------
; 画面の文言の取得
;
; 言語は設定ファイルでja/en/systemのいずれかを指定する(既定はsystem)
;------------------------------------------------------------
#Requires AutoHotkey v2.0

#Include %A_LineFile%\..\Settings.ahk
#Include %A_LineFile%\..\..\locales\Ja.ahk
#Include %A_LineFile%\..\..\locales\En.ahk

class I18n {
    static Section := "General"
    static DefaultLanguage := "system"

    static Locales := Map("ja", LocaleJa, "en", LocaleEn)
    static Locale := LocaleJa

    static Start() {
        this.Locale := this.GetLocale()
    }

    ; 設定ファイルに存在しない項目を既定値で書き込む
    static WriteDefaultSettings() {
        Settings.WriteIfMissing(this.Section, "Language", this.DefaultLanguage)
    }

    ; 文言を返す
    ;   name    文言の名前
    ;   values  文言の{1}や{2}に入れる値
    static T(name, values*) {
        return Format(this.Locale.%name%, values*)
    }

    static GetLocale() {
        language := StrLower(Settings.ReadString(this.Section, "Language", this.DefaultLanguage))
        if (!this.Locales.Has(language)) {
            language := this.IsWindowsJapanese() ? "ja" : "en"
        }
        return this.Locales[language]
    }

    ; Windowsの表示言語が日本語かどうか
    static IsWindowsJapanese() {
        ; 下位10ビットが言語を表す。LANG_JAPANESE(0x11)
        return (DllCall("GetUserDefaultUILanguage", "UShort") & 0x3FF) = 0x11
    }
}
