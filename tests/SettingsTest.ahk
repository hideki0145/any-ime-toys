;------------------------------------------------------------
; lib/Settings.ahkのテスト
;------------------------------------------------------------
#Requires AutoHotkey v2.0

#Include %A_LineFile%\..\Assert.ahk
#Include %A_LineFile%\..\..\lib\Settings.ahk

class SettingsTest {
    static BeforeEach() {
        DirCreate(Settings.Dir)
    }

    static ReadBool_項目が存在しない場合は既定値を返す() {
        Assert.Equal(Settings.ReadBool("Test", "Enabled", true), true)
        Assert.Equal(Settings.ReadBool("Test", "Enabled", false), false)
    }

    static ReadBool_1の場合のみtrueを返す() {
        IniWrite("1", Settings.Path, "Test", "One")
        IniWrite("0", Settings.Path, "Test", "Zero")
        IniWrite("true", Settings.Path, "Test", "Text")
        Assert.Equal(Settings.ReadBool("Test", "One", false), true)
        Assert.Equal(Settings.ReadBool("Test", "Zero", true), false)
        Assert.Equal(Settings.ReadBool("Test", "Text", true), false)
    }

    static ReadString_値が空の場合は既定値ではなく空文字を返す() {
        IniWrite("", Settings.Path, "Test", "TargetApps")
        Assert.Equal(Settings.ReadString("Test", "TargetApps", "Code.exe"), "")
    }

    static ReadInteger_整数を数値で返す() {
        IniWrite("80", Settings.Path, "Test", "Time")
        Assert.Equal(Settings.ReadInteger("Test", "Time", 50), 80)
    }

    static ReadInteger_整数でない場合は既定値を返す() {
        IniWrite("80ms", Settings.Path, "Test", "Text")
        IniWrite("", Settings.Path, "Test", "Empty")
        Assert.Equal(Settings.ReadInteger("Test", "Text", 50), 50)
        Assert.Equal(Settings.ReadInteger("Test", "Empty", 50), 50)
    }

    static ReadSection_ファイル内の順に引用符を残して返す() {
        IniWrite('"C:\App.exe" "C:\File.txt"', Settings.Path, "Test", "ファイルB")
        IniWrite("C:\Folder", Settings.Path, "Test", "フォルダA")
        entries := Settings.ReadSection("Test")
        Assert.Equal(entries.Length, 2)
        Assert.Equal(entries[1].Key, "ファイルB")
        Assert.Equal(entries[1].Value, '"C:\App.exe" "C:\File.txt"')
        Assert.Equal(entries[2].Key, "フォルダA")
        Assert.Equal(entries[2].Value, "C:\Folder")
    }

    static WriteIfMissing_フォルダが存在しない場合は作成して書き込む() {
        DirDelete(Settings.Dir)
        Settings.WriteIfMissing("Test", "Time", 50)
        Assert.Equal(IniRead(Settings.Path, "Test", "Time"), "50")
    }

    static WriteIfMissing_既に存在する値は上書きしない() {
        IniWrite("80", Settings.Path, "Test", "Time")
        Settings.WriteIfMissing("Test", "Time", 50)
        Assert.Equal(IniRead(Settings.Path, "Test", "Time"), "80")
    }
}
