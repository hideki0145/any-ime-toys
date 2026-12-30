;------------------------------------------------------------
; AltIme: AltキーアップイベントでIMEのON/OFFを実行
;
; 左AltキーアップイベントでIMEのOFF
; 右AltキーアップイベントでIMEのON
; Altを他のキー 又は マウス操作(ボタン/ホイール)と組み合わせて使った場合は切り替えない
; Altを長押しして離した場合は切り替えない
; 除外アプリがアクティブな場合は切り替えない
; 除外アプリは設定ファイルでexe名をカンマ区切りで指定する(既定はなし)
;------------------------------------------------------------
#Requires AutoHotkey v2.0

#Include %A_LineFile%\..\..\lib\I18n.ahk
#Include %A_LineFile%\..\..\lib\Ime.ahk
#Include %A_LineFile%\..\..\lib\Settings.ahk

class AltIme {
    static Name := "AltIme"
    static Enabled := false

    ; Altをマウス操作 又は 先に押下していたキーと組み合わせて使ったかどうか
    static LAltCombined := false
    static RAltCombined := false

    ; Altを押下した後に、外部から送信されたマスク用のキー(vkFF)を受け取ったかどうか
    static MaskKeyReceived := false

    ; キーリピートを判定するために、Altを最後に押下した時刻を記録する(0:押下していない)
    static LAltDownTick := 0
    static RAltDownTick := 0

    ; 前回の押下からこの時間(ミリ秒)以内の押下をキーリピートとみなす
    ; リピート開始までの時間(最大1秒)より長く、解放を検出できなかった場合(権限の高いウィンドウ上で離したなど)に押下状態が残り続けない長さにする
    static RepeatTimeout := 1500

    ; 長押しを判定するために、Altを最初に押下した時刻を記録する
    static LAltFirstDownTick := 0
    static RAltFirstDownTick := 0

    ; 最初の押下からこの時間(ミリ秒)を超えて離した場合は長押しとみなす(0:判定しない)
    static DefaultLongPressTime := 1000
    static LongPressTime := 0

    static DefaultExcludeApps := ""

    ; 除外アプリのウィンドウグループ名
    static ExcludeGroup := "AltImeExclude"

    ; 除外アプリが1つも指定されていない場合はfalse
    static HasExclude := false

    ; Altを押下した時点で押下されていれば、組み合わせとして扱うキー 及び マウスボタン
    static PrecedingKeys := ["LControl", "RControl", "LShift", "RShift", "LWin", "RWin", "LButton", "RButton", "MButton", "XButton1", "XButton2"]

    static ReleaseTimer := ObjBindMethod(this, "ReleaseAltStateAfterResume")

    static Start() {
        ; Windowsキー 又は Altキーのイベントをマスクするために使用するキーを副作用の少ないキーへ変更する
        A_MenuMaskKey := "vkFF"

        ; スリープ/復帰の通知(WM_POWERBROADCAST)を受け取る
        OnMessage(0x218, ObjBindMethod(this, "OnPowerBroadcast"))

        apps := Settings.ReadString(this.Name, "ExcludeApps", this.DefaultExcludeApps)
        for exe in StrSplit(apps, ",", " `t") {
            if (exe != "") {
                GroupAdd(this.ExcludeGroup, "ahk_exe " exe)
                this.HasExclude := true
            }
        }

        this.ResetCombinedState()
        this.Enabled := Settings.ReadBool(this.Name, "Enabled", true)
        this.LongPressTime := Settings.ReadInteger(this.Name, "LongPressTime", this.DefaultLongPressTime)
    }

    ; 有効/無効を切り替えて設定ファイルに保存する
    static SetEnabled(value) {
        this.ResetCombinedState()
        this.Enabled := value
        Settings.WriteBool(this.Name, "Enabled", value)
    }

    ; 設定ファイルに存在しない項目を既定値で書き込む
    static WriteDefaultSettings() {
        Settings.WriteIfMissing(this.Name, "Enabled", "1")
        Settings.WriteIfMissing(this.Name, "LongPressTime", this.DefaultLongPressTime)
        Settings.WriteIfMissing(this.Name, "ExcludeApps", this.DefaultExcludeApps)
    }

    ; 設定ウィンドウに項目を追加する
    static AddSettings(window) {
        window.AddCheck(I18n.T("EnableFeature", this.Name), this.Name, "Enabled", true)
        window.AddInteger(I18n.T("LongPressTimeLabel"), this.Name, "LongPressTime", this.DefaultLongPressTime, I18n.T("LongPressTimeHint"))
        window.AddString(I18n.T("ExcludeAppsLabel"), this.Name, "ExcludeApps", this.DefaultExcludeApps, I18n.T("ExcludeAppsHint"))
    }

    ; 除外アプリがない場合はウィンドウグループが作成されないため、判定しない
    static IsExcludedActive() {
        return this.HasExclude && WinActive("ahk_group " this.ExcludeGroup)
    }

    ; Altが物理的に押下されていれば、組み合わせて使ったことを記録する
    static MarkAsCombined() {
        if (GetKeyState("LAlt", "P")) {
            this.LAltCombined := true
        }
        if (GetKeyState("RAlt", "P")) {
            this.RAltCombined := true
        }
    }

    ; Altが物理的に押下されていて、まだ組み合わせとして記録していないかどうか
    ; ホイールを素早く回した場合などに、マウス操作のホットキーが連続して実行されないようにする
    static NeedsCombinedCheck() {
        return (GetKeyState("LAlt", "P") && !this.LAltCombined) || (GetKeyState("RAlt", "P") && !this.RAltCombined)
    }

