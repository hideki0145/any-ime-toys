;------------------------------------------------------------
; 選択中の項目を見やすい色で表示するメニューの描画
;
; Windowsの標準のメニューは選択中の色を変更できないため、項目を自前で描画する(オーナードロー)
;------------------------------------------------------------
#Requires AutoHotkey v2.0

#Include %A_LineFile%\..\MenuTheme.ahk

class MenuPainter {
    ; COLORREF(0xBBGGRR)
    ; BackはSetColorにRGBの値としても渡すため、赤と青を同じ値にする
    static LightColors := { Back: 0xFDFDFD, Selected: 0xF3D7B3, SelectedBorder: 0xD77800, Text: 0x000000, Separator: 0xD7D7D7 }
    static DarkColors := { Back: 0x2B2B2B, Selected: 0x794E1F, SelectedBorder: 0xD77800, Text: 0xFFFFFF, Separator: 0x555555 }
    static Colors := this.LightColors

    ; 描画する項目の配列(メニューの項目には、この配列の番号を設定する)
    static Items := []

    ; SM_CXSMICON(49)
    static IconSize := SysGet(49)
    static Font := this.CreateMenuFont()

    ; 設定に応じた色でメニューを表示する
    static Show(targetMenu, x, y) {
        MenuTheme.Apply()
        this.Colors := MenuTheme.IsDark() ? this.DarkColors : this.LightColors
        targetMenu.SetColor(Format("{:06X}", this.Colors.Back))
        targetMenu.Show(x, y)
    }

    ; メニューの末尾に項目を追加する
    ;   action  選択時に呼び出す関数 又は サブメニュー
    ;   icon    アイコンのハンドル(0:なし)
    static AddItem(targetMenu, label, action, icon := 0) {
        ; Addは同じ名前の項目を上書きするため、Insertを使う
        targetMenu.Insert(, label, action)
        this.SetOwnerDraw(targetMenu, { Label: label, Icon: icon, HasSubmenu: action is Menu })
    }

    ; メニューの末尾に区切り線を追加する
    static AddSeparator(targetMenu) {
        targetMenu.Add()
        ; MFT_SEPARATOR(0x800)
        this.SetOwnerDraw(targetMenu, { Label: "" }, 0x800)
    }

    ; メニューの末尾の項目を自前で描画する項目に変更する
    static SetOwnerDraw(targetMenu, item, type := 0) {
        if (this.Items.Length = 0) {
            ; WM_DRAWITEM(0x2B) 及び WM_MEASUREITEM(0x2C)
            OnMessage(0x2B, ObjBindMethod(this, "OnDrawItem"))
            OnMessage(0x2C, ObjBindMethod(this, "OnMeasureItem"))
        }
        this.Items.Push(item)

        ; MENUITEMINFO構造体
        info := Buffer(16 + 8 * A_PtrSize, 0)
        ; MIIM_FTYPE(0x100) | MIIM_DATA(0x20)、MFT_OWNERDRAW(0x100)
        NumPut("UInt", info.Size, "UInt", 0x120, "UInt", 0x100 | type, info)
        NumPut("Ptr", this.Items.Length, info, 16 + 4 * A_PtrSize)
        position := DllCall("GetMenuItemCount", "Ptr", targetMenu.Handle) - 1
        DllCall("SetMenuItemInfoW", "Ptr", targetMenu.Handle, "UInt", position, "Int", true, "Ptr", info)
    }

    ;   lParam  MEASUREITEMSTRUCT構造体のアドレス
    static OnMeasureItem(_wParam, lParam, _msg, _hwnd) {
        ; ODT_MENU(1)
        if (NumGet(lParam, "UInt") != 1) {
            return
        }
        item := this.Items[NumGet(lParam, 16 + A_PtrSize, "Ptr")]
        if (item.Label = "") {
            NumPut("UInt", 0, "UInt", this.Scale(7), lParam, 12)
            return true
        }
        hdc := DllCall("GetDC", "Ptr", 0, "Ptr")
        oldFont := DllCall("SelectObject", "Ptr", hdc, "Ptr", this.Font, "Ptr")
        size := Buffer(8, 0)
        DllCall("GetTextExtentPoint32W", "Ptr", hdc, "Str", item.Label, "Int", StrLen(item.Label), "Ptr", size)
        DllCall("SelectObject", "Ptr", hdc, "Ptr", oldFont)
        DllCall("ReleaseDC", "Ptr", 0, "Ptr", hdc)

        width := this.GetTextLeft() + NumGet(size, 0, "Int") + this.Scale(20)
        height := Max(this.IconSize, NumGet(size, 4, "Int")) + this.Scale(6)
        NumPut("UInt", width, "UInt", height, lParam, 12)
        return true
    }

