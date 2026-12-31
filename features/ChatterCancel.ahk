;------------------------------------------------------------
; ChatterCancel: キーボードのチャタリングによる入力を破棄
;
; 同じキーを前回押下してから一定時間未満で再び押下した場合に、その押下を破棄する
; 間に別のキーを押下した場合 及び キーリピートは破棄しない
; 修飾キー 及び ソフトウェアが送信したキーは対象にしない
;------------------------------------------------------------
#Requires AutoHotkey v2.0

#Include %A_LineFile%\..\..\lib\ChatterLog.ahk
#Include %A_LineFile%\..\..\lib\I18n.ahk
#Include %A_LineFile%\..\..\lib\Settings.ahk

class ChatterCancel {
    static Name := "ChatterCancel"
    static Enabled := false

    ; 前回の押下からこの時間(ミリ秒)未満の押下をチャタリングとみなす
    static DefaultDownUpDownTime := 50
    static DownUpDownTime := 0

    static LogChatter := false
    static DefaultLogMax := 1000

    ; 破棄するとキーを押下したままでも離した状態になるため、判定しないキーの仮想キーコード
    ; LWin/RWin/LShift/RShift/LCtrl/RCtrl/LAlt/RAlt
    static ModifierKeys := Map(0x5B, 1, 0x5C, 1, 0xA0, 1, 0xA1, 1, 0xA2, 1, 0xA3, 1, 0xA4, 1, 0xA5, 1)

    ; 仮想キーコードごとの押下状態
    static KeyStates := Map()

    ; 最後に押下したキーの仮想キーコード
    static LastDownKey := 0

    static Hook := 0
    static HookCallback := CallbackCreate(ObjBindMethod(this, "OnKeyboardEvent"), "Fast", 3)

    static Start() {
        this.DownUpDownTime := Settings.ReadInteger(this.Name, "DownUpDownTime", this.DefaultDownUpDownTime)
        this.LogChatter := Settings.ReadBool(this.Name, "LogChatter", true)
        ChatterLog.MaxCount := Settings.ReadInteger(this.Name, "LogMax", this.DefaultLogMax)
        this.Enabled := Settings.ReadBool(this.Name, "Enabled", false)
        this.UpdateHook()
    }

    ; 有効/無効を切り替えて設定ファイルに保存する
    static SetEnabled(value) {
        this.Enabled := value
        this.UpdateHook()
        Settings.WriteBool(this.Name, "Enabled", value)
    }

    ; 設定ファイルに存在しない項目を既定値で書き込む
    static WriteDefaultSettings() {
        Settings.WriteIfMissing(this.Name, "Enabled", "0")
        Settings.WriteIfMissing(this.Name, "DownUpDownTime", this.DefaultDownUpDownTime)
        Settings.WriteIfMissing(this.Name, "LogChatter", "1")
        Settings.WriteIfMissing(this.Name, "LogMax", this.DefaultLogMax)
    }

    ; 設定ウィンドウに項目を追加する
    static AddSettings(window) {
        window.AddCheck(I18n.T("EnableFeature", this.Name), this.Name, "Enabled", false)
        window.AddInteger(I18n.T("DownUpDownTimeLabel"), this.Name, "DownUpDownTime", this.DefaultDownUpDownTime, I18n.T("DownUpDownTimeHint"))
        window.AddCheck(I18n.T("LogChatterLabel"), this.Name, "LogChatter", true)
        window.AddInteger(I18n.T("LogMaxLabel"), this.Name, "LogMax", this.DefaultLogMax, I18n.T("LogMaxHint"))
    }

    ; 有効な場合のみキーボードフックを登録する
    static UpdateHook() {
        if (this.Hook) {
            DllCall("UnhookWindowsHookEx", "Ptr", this.Hook)
            this.Hook := 0
        }
        this.KeyStates.Clear()
        this.LastDownKey := 0
        if (!this.Enabled) {
            return
        }
        ; WH_KEYBOARD_LL(13)
        hModule := DllCall("GetModuleHandle", "Ptr", 0, "Ptr")
        this.Hook := DllCall("SetWindowsHookEx", "Int", 13, "Ptr", this.HookCallback, "Ptr", hModule, "UInt", 0, "Ptr")
        if (!this.Hook) {
            this.Enabled := false
            MsgBox(I18n.T("StartChatterCancelFailed"), "AnyImeToys", "Icon!")
        }
    }

    ; 0以外を返すとキーイベントを破棄する
    static OnKeyboardEvent(nCode, wParam, lParam) {
        if (nCode = 0 && !A_IsSuspended && this.ShouldDiscard(lParam)) {
            return 1
        }
        return DllCall("CallNextHookEx", "Ptr", 0, "Int", nCode, "Ptr", wParam, "Ptr", lParam, "Ptr")
    }

    ;   event  KBDLLHOOKSTRUCT構造体のアドレス
    static ShouldDiscard(event) {
        flags := NumGet(event, 8, "UInt")
        ; LLKHF_INJECTED(0x10)
        if (flags & 0x10) {
            return false
        }
        key := NumGet(event, 0, "UInt")
        ; LLKHF_UP(0x80)
        if (flags & 0x80) {
            if (this.KeyStates.Has(key)) {
                this.KeyStates[key].IsDown := false
            }
            return false
        }
        ; 処理が遅れても間隔が変わらないように、現在時刻ではなくイベントの発生時刻を使う
        return this.IsChatterOnDown(key, NumGet(event, 12, "UInt"))
    }

    ; 押下を記録し、チャタリングかどうかを判定する
    static IsChatterOnDown(key, time) {
        isSameKey := key = this.LastDownKey
        this.LastDownKey := key
        if (!this.KeyStates.Has(key)) {
            this.KeyStates[key] := { DownTime: time, IsDown: true, IsRepeat: false }
            return false
        }
        state := this.KeyStates[key]
        ; イベントの発生時刻は32ビットで一周する
        elapsed := (time - state.DownTime) & 0xFFFFFFFF
        wasRepeat := state.IsRepeat
        state.DownTime := time
        ; 離さずに続けて押下された場合はキーリピート
        state.IsRepeat := state.IsDown
        state.IsDown := true
        isChatter := isSameKey && !state.IsRepeat && !wasRepeat && elapsed < this.DownUpDownTime && !this.ModifierKeys.Has(key)
        if (isChatter && this.LogChatter) {
            ChatterLog.Add(key, elapsed)
        }
        return isChatter
    }
}
