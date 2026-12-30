;------------------------------------------------------------
; features/ChatterCancel.ahkのテスト
;------------------------------------------------------------
#Requires AutoHotkey v2.0

#Include %A_LineFile%\..\Assert.ahk
#Include %A_LineFile%\..\..\features\ChatterCancel.ahk

class ChatterCancelTest {
    static BeforeEach() {
        ChatterCancel.KeyStates.Clear()
        ChatterCancel.LastDownKey := 0
        ChatterCancel.DownUpDownTime := 50
        ChatterCancel.LogChatter := false
    }

    static 一定時間未満で再び押下した場合は破棄する() {
        Assert.Equal(KeyEvent.Down("a", 1000), false)
        Assert.Equal(KeyEvent.Up("a", 1010), false)
        Assert.Equal(KeyEvent.Down("a", 1049), true)
    }

    static 一定時間が経過してから押下した場合は破棄しない() {
        KeyEvent.Down("a", 1000)
        KeyEvent.Up("a", 1010)
        Assert.Equal(KeyEvent.Down("a", 1050), false)
    }

    static 間に別のキーを押下した場合は破棄しない() {
        KeyEvent.Down("a", 1000)
        KeyEvent.Up("a", 1010)
        KeyEvent.Down("b", 1020)
        KeyEvent.Up("b", 1030)
        Assert.Equal(KeyEvent.Down("a", 1040), false)
    }

    static キーリピートは破棄しない() {
        KeyEvent.Down("a", 1000)
        Assert.Equal(KeyEvent.Down("a", 1030), false)
        Assert.Equal(KeyEvent.Down("a", 1060), false)
    }

    static 修飾キーは破棄しない() {
        KeyEvent.Down("LShift", 1000)
        KeyEvent.Up("LShift", 1010)
        Assert.Equal(KeyEvent.Down("LShift", 1020), false)
    }

    static ソフトウェアが送信したキーは破棄しない() {
        KeyEvent.Down("a", 1000)
        KeyEvent.Up("a", 1010)
        ; LLKHF_INJECTED(0x10)
        Assert.Equal(KeyEvent.Send("a", 1020, 0x10), false)
    }

    static イベントの発生時刻が一周しても間隔を判定する() {
        KeyEvent.Down("a", 0xFFFFFFF0)
        KeyEvent.Up("a", 0xFFFFFFF8)
        Assert.Equal(KeyEvent.Down("a", 0x10), true)
    }
}

; キーボードフックが受け取るイベントを組み立てて、破棄するかどうかの判定に渡す
class KeyEvent {
    static Down(keyName, time) {
        return this.Send(keyName, time, 0)
    }

    static Up(keyName, time) {
        ; LLKHF_UP(0x80)
        return this.Send(keyName, time, 0x80)
    }

    static Send(keyName, time, flags) {
        ; KBDLLHOOKSTRUCT構造体
        event := Buffer(16 + A_PtrSize, 0)
        NumPut("UInt", GetKeyVK(keyName), "UInt", 0, "UInt", flags, "UInt", time, event)
        return ChatterCancel.ShouldDiscard(event)
    }
}
