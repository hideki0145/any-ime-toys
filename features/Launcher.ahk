;------------------------------------------------------------
; Launcher: トレイアイコンの左クリック 又は ホットキーで開くメニューからファイル/フォルダ/アプリを開く
;
; 設定ファイルの[LauncherMenu]セクションに「表示名=パス」の形式で登録する
; [LauncherMenu.名前]セクションに登録した項目は、サブメニューにまとめる
; サブメニューの位置は、[LauncherMenu]セクションに「表示名=[LauncherMenu.名前]」の形式で指定する
; 表示名を「-」にした行は、区切り線として表示する
; 引用符で囲んだパスの後ろは、起動するアプリへの引数として扱う
; パスの後ろに「| アイコンのパス」を付けると、表示するアイコンを変更できる
; メニューを開くホットキーは設定ファイルでAutoHotkeyのホットキーの表記をカンマ区切りで指定する(既定はなし)
; ホットキーで開くときのモニタは設定ファイルでfocus/cursor/primaryのいずれかを指定する(既定はfocus)
;------------------------------------------------------------
#Requires AutoHotkey v2.0

#Include %A_LineFile%\..\..\lib\I18n.ahk
#Include %A_LineFile%\..\..\lib\LauncherMenuEditor.ahk
#Include %A_LineFile%\..\..\lib\MenuPainter.ahk
#Include %A_LineFile%\..\..\lib\Settings.ahk

class Launcher {
    static Name := "Launcher"

    ; メニューの項目を登録するセクション
    static MenuSection := "LauncherMenu"

    static DefaultOpenKeys := ""
    static DefaultOpenMonitor := "focus"

    static RootMenu := Menu()

    static Start() {
        placedSections := Map()
        placedSections.CaseSense := "Off"
        for entry in Settings.ReadSection(this.MenuSection) {
            if (RegExMatch(entry.Value, "i)^\[(" this.MenuSection "\..+)\]$", &match)) {
                this.AddSubmenu(entry.Key, match[1])
                placedSections[match[1]] := true
            } else {
                this.AddEntry(this.RootMenu, entry)
            }
        }
        ; 位置を指定していないサブメニューは、末尾に区切り線を付けて追加する
        for section in Settings.ReadSectionNames() {
            if (InStr(section, this.MenuSection ".") = 1 && !placedSections.Has(section)) {
                if (this.HasItem(this.RootMenu)) {
                    MenuPainter.AddSeparator(this.RootMenu)
                }
                this.AddSubmenu(SubStr(section, StrLen(this.MenuSection) + 2), section)
            }
        }
        ; トレイアイコンの通知(AHK_NOTIFYICON)を受け取る
        OnMessage(0x404, ObjBindMethod(this, "OnTrayNotify"))
        ; 項目がない場合は、他のアプリのキー入力を奪わないように登録しない
        if (this.HasItem(this.RootMenu)) {
            this.RegisterHotkeys()
        }
    }

    ; 設定ファイルに存在しない項目を既定値で書き込む
    static WriteDefaultSettings() {
        Settings.WriteIfMissing(this.Name, "OpenKeys", this.DefaultOpenKeys)
        Settings.WriteIfMissing(this.Name, "OpenMonitor", this.DefaultOpenMonitor)
    }

    ; 設定ウィンドウに項目を追加する
    static AddSettings(window) {
        window.AddKeys(I18n.T("OpenKeysLabel"), this.Name, "OpenKeys", this.DefaultOpenKeys, I18n.T("OpenKeysHint"), I18n.T("InvalidOpenKeys"))
        window.AddChoice(I18n.T("OpenMonitorLabel"), this.Name, "OpenMonitor", this.DefaultOpenMonitor, [
            ["focus", I18n.T("FocusMonitor")],
            ["cursor", I18n.T("CursorMonitor")],
            ["primary", I18n.T("PrimaryMonitor")]
        ])
        window.AddHint(I18n.T("OpenMonitorHint"))
        window.AddEditor(I18n.T("LauncherMenuLabel"), LauncherMenuEditor, I18n.T("LauncherMenuHint"))
    }

