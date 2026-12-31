;------------------------------------------------------------
; ランチャーのメニューの項目の編集
;
; 設定ウィンドウに項目の一覧を表示し、追加/編集/並べ替え/削除する
;------------------------------------------------------------
#Requires AutoHotkey v2.0

#Include %A_LineFile%\..\I18n.ahk
#Include %A_LineFile%\..\LauncherMenuDialog.ahk
#Include %A_LineFile%\..\LauncherMenuFile.ahk

class LauncherMenuEditor {
    static LauncherMenu := 0
    static Window := 0
    static Tree := 0
    static EditButton := 0

    ; ツリーの項目のIDと、メニューの項目 及び それを含むグループ
    static Nodes := Map()

    ; 設定ウィンドウの現在のタブに一覧を追加する
    static Create(window) {
        this.LauncherMenu := LauncherMenuFile.Read()
        this.Nodes := Map()
        this.Window := window
        this.Tree := window.AddTreeView("xs y+4 w320 r10")
        this.Tree.OnEvent("ItemSelect", (*) => this.UpdateEditButton())
        this.Tree.OnEvent("DoubleClick", (*) => this.OnDoubleClick())
        addMenu := Menu()
        addMenu.Add(I18n.T("AddItem"), (*) => this.AddItem())
        addMenu.Add(I18n.T("AddSeparator"), (*) => this.AddSeparator())
        addMenu.Add(I18n.T("AddSubmenu"), (*) => this.AddSubmenu())
        buttons := [
            [I18n.T("AddButton"), (*) => addMenu.Show()],
            [I18n.T("EditButton"), (*) => this.Edit()],
            [I18n.T("DeleteButton"), (*) => this.Delete()],
            [I18n.T("MoveUpButton"), (*) => this.Move(-1)],
            [I18n.T("MoveDownButton"), (*) => this.Move(1)]
        ]
        for button in buttons {
            position := A_Index = 1 ? "x+8 yp" : "xp y+6"
            control := window.AddButton(position " w82", button[1])
            control.OnEvent("Click", button[2])
            if (A_Index = 2) {
                this.EditButton := control
            }
        }
        this.Refresh()
    }

    ; 変更した場合のみ保存し、変更があったかどうかを返す
    static Save() {
        if (!LauncherMenuFile.IsChanged(this.LauncherMenu)) {
            return false
        }
        LauncherMenuFile.Write(this.LauncherMenu)
        return true
    }

    ; 一覧を表示し直す(サブメニューの開閉は変えない)
    ;   selected  選択する項目
    static Refresh(selected := "") {
        collapsed := Map()
        for id, node in this.Nodes {
            if (node.Entry.Type = "submenu" && !this.Tree.Get(id, "Expanded")) {
                collapsed[node.Entry] := true
            }
        }
        this.Tree.Opt("-Redraw")
        this.Tree.Delete()
        this.Nodes := Map()
        selectedId := this.AddNodes(this.LauncherMenu.Root, 0, collapsed, selected)
        this.Tree.Opt("+Redraw")
        if (selectedId) {
            this.Tree.Modify(selectedId, "Select Vis")
        }
        this.UpdateEditButton()
    }

    static UpdateEditButton() {
        selected := this.GetSelected()
        this.EditButton.Enabled := selected && (selected.Entry.Type = "item" || selected.Entry.Type = "submenu")
    }

    ; サブメニューのダブルクリックは、標準の動作(開閉)のままにする
    static OnDoubleClick() {
        selected := this.GetSelected()
        if (selected && selected.Entry.Type = "item") {
            this.Edit()
        }
    }

    ; 選択する項目のIDを返す(含まれない場合は0)
    static AddNodes(group, parentId, collapsed, selected) {
        selectedId := 0
        for entry in group.Entries {
            isExpanded := entry.Type = "submenu" && !collapsed.Has(entry)
            id := this.Tree.Add(this.GetText(entry), parentId, isExpanded ? "Expand" : "")
            this.Nodes[id] := { Entry: entry, Group: group }
            if (entry = selected) {
                selectedId := id
            }
            if (entry.Type = "submenu") {
                selectedId := this.AddNodes(entry.Submenu, id, collapsed, selected) || selectedId
            }
        }
        return selectedId
    }

    static GetText(entry) {
        switch entry.Type {
            case "separator": return "────────"
            case "text": return Trim(entry.Raw)
            default: return entry.Key
        }
    }

