;------------------------------------------------------------
; lib/MenuTheme.ahkのテスト
;------------------------------------------------------------
#Requires AutoHotkey v2.0

#Include %A_LineFile%\..\Assert.ahk
#Include %A_LineFile%\..\..\lib\MenuTheme.ahk
#Include %A_LineFile%\..\..\lib\Settings.ahk

class MenuThemeTest {
    static BeforeEach() {
        DirCreate(Settings.Dir)
    }

    static IsDark_lightの場合はfalseを返す() {
        IniWrite("light", Settings.Path, "General", "Theme")
        Assert.Equal(MenuTheme.IsDark(), false)
    }

    static IsDark_darkの場合はtrueを返す() {
        IniWrite("dark", Settings.Path, "General", "Theme")
        Assert.Equal(MenuTheme.IsDark(), true)
    }

    static IsDark_使用できない値の場合はsystemとして扱う() {
        IniWrite("system", Settings.Path, "General", "Theme")
        expected := MenuTheme.IsDark()
        IniWrite("blue", Settings.Path, "General", "Theme")
        Assert.Equal(MenuTheme.IsDark(), expected)
    }
}
