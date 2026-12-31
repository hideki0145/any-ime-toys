;------------------------------------------------------------
; 各機能の設定の既定値のテスト
;------------------------------------------------------------
#Requires AutoHotkey v2.0

#Include %A_LineFile%\..\Assert.ahk
#Include %A_LineFile%\..\..\features\AltIme.ahk
#Include %A_LineFile%\..\..\features\ChatterCancel.ahk
#Include %A_LineFile%\..\..\features\Launcher.ahk
#Include %A_LineFile%\..\..\features\VimIme.ahk
#Include %A_LineFile%\..\..\lib\I18n.ahk
#Include %A_LineFile%\..\..\lib\MenuTheme.ahk
#Include %A_LineFile%\..\..\lib\Settings.ahk

class DefaultSettingsTest {
    static 既定値はREADMEの設定例と一致する() {
        readme := FileRead(A_LineFile "\..\..\README.md", "UTF-8")
        RegExMatch(readme, "s)``````ini\R(.+?)``````", &example)
        DirCreate(Settings.Dir)
        examplePath := Settings.Dir "\README.ini"
        FileAppend(example[1], examplePath, "UTF-16")
        for target in [I18n, MenuTheme, AltIme, VimIme, ChatterCancel, Launcher] {
            target.WriteDefaultSettings()
        }
        for section in ["General", "AltIme", "VimIme", "ChatterCancel", "Launcher"] {
            Assert.Equal(IniRead(Settings.Path, section), IniRead(examplePath, section))
        }
    }
}