    ;   lParam  DRAWITEMSTRUCT構造体のアドレス
    static OnDrawItem(_wParam, lParam, _msg, _hwnd) {
        ; ODT_MENU(1)
        if (NumGet(lParam, "UInt") != 1) {
            return
        }
        item := this.Items[NumGet(lParam, 32 + 3 * A_PtrSize, "Ptr")]
        hdc := NumGet(lParam, 16 + 2 * A_PtrSize, "Ptr")
        rect := lParam + 16 + 3 * A_PtrSize
        left := NumGet(rect, 0, "Int")
        top := NumGet(rect, 4, "Int")
        right := NumGet(rect, 8, "Int")
        bottom := NumGet(rect, 12, "Int")

        if (item.Label = "") {
            this.FillBackground(hdc, rect, false)
            DllCall("SetDCBrushColor", "Ptr", hdc, "UInt", this.Colors.Separator)
            ; DC_BRUSH(18)
            DllCall("SelectObject", "Ptr", hdc, "Ptr", DllCall("GetStockObject", "Int", 18, "Ptr"), "Ptr")
            ; PATCOPY(0xF00021)
            DllCall("PatBlt", "Ptr", hdc, "Int", left, "Int", (top + bottom) // 2, "Int", right - left, "Int", 1, "UInt", 0xF00021)
            return true
        }

        ; ODS_SELECTED(0x1)
        isSelected := NumGet(lParam, 16, "UInt") & 0x1
        this.FillBackground(hdc, rect, isSelected)
        if (item.Icon) {
            iconTop := top + (bottom - top - this.IconSize) // 2
            ; DI_NORMAL(0x3)
            DllCall("DrawIconEx", "Ptr", hdc, "Int", left + this.Scale(5), "Int", iconTop, "Ptr", item.Icon, "Int", this.IconSize, "Int", this.IconSize, "UInt", 0, "Ptr", 0, "UInt", 0x3)
        }

        oldFont := DllCall("SelectObject", "Ptr", hdc, "Ptr", this.Font, "Ptr")
        ; TRANSPARENT(1)
        DllCall("SetBkMode", "Ptr", hdc, "Int", 1)
        DllCall("SetTextColor", "Ptr", hdc, "UInt", this.Colors.Text)
        textRect := Buffer(16)
        NumPut("Int", left + this.GetTextLeft(), "Int", top, "Int", right - this.Scale(8), "Int", bottom, textRect)
        ; DT_VCENTER(0x4) | DT_SINGLELINE(0x20) | DT_NOPREFIX(0x800)
        DllCall("DrawTextW", "Ptr", hdc, "Str", item.Label, "Int", -1, "Ptr", textRect, "UInt", 0x824)
        if (item.HasSubmenu) {
            ; DT_RIGHT(0x2)を追加
            DllCall("DrawTextW", "Ptr", hdc, "Str", "›", "Int", -1, "Ptr", textRect, "UInt", 0x826)
        }
        DllCall("SelectObject", "Ptr", hdc, "Ptr", oldFont)
        ; Windowsがサブメニューの矢印を重ねて描画しないように、描画範囲から除外する
        DllCall("ExcludeClipRect", "Ptr", hdc, "Int", left, "Int", top, "Int", right, "Int", bottom)
        return true
    }

    static FillBackground(hdc, rect, isSelected) {
        ; DC_BRUSH(18)
        brush := DllCall("GetStockObject", "Int", 18, "Ptr")
        DllCall("SetDCBrushColor", "Ptr", hdc, "UInt", isSelected ? this.Colors.Selected : this.Colors.Back)
        DllCall("FillRect", "Ptr", hdc, "Ptr", rect, "Ptr", brush)
        if (isSelected) {
            DllCall("SetDCBrushColor", "Ptr", hdc, "UInt", this.Colors.SelectedBorder)
            DllCall("FrameRect", "Ptr", hdc, "Ptr", rect, "Ptr", brush)
        }
    }

    ; 項目の左端から文字までの幅
    static GetTextLeft() {
        return this.IconSize + this.Scale(15)
    }

    static Scale(size) {
        return Round(size * A_ScreenDPI / 96)
    }

    ; Windowsのメニューのフォントを作成する
    static CreateMenuFont() {
        ; NONCLIENTMETRICS構造体
        metrics := Buffer(504, 0)
        NumPut("UInt", metrics.Size, metrics)
        ; SPI_GETNONCLIENTMETRICS(0x29)
        DllCall("SystemParametersInfoW", "UInt", 0x29, "UInt", metrics.Size, "Ptr", metrics, "UInt", 0)
        return DllCall("CreateFontIndirectW", "Ptr", metrics.Ptr + 224, "Ptr")
    }
}
