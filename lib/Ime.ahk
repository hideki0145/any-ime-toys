;------------------------------------------------------------
; IMEの制御
;
; 参考:
;   https://learn.microsoft.com/windows/win32/api/imm/nf-imm-immgetdefaultimewnd
;   https://learn.microsoft.com/windows/win32/intl/wm-ime-control
;   https://learn.microsoft.com/previous-versions/windows/embedded/ms905969(v=msdn.10)
;------------------------------------------------------------
#Requires AutoHotkey v2.0

class Ime {
    ; 入力先のIMEをON(true) 又は OFF(false)にする
    ;   戻り値  成功:true / 失敗:false
    static SetOpen(isOpen) {
        static WM_IME_CONTROL := 0x283
        static IMC_SETOPENSTATUS := 0x6
        static SMTO_ABORTIFHUNG := 0x2
        ; 待っている間は#HotIfを判定できないため、LowLevelHooksTimeoutの既定値(300ミリ秒)より短くする
        static TIMEOUT_MS := 200

        imeWindow := DllCall("imm32\ImmGetDefaultIMEWnd", "Ptr", this.GetTargetWindow(), "Ptr")
        if (!imeWindow) {
            return false
        }
        responded := DllCall("SendMessageTimeoutW", "Ptr", imeWindow, "UInt", WM_IME_CONTROL, "UPtr", IMC_SETOPENSTATUS, "Ptr", isOpen,
            "UInt", SMTO_ABORTIFHUNG, "UInt", TIMEOUT_MS, "UPtr*", &result := 0, "Ptr")
        ; IMC_SETOPENSTATUSは、成功すると0を返す
        return responded && result = 0
    }

    ; フォーカスのあるコントロールを返す(取得できない場合はアクティブウィンドウ)
    static GetTargetWindow() {
        ; GUITHREADINFO構造体
        info := Buffer(24 + A_PtrSize * 6, 0)
        NumPut("UInt", info.Size, info)
        ; スレッドIDに0を指定すると、最前面のウィンドウのスレッドが対象になる
        if (DllCall("GetGUIThreadInfo", "UInt", 0, "Ptr", info)) {
            focusedControl := NumGet(info, 8 + A_PtrSize, "Ptr")
            if (focusedControl) {
                return focusedControl
            }
        }
        return WinExist("A")
    }
}