    ; リモート操作では、操作する側で送信されたマスク用のキーも転送されることがある
    static OnMaskKeyReceived() {
        this.MaskKeyReceived := true
    }

    ; マスク用のキーには名前がないため、直前に押下したキーがマスク用のキーの場合はA_PriorKeyが空になる
    static IsPriorKeyAlt(alt) {
        return A_PriorKey = alt || (this.MaskKeyReceived && A_PriorKey = "")
    }

    static ResetCombinedState() {
        this.LAltCombined := false
        this.RAltCombined := false
        this.LAltDownTick := 0
        this.RAltDownTick := 0
    }

    ; 反対側のAlt 又は 他の修飾キー 及び マウスボタンが物理的に押下されているかどうか
    static IsOtherKeyPressed(otherAlt) {
        if (GetKeyState(otherAlt, "P")) {
            return true
        }
        for key in this.PrecedingKeys {
            if (GetKeyState(key, "P")) {
                return true
            }
        }
        return false
    }

    static IsRepeat(downTick) {
        return downTick != 0 && A_TickCount - downTick <= this.RepeatTimeout
    }

    static IsLongPress(firstDownTick) {
        return this.LongPressTime > 0 && A_TickCount - firstDownTick > this.LongPressTime
    }

    ; 最初の押下時のみ組み合わせ状態を初期化し、上部メニューがアクティブになるのを抑制する
    ; 先に押下していたキー 及び 反対側のAltとの組み合わせも検出する
    ; 除外アプリ上で押下した場合は、別のウィンドウへ移ってから離しても切り替えないように、組み合わせとして扱う
    static OnAltDown(side) {
        excluded := this.IsExcludedActive()
        this.MaskKeyReceived := false
        if (side = "L") {
            if (!this.IsRepeat(this.LAltDownTick)) {
                this.LAltFirstDownTick := A_TickCount
                this.LAltCombined := excluded || this.IsOtherKeyPressed("RAlt")
                if (GetKeyState("RAlt", "P")) {
                    this.RAltCombined := true
                }
            }
            this.LAltDownTick := A_TickCount
        } else {
            if (!this.IsRepeat(this.RAltDownTick)) {
                this.RAltFirstDownTick := A_TickCount
                this.RAltCombined := excluded || this.IsOtherKeyPressed("LAlt")
                if (GetKeyState("LAlt", "P")) {
                    this.LAltCombined := true
                }
            }
            this.RAltDownTick := A_TickCount
        }
        if (!excluded) {
            this.MaskMenuActivation()
        }
    }

    ; 除外アプリ上ではなく、長押しではない単押しだった場合のみIMEを切り替える
    ; Altを押下してから他のキーを押下していれば、キーボードのキーと組み合わせて使ったとみなす
    ; このスクリプトが既定のSendLevelで送信したキーはA_PriorKeyに含まれない
    ;   左Alt → IME OFF / 右Alt → IME ON
    static OnAltUp(side) {
        if (side = "L") {
            if (!this.LAltCombined && this.IsPriorKeyAlt("LAlt") && !this.IsLongPress(this.LAltFirstDownTick) && !this.IsExcludedActive()) {
                Ime.SetOpen(false)
            }
            this.LAltCombined := false
            this.LAltDownTick := 0
        } else {
            if (!this.RAltCombined && this.IsPriorKeyAlt("RAlt") && !this.IsLongPress(this.RAltFirstDownTick) && !this.IsExcludedActive()) {
                Ime.SetOpen(true)
            }
            this.RAltCombined := false
            this.RAltDownTick := 0
        }
    }

    ; スリープ復帰などでキー状態が不整合になった場合に備えて、組み合わせ状態とAltの押下状態を初期化する
    static OnPowerBroadcast(wParam, _lParam, _msg, _hwnd) {
        if (!this.Enabled || A_IsSuspended) {
            return
        }
        ; PBT_APMSUSPEND(4) / PBT_APMRESUMESUSPEND(7) / PBT_APMRESUMEAUTOMATIC(18)
        if (wParam = 4 || wParam = 7 || wParam = 18) {
            this.ResetCombinedState()
        }
        if (wParam = 7 || wParam = 18) {
            ; 復帰の通知が続けて届いても、同じタイマーを再設定して1回だけ実行する
            SetTimer(this.ReleaseTimer, -100)
        }
    }

    static ReleaseAltStateAfterResume() {
        if (!this.Enabled || A_IsSuspended) {
            return
        }
        Send("{Blind}{LAlt up}{RAlt up}")
        this.MaskMenuActivation()
    }

    static MaskMenuActivation() {
        if (WinExist("A")) {
            Send("{Blind}{vkFF}")
        }
    }
}

#HotIf AltIme.Enabled && AltIme.NeedsCombinedCheck()

; Altとマウス操作の組み合わせを検出する
; キーボードのキーとの組み合わせは、Altを離したときにA_PriorKeyで判定する
; For reference, see: https://ahkscript.github.io/ja/docs/v2/KeyList.htm

; 一般的なボタン
*~LButton::
*~RButton::
*~MButton::
; 高度なボタン
*~XButton1::
*~XButton2::
; ホイール
*~WheelDown::
*~WheelUp::
*~WheelLeft::
*~WheelRight::
{
    AltIme.MarkAsCombined()
}

#HotIf AltIme.Enabled

; 左右Altの押下と解放を処理する
*~LAlt::AltIme.OnAltDown("L")
*~RAlt::AltIme.OnAltDown("R")
*~LAlt up::AltIme.OnAltUp("L")
*~RAlt up::AltIme.OnAltUp("R")
*~vkFF::AltIme.OnMaskKeyReceived()

#HotIf
