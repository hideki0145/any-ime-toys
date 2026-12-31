;------------------------------------------------------------
; ランチャーのメニューの項目を入力するウィンドウ
;------------------------------------------------------------
#Requires AutoHotkey v2.0

#Include %A_LineFile%\..\I18n.ahk
#Include %A_LineFile%\..\LauncherMenuFile.ahk

class LauncherMenuDialog {
    static Owner := 0
    static Window := 0

    ; ファイル/フォルダ/アプリの項目を入力する
    ;   item       表示する項目({Label, Value})
    ;   locations  追加先の名前の配列
    ;   location   表示する追加先の番号
    ;   onAccept   [OK]で、入力した項目と追加先の番号を渡して実行する関数
    static ShowItem(owner, title, item, locations, location, onAccept) {
        this.CreateWindow(owner, title)
        initial := LauncherMenuFile.SplitTarget(item.Value)
        this.AddLabel(I18n.T("LocationLabel"))
        locationList := this.Window.AddDropDownList("x+0 yp-3 w360 Choose" location, locations)
        labelEdit := this.AddEdit(I18n.T("ItemNameLabel"), item.Label, 360)
        pathEdit := this.AddEdit(I18n.T("PathLabel"), initial.Path, 270)
        browseMenu := Menu()
        browseMenu.Add(I18n.T("SelectFile"), (*) => this.SelectPath(pathEdit, labelEdit, false))
        browseMenu.Add(I18n.T("SelectFolder"), (*) => this.SelectPath(pathEdit, labelEdit, true))
        this.AddBrowseButton((*) => browseMenu.Show())
        argumentsEdit := this.AddEdit(I18n.T("ArgumentsLabel"), initial.Arguments, 270)
        this.AddBrowseButton((*) => this.SelectFile(argumentsEdit, '"{1}"'))
        iconEdit := this.AddEdit(I18n.T("IconLabel"), initial.Icon, 270)
        this.AddBrowseButton((*) => this.SelectFile(iconEdit, "{1}", "(*.exe; *.ico)"))
        this.Window.AddText("xm y+10 w450 c606060", I18n.T("ItemHint"))

        this.ShowWindow(Accept)

        Accept(*) {
            label := Trim(labelEdit.Value)
            target := {
                Path: this.TrimQuotes(pathEdit.Value),
                Arguments: Trim(argumentsEdit.Value),
                Icon: this.TrimQuotes(iconEdit.Value)
            }
            value := item.Value
            ; 変更していない場合は、設定ファイルでの書き方を変えない
            if (!LauncherMenuFile.IsSameTarget(target, initial)) {
                value := LauncherMenuFile.JoinTarget(target)
            }
            if (!this.CheckLabel(label, item.Label)) {
                return
            }
            if (target.Path = "") {
                this.ShowError(I18n.T("PathRequired"))
                return
            }
            if (value = "") {
                this.ShowError(I18n.T("InvalidTarget"))
                return
            }
            onAccept({ Label: label, Value: value }, locationList.Value)
            ; この関数はウィンドウと共に破棄されるため、最後に閉じる
            this.Close()
        }
    }

    ;   onAccept  [OK]で、入力した表示名を渡して実行する関数
    static ShowSubmenu(owner, title, initialLabel, onAccept) {
        this.CreateWindow(owner, title)
        labelEdit := this.AddEdit(I18n.T("ItemNameLabel"), initialLabel, 360)
        this.ShowWindow(Accept)

        Accept(*) {
            label := Trim(labelEdit.Value)
            if (this.CheckLabel(label, initialLabel)) {
                onAccept(label)
                ; この関数はウィンドウと共に破棄されるため、最後に閉じる
                this.Close()
            }
        }
    }

    static CreateWindow(owner, title) {
        this.Owner := owner
        this.Window := Gui("+Owner" owner.Hwnd " -MinimizeBox", title)
        this.Window.MarginX := 14
        this.Window.MarginY := 14
        this.Window.OnEvent("Close", (*) => this.Close())
        this.Window.OnEvent("Escape", (*) => this.Close())
    }

    static ShowWindow(accept) {
        okButton := this.Window.AddButton("Default xm+290 y+14 w76", I18n.T("OkButton"))
        okButton.OnEvent("Click", accept)
        cancelButton := this.Window.AddButton("x+8 yp w76", I18n.T("CancelButton"))
        cancelButton.OnEvent("Click", (*) => this.Close())
        this.Owner.Opt("+Disabled")
        this.Window.Show()
    }

    static Close() {
        ; 先に有効にしないと、閉じた後に別のアプリのウィンドウが前面に出る
        this.Owner.Opt("-Disabled")
        this.Window.Destroy()
    }

    static AddLabel(text) {
        this.Window.AddText("xm y+12 w90", text)
    }

    static AddEdit(label, value, width) {
        this.AddLabel(label)
        return this.Window.AddEdit("x+0 yp-3 r1 w" width, value)
    }

    static AddBrowseButton(onClick) {
        this.Window.AddButton("x+8 yp-1 w82", I18n.T("BrowseButton")).OnEvent("Click", onClick)
    }

    ; ファイル 又は フォルダを選択してパスに入れる(表示名が空の場合は、その名前を入れる)
    static SelectPath(pathEdit, labelEdit, isFolder) {
        this.Window.Opt("+OwnDialogs")
        path := isFolder ? FileSelect("D") : this.OpenFileDialog()
        if (path = "") {
            return
        }
        SplitPath(path, &name)
        ; 名前に「.」を含むフォルダも、フォルダのアイコンで表示する
        pathEdit.Value := isFolder ? RTrim(path, "\") "\" : path
        if (labelEdit.Value = "") {
            labelEdit.Value := name
        }
    }

    ;   template  入力欄に入れる文字({1}は選択したファイルのパス)
    static SelectFile(edit, template, filter := "") {
        this.Window.Opt("+OwnDialogs")
        path := this.OpenFileDialog(filter)
        if (path != "") {
            edit.Value := Format(template, path)
        }
    }

    static OpenFileDialog(filter := "") {
        ; 1:存在するファイルのみ / 32:ショートカットのリンク先に置き換えない
        return FileSelect(33,,, filter)
    }

    ; エクスプローラーの「パスのコピー」で付く引用符を除く
    static TrimQuotes(text) {
        return RegExReplace(Trim(text), '^"([^"]*)"$', "$1")
    }

    static CheckLabel(label, initialLabel) {
        if (label == initialLabel && label != "" || LauncherMenuFile.IsValidLabel(label)) {
            return true
        }
        this.ShowError(label = "" ? I18n.T("ItemNameRequired") : I18n.T("InvalidItemName"))
        return false
    }

    static ShowError(message) {
        MsgBox(message, this.Window.Title, "Icon! Owner" this.Window.Hwnd)
    }
}