    static RegisterHotkeys() {
        openMonitor := Settings.ReadString(this.Name, "OpenMonitor", this.DefaultOpenMonitor)
        invalidKeys := ""
        for key in StrSplit(Settings.ReadString(this.Name, "OpenKeys", this.DefaultOpenKeys), ",", " `t") {
            if (key = "") {
                continue
            }
            try {
                Hotkey(key, (*) => this.ShowMenuAtBottomRight(this.GetMonitor(openMonitor)))
            } catch {
                invalidKeys .= "`n" key
            }
        }
        if (invalidKeys != "") {
            MsgBox(I18n.T("InvalidOpenKeys") invalidKeys, "AnyImeToys", "Icon!")
        }
    }

    static OnTrayNotify(_wParam, lParam, _msg, _hwnd) {
        ; WM_LBUTTONUP(0x202)
        if (lParam = 0x202 && this.HasItem(this.RootMenu)) {
            ; メニューを閉じるまで通知の処理が終わらなくなるため、後で表示する
            SetTimer(ObjBindMethod(this, "ShowMenu"), -1)
        }
    }

    static ShowMenu() {
        CoordMode("Mouse", "Screen")
        CoordMode("Menu", "Screen")
        MouseGetPos(&x, &y)
        loop MonitorGetCount() {
            MonitorGet(A_Index, &left, &top, &right, &bottom)
            if (x >= left && x < right && y >= top && y < bottom) {
                ; タスクバーの上を基準にするとメニューがタスクバーに隠れるため、作業領域の中に移す
                MonitorGetWorkArea(A_Index, &left, &top, &right, &bottom)
                x := Min(Max(x, left), right - 1)
                y := Min(Max(y, top), bottom - 1)
                break
            }
        }
        MenuPainter.Show(this.RootMenu, x, y)
    }

    ; メニューを表示するモニタのハンドルを返す
    ;   openMonitor  cursor 又は primary(それ以外はfocusとして扱う)
    static GetMonitor(openMonitor) {
        if (openMonitor = "cursor") {
            DllCall("GetCursorPos", "Int64*", &point := 0)
            ; MONITOR_DEFAULTTONEAREST(2)
            return DllCall("MonitorFromPoint", "Int64", point, "UInt", 2, "Ptr")
        }
        ; デスクトップは全てのモニタにまたがるため、アクティブウィンドウがない場合と同様にメインのモニタとして扱う
        isDesktop := WinActive("ahk_class Progman") || WinActive("ahk_class WorkerW")
        hwnd := openMonitor = "primary" || isDesktop ? 0 : WinExist("A")
        ; MONITOR_DEFAULTTOPRIMARY(1)
        return DllCall("MonitorFromWindow", "Ptr", hwnd, "UInt", 1, "Ptr")
    }

    static ShowMenuAtBottomRight(monitor) {
        ; MONITORINFO構造体
        info := Buffer(40, 0)
        NumPut("UInt", info.Size, info)
        DllCall("GetMonitorInfoW", "Ptr", monitor, "Ptr", info)
        ; 作業領域の右下
        x := NumGet(info, 28, "Int") - 1
        y := NumGet(info, 32, "Int") - 1
        CoordMode("Menu", "Screen")
        MenuPainter.Show(this.RootMenu, x, y)
    }

    static AddSubmenu(label, section) {
        submenu := Menu()
        for entry in Settings.ReadSection(section) {
            this.AddEntry(submenu, entry)
        }
        MenuPainter.AddItem(this.RootMenu, label, submenu)
    }

    ;   entry  設定ファイルの項目(Key:表示名 / Value:パス)
    static AddEntry(targetMenu, entry) {
        if (entry.Key = "-") {
            MenuPainter.AddSeparator(targetMenu)
        } else if (entry.Value != "") {
            target := this.ParseTarget(entry.Value)
            MenuPainter.AddItem(targetMenu, entry.Key, ObjBindMethod(this, "Open", target), this.LoadCustomIcon(target.Icon) || this.GetIcon(target.Path))
        }
    }

