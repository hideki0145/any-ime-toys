;------------------------------------------------------------
; タスクトレイのアイコンとメニュー
;
; 右クリックメニューでスタートアップへの登録/解除を切り替える
;------------------------------------------------------------
#Requires AutoHotkey v2.0

#Include %A_LineFile%\..\Startup.ahk

class TrayMenu {
    static AppName := "AnyImeToys"
    static StartupItem := "スタートアップに登録"

    static Start() {
        ; コンパイル済みの場合はexeのアイコンが使われる
        if (!A_IsCompiled) {
            TraySetIcon(A_ScriptDir "\images\AnyImeToys.ico")
        }
        A_IconTip := this.AppName

        tray := A_TrayMenu
        tray.Delete()
        tray.Add(this.StartupItem, ObjBindMethod(this, "ToggleStartup"))
        tray.Add()
        tray.Add("終了", (*) => ExitApp())
        this.UpdateStartupCheck()

        ; トレイアイコンの通知(AHK_NOTIFYICON)を受け取る
        OnMessage(0x404, ObjBindMethod(this, "OnTrayNotify"))
    }

    ; タスクマネージャーなどでの変更を反映するため、メニューを開く前に登録状態を確認する
    static OnTrayNotify(_wParam, lParam, _msg, _hwnd) {
        ; WM_RBUTTONUP(0x205)
        if (lParam = 0x205) {
            this.UpdateStartupCheck()
        }
    }

    static ToggleStartup(*) {
        try {
            if (Startup.IsRegistered()) {
                Startup.Unregister()
            } else {
                Startup.Register()
            }
        } catch as e {
            MsgBox("スタートアップの変更に失敗しました。`n" e.Message, this.AppName, "Icon!")
        }
        this.UpdateStartupCheck()
    }

    static UpdateStartupCheck() {
        if (Startup.IsRegistered()) {
            A_TrayMenu.Check(this.StartupItem)
        } else {
            A_TrayMenu.Uncheck(this.StartupItem)
        }
    }
}