    ; 選択中の項目を返す(選択していない場合は0)
    static GetSelected() {
        id := this.Tree.GetSelection()
        if (!id) {
            return 0
        }
        node := this.Nodes[id]
        for entry in node.Group.Entries {
            if (entry = node.Entry) {
                return { Entry: entry, Group: node.Group, Entries: node.Group.Entries, Index: A_Index }
            }
        }
    }

    static AddItem() {
        selected := this.GetSelected()
        group := this.LauncherMenu.Root
        if (selected) {
            group := selected.Entry.Type = "submenu" ? selected.Entry.Submenu : selected.Group
        }
        locations := this.GetLocations()
        LauncherMenuDialog.ShowItem(this.Window, I18n.T("AddItemTitle"), { Label: "", Value: "" }, locations.Names, this.IndexOf(locations.Groups, group), Accept)

        Accept(item, location) {
            this.Insert(locations.Groups[location], LauncherMenuFile.CreateItem(item.Label, item.Value))
        }
    }

    static AddSeparator() {
        selected := this.GetSelected()
        this.Insert(selected ? selected.Group : this.LauncherMenu.Root, LauncherMenuFile.CreateSeparator())
    }

    static AddSubmenu() {
        LauncherMenuDialog.ShowSubmenu(this.Window, I18n.T("AddSubmenuTitle"), "", Accept)

        Accept(label) {
            this.Insert(this.LauncherMenu.Root, LauncherMenuFile.CreateSubmenu(this.LauncherMenu, label))
        }
    }

    static Edit() {
        selected := this.GetSelected()
        entry := selected.Entry
        if (entry.Type = "submenu") {
            LauncherMenuDialog.ShowSubmenu(this.Window, I18n.T("EditSubmenuTitle"), entry.Key, AcceptSubmenu)
            return
        }
        locations := this.GetLocations()
        initialLocation := this.IndexOf(locations.Groups, selected.Group)
        LauncherMenuDialog.ShowItem(this.Window, I18n.T("EditItemTitle"), { Label: entry.Key, Value: entry.Value }, locations.Names, initialLocation, AcceptItem)

        AcceptSubmenu(label) {
            LauncherMenuFile.Change(entry, label, entry.Value)
            this.Refresh(entry)
        }

        AcceptItem(item, location) {
            LauncherMenuFile.Change(entry, item.Label, item.Value)
            if (location != initialLocation) {
                selected.Entries.RemoveAt(selected.Index)
                locations.Groups[location].Entries.Push(entry)
            }
            this.Refresh(entry)
        }
    }

    ; 項目を追加できるグループと、その表示名を返す
    static GetLocations() {
        groups := LauncherMenuFile.GetGroups(this.LauncherMenu)
        names := [I18n.T("RootLocation")]
        for entry in this.LauncherMenu.Root.Entries {
            if (entry.Type = "submenu" && this.IndexOf(groups, entry.Submenu) = names.Length + 1) {
                names.Push(entry.Key)
            }
        }
        return { Groups: groups, Names: names }
    }

    ; 選択中の項目と同じグループの場合はその下に、それ以外は末尾に追加する
    static Insert(group, entry) {
        selected := this.GetSelected()
        if (selected && selected.Group = group) {
            group.Entries.InsertAt(selected.Index + 1, entry)
        } else {
            group.Entries.Push(entry)
        }
        this.Refresh(entry)
    }

    static IndexOf(items, target) {
        for item in items {
            if (item = target) {
                return A_Index
            }
        }
        return 0
    }

    ;   offset  上へ移す場合は-1、下へ移す場合は1
    static Move(offset) {
        selected := this.GetSelected()
        if (!selected) {
            return
        }
        index := selected.Index + offset
        if (index < 1 || index > selected.Entries.Length) {
            return
        }
        selected.Entries.RemoveAt(selected.Index)
        selected.Entries.InsertAt(index, selected.Entry)
        this.Refresh(selected.Entry)
    }

    static Delete() {
        selected := this.GetSelected()
        if (!selected) {
            return
        }
        entry := selected.Entry
        if (entry.Type = "submenu" && entry.Submenu.Entries.Length > 0) {
            message := I18n.T("ConfirmDeleteSubmenu", entry.Key)
            if (MsgBox(message, this.Window.Title, "YesNo Icon? Default2 Owner" this.Window.Hwnd) != "Yes") {
                return
            }
        }
        selected.Entries.RemoveAt(selected.Index)
        index := Min(selected.Index, selected.Entries.Length)
        this.Refresh(index ? selected.Entries[index] : "")
    }
}
