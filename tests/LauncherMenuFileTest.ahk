;------------------------------------------------------------
; lib/LauncherMenuFile.ahkのテスト
;------------------------------------------------------------
#Requires AutoHotkey v2.0

#Include %A_LineFile%\..\Assert.ahk
#Include %A_LineFile%\..\..\lib\LauncherMenuFile.ahk
#Include %A_LineFile%\..\..\lib\Settings.ahk

class LauncherMenuFileTest {
    static Write_並べ替えた行以外は変更しない() {
        SettingsFile.Write("
        (
            ; メモ
            [General]
            Theme=dark

            [LauncherMenu]
            ;旧資料=C:\旧資料.txt
            資料 = "C:\App.exe" "C:\資料.txt" | C:\App.ico
            -=

            フォルダ=[LauncherMenu.フォルダ]
            [Launcher]
            OpenKeys=^!l
            [LauncherMenu.フォルダ]
            サンプル=%USERPROFILE%\
            -=
        )")
        launcherMenu := LauncherMenuFile.Read()
        ; 資料を区切り線の下へ移す
        entries := launcherMenu.Root.Entries
        entries.InsertAt(3, entries.RemoveAt(2))
        LauncherMenuFile.Write(launcherMenu)
        SettingsFile.AssertEqual("
        (
            ; メモ
            [General]
            Theme=dark

            [LauncherMenu]
            ;旧資料=C:\旧資料.txt
            -=
            資料 = "C:\App.exe" "C:\資料.txt" | C:\App.ico

            フォルダ=[LauncherMenu.フォルダ]
            [Launcher]
            OpenKeys=^!l
            [LauncherMenu.フォルダ]
            サンプル=%USERPROFILE%\
            -=
        )")
    }

    static Write_削除したサブメニューのセクションも削除する() {
        SettingsFile.Write("[LauncherMenu]`nA=C:\A`nB=[LauncherMenu.B]`n[LauncherMenu.B]`nC=C:\C`n[Launcher]`nOpenKeys=")
        launcherMenu := LauncherMenuFile.Read()
        launcherMenu.Root.Entries.Pop()
        LauncherMenuFile.Write(launcherMenu)
        SettingsFile.AssertEqual("[LauncherMenu]`nA=C:\A`n[Launcher]`nOpenKeys=")
    }

    static Write_位置を指定していないサブメニューは並べ替えると位置を書き込む() {
        SettingsFile.Write("[LauncherMenu]`nA=C:\A`n[LauncherMenu.B]`nC=C:\C")
        launcherMenu := LauncherMenuFile.Read()
        entries := launcherMenu.Root.Entries
        Assert.Equal(LauncherMenuFile.IsChanged(launcherMenu), false)
        entries.InsertAt(1, entries.Pop())
        LauncherMenuFile.Write(launcherMenu)
        SettingsFile.AssertEqual("[LauncherMenu]`nB=[LauncherMenu.B]`nA=C:\A`n-=`n[LauncherMenu.B]`nC=C:\C")
    }

    static Write_読み込んだ後に設定ファイルで編集された場合は上書きしない() {
        SettingsFile.Write("[LauncherMenu]`nA=C:\A")
        launcherMenu := LauncherMenuFile.Read()
        launcherMenu.Root.Entries.Pop()
        SettingsFile.Write("[LauncherMenu]`nA=C:\A`nB=C:\B")
        Assert.Throws(() => LauncherMenuFile.Write(launcherMenu))
        SettingsFile.AssertEqual("[LauncherMenu]`nA=C:\A`nB=C:\B")
    }

    static Write_保存前の内容を残す() {
        SettingsFile.Write("[LauncherMenu]`nA=C:\A")
        launcherMenu := LauncherMenuFile.Read()
        launcherMenu.Root.Entries.Pop()
        LauncherMenuFile.Write(launcherMenu)
        Assert.Equal(FileRead(Settings.Path ".bak", "UTF-16"), "[LauncherMenu]`r`nA=C:\A`r`n")
    }

    static Write_追加した項目とサブメニューを書き込む() {
        SettingsFile.Write("[LauncherMenu]`nB=[LauncherMenu.B]`n[LauncherMenu.B]`nC=C:\C")
        launcherMenu := LauncherMenuFile.Read()
        ; 同じ表示名のサブメニューは、別のセクションにする
        submenu := LauncherMenuFile.CreateSubmenu(launcherMenu, "B")
        submenu.Submenu.Entries.Push(LauncherMenuFile.CreateItem("D", "C:\D"))
        launcherMenu.Root.Entries.Push(LauncherMenuFile.CreateSeparator(), submenu)
        LauncherMenuFile.Write(launcherMenu)
        SettingsFile.AssertEqual("[LauncherMenu]`nB=[LauncherMenu.B]`n-=`nB=[LauncherMenu.B_2]`n[LauncherMenu.B]`nC=C:\C`n[LauncherMenu.B_2]`nD=C:\D")
    }

    static JoinTarget_SplitTargetで分割する前の形式に戻す() {
        for value in ["C:\Path To\File.txt", '"C:\App.exe" "a | b"', "C:\Folder | C:\Icon.ico", '"C:\App.exe" "C:\File.txt" | C:\Icon.ico'] {
            Assert.Equal(LauncherMenuFile.JoinTarget(LauncherMenuFile.SplitTarget(value)), value)
        }
    }

    static JoinTarget_元に戻せない文字を含む場合は空文字を返す() {
        Assert.Equal(LauncherMenuFile.JoinTarget({ Path: "C:\App.exe", Arguments: "a | b", Icon: "" }), "")
        Assert.Equal(LauncherMenuFile.JoinTarget({ Path: "[LauncherMenu.A]", Arguments: "", Icon: "" }), "")
    }
}

class SettingsFile {
    ;   text  改行を`nで区切った内容(最後の改行は省略する)
    static Write(text) {
        DirCreate(Settings.Dir)
        output := FileOpen(Settings.Path, "w", "UTF-16")
        output.Write(this.AddLineEnds(text))
        output.Close()
    }

    static AssertEqual(text) {
        Assert.Equal(FileRead(Settings.Path, "UTF-16"), this.AddLineEnds(text))
    }

    static AddLineEnds(text) {
        return StrReplace(text "`n", "`n", "`r`n")
    }
}
