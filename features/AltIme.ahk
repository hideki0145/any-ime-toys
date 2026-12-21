;------------------------------------------------------------
; AltIme: AltキーアップイベントでIMEのON/OFFを実行
;
; 左AltキーアップイベントでIMEのOFF
; 右AltキーアップイベントでIMEのON
; Altを他のキー 又は マウスボタンと組み合わせて使った場合は切り替えない
; Altを長押しして離した場合は切り替えない
;------------------------------------------------------------
#Requires AutoHotkey v2.0

#Include %A_LineFile%\..\..\lib\Ime.ahk
#Include %A_LineFile%\..\..\lib\Settings.ahk

class AltIme {
    static Name := "AltIme"
    static Enabled := false

    ; Altを他のキーと組み合わせて使ったかどうか
    static LAltCombined := false
    static RAltCombined := false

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

    ; Altを押下した時点で押下されていれば、組み合わせとして扱うキー 及び マウスボタン
    static PrecedingKeys := ["LControl", "RControl", "LShift", "RShift", "LWin", "RWin", "LButton", "RButton", "MButton", "XButton1", "XButton2"]

    static ReleaseTimer := ObjBindMethod(this, "ReleaseAltStateAfterResume")

    static Start() {
        ; Windowsキー 又は Altキーのイベントをマスクするために使用するキーを副作用の少ないキーへ変更する
        A_MenuMaskKey := "vkFF"

        ; スリープ/復帰の通知(WM_POWERBROADCAST)を受け取る
        OnMessage(0x218, ObjBindMethod(this, "OnPowerBroadcast"))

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
    static OnAltDown(side) {
        if (side = "L") {
            if (!this.IsRepeat(this.LAltDownTick)) {
                this.LAltFirstDownTick := A_TickCount
                this.LAltCombined := this.IsOtherKeyPressed("RAlt")
                if (GetKeyState("RAlt", "P")) {
                    this.RAltCombined := true
                }
            }
            this.LAltDownTick := A_TickCount
        } else {
            if (!this.IsRepeat(this.RAltDownTick)) {
                this.RAltFirstDownTick := A_TickCount
                this.RAltCombined := this.IsOtherKeyPressed("LAlt")
                if (GetKeyState("LAlt", "P")) {
                    this.LAltCombined := true
                }
            }
            this.RAltDownTick := A_TickCount
        }
        this.MaskMenuActivation()
    }

    ; 長押しではない単押しだった場合のみIMEを切り替える
    ;   左Alt → IME OFF / 右Alt → IME ON
    static OnAltUp(side) {
        if (side = "L") {
            if (!this.LAltCombined && !this.IsLongPress(this.LAltFirstDownTick)) {
                Ime.SetOpen(false)
            }
            this.LAltCombined := false
            this.LAltDownTick := 0
        } else {
            if (!this.RAltCombined && !this.IsLongPress(this.RAltFirstDownTick)) {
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

#HotIf AltIme.Enabled

; Altとの組み合わせを検出する
; For reference, see: https://ahkscript.github.io/ja/docs/v2/KeyList.htm

; マウス
; 一般的なボタン
*~LButton::
*~RButton::
*~MButton::
; 高度なボタン
*~XButton1::
*~XButton2::

; キーボード
; 単一文字キー
*~a::
*~b::
*~c::
*~d::
*~e::
*~f::
*~g::
*~h::
*~i::
*~j::
*~k::
*~l::
*~m::
*~n::
*~o::
*~p::
*~q::
*~r::
*~s::
*~t::
*~u::
*~v::
*~w::
*~x::
*~y::
*~z::
*~1::
*~2::
*~3::
*~4::
*~5::
*~6::
*~7::
*~8::
*~9::
*~0::
*~`::
*~~::
*~!::
*~@::
*~#::
*~$::
*~%::
*~^::
*~&::
*~*::
*~(::
*~)::
*~-::
*~_::
*~=::
*~+::
*~[::
*~{::
*~]::
*~}::
*~\::
*~|::
*~;::
*~'::
*~"::
*~,::
*~<::
*~.::
*~>::
*~/::
*~?::

; 一般的なキー
*~CapsLock::
*~Space::
*~Tab::
*~Enter::
*~Esc::
*~Backspace::

; カーソル制御キー
*~ScrollLock::
*~Delete::
*~Insert::
*~Home::
*~End::
*~PgUp::
*~PgDn::
*~Up::
*~Down::
*~Left::
*~Right::

; テンキー
*~Numpad0::
*~Numpad1::
*~Numpad2::
*~Numpad3::
*~Numpad4::
*~Numpad5::
*~Numpad6::
*~Numpad7::
*~Numpad8::
*~Numpad9::
*~NumpadDot::
*~NumLock::
*~NumpadDiv::
*~NumpadMult::
*~NumpadAdd::
*~NumpadSub::
*~NumpadEnter::

; ファンクションキー
*~F1::
*~F2::
*~F3::
*~F4::
*~F5::
*~F6::
*~F7::
*~F8::
*~F9::
*~F10::
*~F11::
*~F12::
*~F13::
*~F14::
*~F15::
*~F16::
*~F17::
*~F18::
*~F19::
*~F20::
*~F21::
*~F22::
*~F23::
*~F24::

; 修飾キー
*~LWin::
*~RWin::
*~LControl::
*~RControl::
*~LShift::
*~RShift::

; その他のキー
*~AppsKey::
*~PrintScreen::
*~Pause::
*~Help::
*~Sleep::
{
    AltIme.MarkAsCombined()
}

; 左右Altの押下と解放を処理する
*~LAlt::AltIme.OnAltDown("L")
*~RAlt::AltIme.OnAltDown("R")
*~LAlt up::AltIme.OnAltUp("L")
*~RAlt up::AltIme.OnAltUp("R")

#HotIf
