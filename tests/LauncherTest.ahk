;------------------------------------------------------------
; features/Launcher.ahkのテスト
;------------------------------------------------------------
#Requires AutoHotkey v2.0

#Include %A_LineFile%\..\Assert.ahk
#Include %A_LineFile%\..\..\features\Launcher.ahk
#Include %A_LineFile%\..\..\lib\MenuPainter.ahk
#Include %A_LineFile%\..\..\lib\Settings.ahk

class LauncherTest {
    static BeforeEach() {
        DirCreate(Settings.Dir)
        FakeLauncher.RootMenu := Menu()
    }

    static ParseTarget_引用符がない場合は空白を含めて全体をパスにする() {
        target := Launcher.ParseTarget("C:\Path To\File.txt")
        Assert.Equal(target.Path, "C:\Path To\File.txt")
        Assert.Equal(target.Arguments, "")
        Assert.Equal(target.Icon, "")
    }

    static ParseTarget_引用符で囲んだパスの後ろを引数にする() {
        target := Launcher.ParseTarget('"C:\App.exe" "C:\File.txt"')
        Assert.Equal(target.Path, "C:\App.exe")
        Assert.Equal(target.Arguments, '"C:\File.txt"')
    }

    static ParseTarget_縦線の後ろをアイコンのパスにする() {
        target := Launcher.ParseTarget("C:\Folder | C:\Icon.ico")
        Assert.Equal(target.Path, "C:\Folder")
        Assert.Equal(target.Icon, "C:\Icon.ico")
    }

    static ParseTarget_引数とアイコンを両方指定できる() {
        target := Launcher.ParseTarget('"C:\App.exe" "C:\File.txt" | "C:\Icon.ico"')
        Assert.Equal(target.Path, "C:\App.exe")
        Assert.Equal(target.Arguments, '"C:\File.txt"')
        Assert.Equal(target.Icon, "C:\Icon.ico")
    }

    static ParseTarget_引用符の中にある縦線は区切りにしない() {
        target := Launcher.ParseTarget('"C:\App.exe" "a | b"')
        Assert.Equal(target.Arguments, '"a | b"')
        Assert.Equal(target.Icon, "")
    }

    static ParseTarget_環境変数を展開する() {
        target := Launcher.ParseTarget("%SystemRoot%\notepad.exe")
        Assert.Equal(target.Path, EnvGet("SystemRoot") "\notepad.exe")
    }

    static Start_項目と区切り線とサブメニューを登録した順に並べる() {
        IniWrite("[LauncherMenu.Sub]", Settings.Path, "LauncherMenu", "サブ")
        IniWrite("", Settings.Path, "LauncherMenu", "-")
        IniWrite("C:\A.txt", Settings.Path, "LauncherMenu", "項目A")
        IniWrite("C:\B.txt", Settings.Path, "LauncherMenu.Sub", "項目B")
        FakeLauncher.Start()
        Assert.Equal(FakeLauncher.GetMenuText(), "サブ[項目B], -, 項目A")
    }

    static Start_位置を指定していないサブメニューは区切り線を付けて末尾に置く() {
        IniWrite("C:\B.txt", Settings.Path, "LauncherMenu.Sub", "項目B")
        IniWrite("C:\A.txt", Settings.Path, "LauncherMenu", "項目A")
        FakeLauncher.Start()
        Assert.Equal(FakeLauncher.GetMenuText(), "項目A, -, Sub[項目B]")
    }
}

class FakeLauncher extends Launcher {
    ; メニューの項目を「項目A, -, サブ[項目B]」の形式で返す
    static GetMenuText(menuHandle := this.RootMenu.Handle) {
        text := ""
        loop DllCall("GetMenuItemCount", "Ptr", menuHandle) {
            ; MENUITEMINFO構造体
            info := Buffer(16 + 8 * A_PtrSize, 0)
            ; MIIM_DATA(0x20) | MIIM_SUBMENU(0x4)
            NumPut("UInt", info.Size, "UInt", 0x24, info)
            DllCall("GetMenuItemInfoW", "Ptr", menuHandle, "UInt", A_Index - 1, "Int", true, "Ptr", info)
            label := MenuPainter.Items[NumGet(info, 16 + 4 * A_PtrSize, "Ptr")].Label
            submenu := NumGet(info, 16 + A_PtrSize, "Ptr")
            text .= (A_Index = 1 ? "" : ", ") (label = "" ? "-" : label) (submenu ? "[" this.GetMenuText(submenu) "]" : "")
        }
        return text
    }
}