    static HasItem(targetMenu) {
        return DllCall("GetMenuItemCount", "Ptr", targetMenu.Handle) > 0
    }

    ; パス/引数/アイコンのパスに分割する
    static ParseTarget(value) {
        value := this.ExpandEnvironment(value)
        icon := ""
        ; 引数の引用符の中にある | は区切りとして扱わない
        if (RegExMatch(value, '^(.+?)\s*\|\s*("[^"|]+"|[^"|]+)$', &match)) {
            value := match[1]
            icon := Trim(match[2], '"')
        }
        if (RegExMatch(value, '^"([^"]+)"\s*(.*)$', &match)) {
            return { Path: match[1], Arguments: match[2], Icon: icon }
        }
        return { Path: value, Arguments: "", Icon: icon }
    }

    static ExpandEnvironment(text) {
        length := DllCall("ExpandEnvironmentStrings", "Str", text, "Ptr", 0, "UInt", 0)
        expanded := Buffer(length * 2)
        DllCall("ExpandEnvironmentStrings", "Str", text, "Ptr", expanded, "UInt", length)
        return StrGet(expanded)
    }

    ; 指定されたファイルのアイコンのハンドルを返す(読み込めない場合は0)
    static LoadCustomIcon(path) {
        ; 共有フォルダに接続できない場合に待たされないように、固定ドライブ以外は読み込まない
        if (!this.IsOnFixedDrive(path)) {
            return 0
        }
        size := MenuPainter.IconSize
        image := LoadPicture(path, "Icon1 w" size " h" size, &imageType)
        ; IMAGE_ICON(1)
        return imageType = 1 ? image : 0
    }

    ; パスに応じたアイコンのハンドルを返す(取得できない場合は0)
    static GetIcon(path) {
        SplitPath(path, , , &extension)
        ; FILE_ATTRIBUTE_DIRECTORY(0x10) 又は FILE_ATTRIBUTE_NORMAL(0x80)
        attributes := extension = "" ? 0x10 : 0x80
        ; SHGFI_ICON(0x100) | SHGFI_SMALLICON(0x1)
        flags := 0x101
        if (extension != "exe" || !this.IsOnFixedDrive(path)) {
            ; 共有フォルダに接続できない場合に待たされないように、パスにアクセスせず拡張子から取得する
            ; SHGFI_USEFILEATTRIBUTES(0x10)
            flags |= 0x10
        }
        ; SHFILEINFO構造体
        info := Buffer(A_PtrSize + 688, 0)
        result := DllCall("shell32\SHGetFileInfoW", "Str", path, "UInt", attributes, "Ptr", info, "UInt", info.Size, "UInt", flags, "Ptr")
        return result ? NumGet(info, "Ptr") : 0
    }

    static IsOnFixedDrive(path) {
        return path ~= "^[A-Za-z]:\\" && DriveGetType(SubStr(path, 1, 3)) = "Fixed"
    }

    static Open(target, *) {
        ; SHELLEXECUTEINFO構造体
        info := Buffer(A_PtrSize = 8 ? 112 : 60, 0)
        ; 共有フォルダに接続できない場合にキー入力の処理が止まらないように、SEE_MASK_ASYNCOK(0x100000)を指定する
        pos := NumPut("UInt", info.Size, "UInt", 0x100000, "Ptr", 0, "Ptr", 0, info)
        ; SW_SHOWNORMAL(1)
        NumPut("Ptr", StrPtr(target.Path), "Ptr", StrPtr(target.Arguments), "Ptr", 0, "Int", 1, pos)
        ; 開けなかった場合のエラーはWindowsが表示する
        DllCall("shell32\ShellExecuteExW", "Ptr", info)
    }
}
