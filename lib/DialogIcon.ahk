;------------------------------------------------------------
; ダイアログのアイコン
;
; ダイアログのタイトルバーとタスクバーに、アプリアイコンを表示する
;------------------------------------------------------------
#Requires AutoHotkey v2.0

class DialogIcon {
    ; SM_CXICON(11) 及び SM_CXSMICON(49)
    static LargeIcon := this.LoadIcon(SysGet(11))
    static SmallIcon := this.LoadIcon(SysGet(49))

    ; 以降に表示する全てのMsgBoxにアイコンを設定する
    static Start() {
        ; MsgBoxの表示直前の通知(WM_COMMNOTIFY)を受け取る
        OnMessage(0x44, ObjBindMethod(this, "OnMsgBox"))
    }

    static OnMsgBox(wParam, *) {
        ; AHK_DIALOG(1027)
        if (wParam != 1027) {
            return
        }
        ; 通知の時点では、MsgBoxがまだ表示されていない場合がある
        DetectHiddenWindows(true)
        hwnd := WinExist("ahk_class #32770 ahk_pid " ProcessExist())
        if (hwnd) {
            this.Set(hwnd)
        }
    }

    static Set(hwnd) {
        ; WM_SETICON(0x80)のICON_SMALL(0) 及び ICON_BIG(1)
        SendMessage(0x80, 0, this.SmallIcon, hwnd)
        SendMessage(0x80, 1, this.LargeIcon, hwnd)
    }

    static LoadIcon(size) {
        path := A_IsCompiled ? A_ScriptFullPath : A_ScriptDir "\images\AnyImeToys.ico"
        return LoadPicture(path, "Icon1 w" size " h" size, &_imageType)
    }
}
