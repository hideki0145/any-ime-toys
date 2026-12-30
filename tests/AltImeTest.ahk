;------------------------------------------------------------
; features/AltIme.ahkのテスト
;------------------------------------------------------------
#Requires AutoHotkey v2.0

#Include %A_LineFile%\..\Assert.ahk
#Include %A_LineFile%\..\..\features\AltIme.ahk
#Include %A_LineFile%\..\..\lib\Ime.ahk

class AltImeTest {
    static BeforeEach() {
        FakeAltIme.ResetCombinedState()
        FakeAltIme.LongPressTime := 1000
        FakeAltIme.OtherKeyPressed := false
        FakeAltIme.PriorKeyIsAlt := true
        FakeAltIme.ExcludedActive := false
        FakeAltIme.ImeCalls := ""
        ; テストを実行しているPCのIMEを切り替えないように、呼び出しの記録に置き換える
        Ime.DefineProp("SetOpen", { Call: (_, isOpen) => FakeAltIme.ImeCalls .= isOpen ? "ON " : "OFF " })
    }

    static 左Altを単独で押下するとIMEをOFFにする() {
        FakeAltIme.OnAltDown("L")
        FakeAltIme.OnAltUp("L")
        Assert.Equal(FakeAltIme.ImeCalls, "OFF ")
    }

    static 右Altを単独で押下するとIMEをONにする() {
        FakeAltIme.OnAltDown("R")
        FakeAltIme.OnAltUp("R")
        Assert.Equal(FakeAltIme.ImeCalls, "ON ")
    }

    static Altの後に他のキーを押下した場合は切り替えない() {
        FakeAltIme.OnAltDown("L")
        FakeAltIme.PriorKeyIsAlt := false
        FakeAltIme.OnAltUp("L")
        Assert.Equal(FakeAltIme.ImeCalls, "")
    }

    static 他のキーを先に押下していた場合は切り替えない() {
        FakeAltIme.OtherKeyPressed := true
        FakeAltIme.OnAltDown("L")
        FakeAltIme.OnAltUp("L")
        Assert.Equal(FakeAltIme.ImeCalls, "")
    }

    static マウス操作と組み合わせた場合はキーリピートの後も切り替えない() {
        FakeAltIme.OnAltDown("L")
        FakeAltIme.LAltCombined := true
        FakeAltIme.OnAltDown("L")
        FakeAltIme.OnAltUp("L")
        Assert.Equal(FakeAltIme.ImeCalls, "")
    }

    static 長押しした場合は切り替えない() {
        FakeAltIme.OnAltDown("L")
        FakeAltIme.LAltFirstDownTick -= 1001
        FakeAltIme.OnAltUp("L")
        Assert.Equal(FakeAltIme.ImeCalls, "")
    }

    static LongPressTimeが0の場合は長押ししても切り替える() {
        FakeAltIme.LongPressTime := 0
        FakeAltIme.OnAltDown("L")
        FakeAltIme.LAltFirstDownTick -= 1001
        FakeAltIme.OnAltUp("L")
        Assert.Equal(FakeAltIme.ImeCalls, "OFF ")
    }

    static 除外アプリで押下した場合は別のアプリで離しても切り替えない() {
        FakeAltIme.ExcludedActive := true
        FakeAltIme.OnAltDown("L")
        FakeAltIme.ExcludedActive := false
        FakeAltIme.OnAltUp("L")
        Assert.Equal(FakeAltIme.ImeCalls, "")
    }

    static 除外アプリで離した場合は切り替えない() {
        FakeAltIme.OnAltDown("L")
        FakeAltIme.ExcludedActive := true
        FakeAltIme.OnAltUp("L")
        Assert.Equal(FakeAltIme.ImeCalls, "")
    }
}

; キーボードとウィンドウの状態を、テストで指定した値に置き換える
class FakeAltIme extends AltIme {
    static OtherKeyPressed := false
    static PriorKeyIsAlt := true
    static ExcludedActive := false
    static ImeCalls := ""

    static IsOtherKeyPressed(_otherAlt) => this.OtherKeyPressed
    static IsPriorKeyAlt(_alt) => this.PriorKeyIsAlt
    static IsExcludedActive() => this.ExcludedActive
    static MaskMenuActivation() {
    }
}
