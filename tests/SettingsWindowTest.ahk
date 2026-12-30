;------------------------------------------------------------
; lib/SettingsWindow.ahkのテスト
;------------------------------------------------------------
#Requires AutoHotkey v2.0

#Include %A_LineFile%\..\Assert.ahk
#Include %A_LineFile%\..\..\lib\Settings.ahk
#Include %A_LineFile%\..\..\lib\SettingsWindow.ahk

class SettingsWindowTest {
    static Save_変更した項目のみを保存し他の行は変更しない() {
        before := "[General]`r`nLanguage=ja`r`n[LauncherMenu]`r`n;メモ=C:\Memo.txt`r`n-=`r`n資料=`"C:\App.exe`" `"C:\資料.txt`"`r`n"
        DirCreate(Settings.Dir)
        FileAppend(before, Settings.Path, "UTF-16")
        SettingsWindow.CreateWindow("", [])
        ; Language
        SettingsWindow.Window["ComboBox1"].Choose("English")
        Assert.Equal(SettingsWindow.Save(), true)
        Assert.Equal(FileRead(Settings.Path, "UTF-16"), StrReplace(before, "Language=ja", "Language=en"))
        SettingsWindow.Close()
    }

    static FindInvalidKeys_使用できないキーのみを返す() {
        Assert.Equal(SettingsWindow.FindInvalidKeys("Esc, ^[,NoSuchKey,,^NoSuchKey2"), "`nNoSuchKey`n^NoSuchKey2")
    }
}
