;------------------------------------------------------------
; lib/Startup.ahkのテスト
;------------------------------------------------------------
#Requires AutoHotkey v2.0

#Include %A_LineFile%\..\Assert.ahk
#Include %A_LineFile%\..\..\lib\Startup.ahk

class StartupTest {
    static BeforeEach() {
        FakeStartup.DeleteTestKey()
    }

    static AfterEach() {
        FakeStartup.DeleteTestKey()
    }

    static 登録すると登録済みになり解除すると未登録になる() {
        Assert.Equal(FakeStartup.IsRegistered(), false)
        FakeStartup.Register()
        Assert.Equal(FakeStartup.IsRegistered(), true)
        FakeStartup.Unregister()
        Assert.Equal(FakeStartup.IsRegistered(), false)
    }

    static 別の場所のexeが登録されている場合は未登録として扱う() {
        RegWrite('"C:\Other\AnyImeToys.exe"', "REG_SZ", FakeStartup.RunKey, FakeStartup.ValueName)
        Assert.Equal(FakeStartup.IsRegistered(), false)
    }

    static タスクマネージャーで有効にされている場合のみ登録済みとして扱う() {
        FakeStartup.Register()
        FakeStartup.WriteApproved("02")
        Assert.Equal(FakeStartup.IsRegistered(), true)
        FakeStartup.WriteApproved("03")
        Assert.Equal(FakeStartup.IsRegistered(), false)
    }

    static 登録し直すとタスクマネージャーでの無効を解除する() {
        FakeStartup.WriteApproved("03")
        FakeStartup.Register()
        Assert.Equal(FakeStartup.IsRegistered(), true)
    }
}

; 実際のスタートアップの登録を変更しないように、テスト専用のキーに置き換える
class FakeStartup extends Startup {
    static TestKey := "HKCU\Software\AnyImeToysTests"
    static RunKey := this.TestKey "\Run"
    static ApprovedKey := this.TestKey "\Approved"

    ;   firstByte  02:有効 / 03:無効
    static WriteApproved(firstByte) {
        RegWrite(firstByte "0000000000000000000000", "REG_BINARY", this.ApprovedKey, this.ValueName)
    }

    static DeleteTestKey() {
        ; キーが存在しない場合はエラーが発生する
        try {
            RegDeleteKey(this.TestKey)
        }
    }
}
