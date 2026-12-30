;------------------------------------------------------------
; ランチャーとトレイメニューの色
;
; 色は設定ファイルでlight/dark/systemのいずれかを指定する(既定はsystem)
;------------------------------------------------------------
#Requires AutoHotkey v2.0

#Include %A_LineFile%\..\Settings.ahk

class MenuTheme {
    ; 複数の機能に共通の設定を保存するセクション
    static Section := "General"
    static DefaultTheme := "system"

    ; 設定ファイルに存在しない項目を既定値で書き込む
    static WriteDefaultSettings() {
        Settings.WriteIfMissing(this.Section, "Theme", this.DefaultTheme)
    }

    static IsDark() {
        theme := Settings.ReadString(this.Section, "Theme", this.DefaultTheme)
        if (theme = "light" || theme = "dark") {
            return theme = "dark"
        }
        ; タスクバーの色を決めるWindowsのモード(0:ダーク)
        return !RegRead("HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize", "SystemUsesLightTheme", 1)
    }

    ; Windowsが描画するメニューの色を切り替える
    ; Windowsの非公開の機能を使うため、使えない場合は標準の色のままにする
    static Apply() {
        ; 番号135の関数は、Windows 10 1903(18362)で引数の意味が変わった
        if (VerCompare(A_OSVersion, "10.0.18362") < 0) {
            return
        }
        uxtheme := DllCall("LoadLibrary", "Str", "uxtheme", "Ptr")
        setPreferredAppMode := DllCall("GetProcAddress", "Ptr", uxtheme, "Ptr", 135, "Ptr")
        flushMenuThemes := DllCall("GetProcAddress", "Ptr", uxtheme, "Ptr", 136, "Ptr")
        if (setPreferredAppMode && flushMenuThemes) {
            ; ForceDark(2) 又は ForceLight(3)
            DllCall(setPreferredAppMode, "Int", this.IsDark() ? 2 : 3)
            DllCall(flushMenuThemes)
        }
    }
}
