;------------------------------------------------------------
; features/Launcher.ahkのテスト
;------------------------------------------------------------
#Requires AutoHotkey v2.0

#Include %A_LineFile%\..\Assert.ahk
#Include %A_LineFile%\..\..\features\Launcher.ahk

class LauncherTest {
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
}
