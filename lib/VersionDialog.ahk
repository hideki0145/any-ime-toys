;------------------------------------------------------------
; バージョン情報のダイアログ
;
; Windowsのタスクダイアログで表示し、内容をクリップボードにコピーできる
;------------------------------------------------------------
#Requires AutoHotkey v2.0

#Include %A_LineFile%\..\BuildInfo.ahk

class VersionDialog {
    static CopyButtonId := 100

    ; SM_CXICON(11) 及び SM_CXSMICON(49)
    static LargeIcon := this.LoadIcon(SysGet(11))
    static SmallIcon := this.LoadIcon(SysGet(49))
    static Callback := CallbackCreate(ObjBindMethod(this, "OnNotify"), , 5)

    static Show(appName) {
        text := this.GetText()
        if (this.ShowTaskDialog(appName, text) = this.CopyButtonId) {
            A_Clipboard := text
        }
    }

    ; 値が空の項目は含めない
    static GetText() {
        items := [
            ["Version", BuildInfo.GetVersion()],
            ["Commit", BuildInfo.Commit],
            ["Date", BuildInfo.Date],
            ["AutoHotkey", A_AhkVersion],
            ["OS", "Windows " A_OSVersion]
        ]
        text := ""
        for item in items {
            if (item[2] != "") {
                text .= (text = "" ? "" : "`r`n") item[1] ": " item[2]
            }
        }
        return text
    }

    ; 押下されたボタンのIDを返す
    static ShowTaskDialog(title, text) {
        copyLabel := "コピー(&C)"

        ; TASKDIALOG_BUTTON 及び TASKDIALOGCONFIGは、パディングなしで詰めて配置する
        button := Buffer(4 + A_PtrSize)
        NumPut("Int", this.CopyButtonId, "Ptr", StrPtr(copyLabel), button)

        config := Buffer(32 + 16 * A_PtrSize, 0)
        NumPut("UInt", config.Size, config)
        ; TDF_ALLOW_DIALOG_CANCELLATION(0x8) | TDF_SIZE_TO_CONTENT(0x1000000)、TDCBF_OK_BUTTON(0x1)
        pos := NumPut("UInt", 0x1000008, "UInt", 0x1, config, 4 + 2 * A_PtrSize)
        ; TD_INFORMATION_ICON(0xFFFD)
        pos := NumPut("Ptr", StrPtr(title), "Ptr", 0xFFFD, "Ptr", StrPtr(title), "Ptr", StrPtr(text), pos)
        NumPut("UInt", 1, "Ptr", button.Ptr, pos)
        NumPut("Ptr", this.Callback, config, 28 + 14 * A_PtrSize)

        DllCall("comctl32\TaskDialogIndirect", "Ptr", config, "Int*", &pressed := 0, "Ptr", 0, "Ptr", 0, "HRESULT")
        return pressed
    }

    ; タイトルバーとタスクバーのアイコンを設定する
    static OnNotify(hwnd, notification, _wParam, _lParam, _data) {
        ; TDN_CREATED(0)
        if (notification = 0) {
            ; WM_SETICON(0x80)のICON_SMALL(0) 及び ICON_BIG(1)
            SendMessage(0x80, 0, this.SmallIcon, hwnd)
            SendMessage(0x80, 1, this.LargeIcon, hwnd)
        }
        return 0
    }

    static LoadIcon(size) {
        path := A_IsCompiled ? A_ScriptFullPath : A_ScriptDir "\images\AnyImeToys.ico"
        return LoadPicture(path, "Icon1 w" size " h" size, &_imageType)
    }
}
