;------------------------------------------------------------
; lib/I18n.ahkと文言ファイルのテスト
;------------------------------------------------------------
#Requires AutoHotkey v2.0

#Include %A_LineFile%\..\Assert.ahk
#Include %A_LineFile%\..\..\lib\I18n.ahk
#Include %A_LineFile%\..\..\lib\Settings.ahk

class I18nTest {
    static BeforeEach() {
        DirCreate(Settings.Dir)
    }

    static GetLocale_設定した言語の文言を返す() {
        IniWrite("ja", Settings.Path, "General", "Language")
        Assert.Equal(I18n.GetLocale().Exit, "終了")
        IniWrite("en", Settings.Path, "General", "Language")
        Assert.Equal(I18n.GetLocale().Exit, "Exit")
    }

    static GetLocale_使用できない値の場合はsystemとして扱う() {
        IniWrite("system", Settings.Path, "General", "Language")
        expected := I18n.GetLocale().Exit
        IniWrite("xx", Settings.Path, "General", "Language")
        Assert.Equal(I18n.GetLocale().Exit, expected)
    }

    static 文言の名前と値を入れる位置は日本語と英語で一致する() {
        Assert.Equal(LocaleFiles.GetNames(LocaleEn, true), LocaleFiles.GetNames(LocaleJa, true))
    }

    static コードで使う文言の名前は文言ファイルと一致する() {
        Assert.Equal(LocaleFiles.GetUsedNames(), LocaleFiles.GetNames(LocaleJa))
    }
}

class LocaleFiles {
    ; 文言の名前の一覧を返す
    ;   withPlaceholders  trueの場合は、文言に含まれる{1}や{2}も付ける
    static GetNames(locale, withPlaceholders := false) {
        names := Map()
        for name, text in locale.OwnProps() {
            if (!(text is String)) {
                continue
            }
            placeholders := ""
            loop 9 {
                if (withPlaceholders && InStr(text, "{" A_Index "}")) {
                    placeholders .= " {" A_Index "}"
                }
            }
            names[name placeholders] := true
        }
        return this.Join(names)
    }

    ; libとfeaturesのコードでI18n.Tに渡している名前の一覧を返す
    static GetUsedNames() {
        names := Map()
        for folder in ["lib", "features"] {
            loop files A_LineFile "\..\..\" folder "\*.ahk" {
                code := FileRead(A_LoopFileFullPath, "UTF-8")
                pos := 1
                while (pos := RegExMatch(code, 'I18n\.T\("(\w+)"', &match, pos)) {
                    names[match[1]] := true
                    pos += match.Len
                }
            }
        }
        return this.Join(names)
    }

    static Join(names) {
        text := ""
        for name in names {
            text .= name "`n"
        }
        return text
    }
}
