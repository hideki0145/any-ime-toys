;------------------------------------------------------------
; ランチャーのメニューの項目の読み書き
;
; 設定ファイルの[LauncherMenu]と[LauncherMenu.名前]のセクションのみを書き換える
; 変更していない行と「;」を付けた行は、元の文字のまま残す
;------------------------------------------------------------
#Requires AutoHotkey v2.0

#Include %A_LineFile%\..\I18n.ahk
#Include %A_LineFile%\..\Settings.ahk

class LauncherMenuFile {
    static Section := "LauncherMenu"

    ; メニューの項目を読み込む
    ; 項目のTypeは次のいずれか
    ;   item       ファイル/フォルダ/アプリ
    ;   separator  区切り線
    ;   submenu    サブメニュー(Submenuに中の項目を保持する)
    ;   text       「;」を付けた行など、メニューに表示しない行
    static Read() {
        text := this.ReadText()
        groups := Map()
        groups.CaseSense := "Off"
        order := []
        for block in this.SplitSections(text) {
            if (this.IsMenuSection(block.Name) && !groups.Has(block.Name)) {
                groups[block.Name] := this.ParseEntries(block)
                order.Push(block.Name)
            }
        }
        root := groups.Has(this.Section) ? groups[this.Section] : this.CreateGroup(this.Section)
        placed := Map()
        placed.CaseSense := "Off"
        for entry in root.Entries {
            name := entry.Type = "item" ? this.GetSubmenuName(entry.Value) : ""
            if (name != "") {
                if (!groups.Has(name)) {
                    groups[name] := this.CreateGroup(name)
                }
                entry.Type := "submenu"
                entry.Submenu := groups[name]
                placed[name] := true
            }
        }
        ; 位置を指定していないサブメニューも並べ替えられるように、メニューの表示と同じ位置に加える
        for name in order {
            if (name != this.Section && !placed.Has(name)) {
                if (this.HasVisibleEntry(root)) {
                    root.Entries.Push(this.CreateSeparator())
                }
                label := RegExReplace(SubStr(name, StrLen(this.Section) + 2), "=|^[;\[]|^-$", "_")
                entry := this.CreateEntry("submenu", label "=[" name "]", label, "[" name "]")
                entry.Submenu := groups[name]
                root.Entries.Push(entry)
            }
        }
        launcherMenu := { Root: root, Source: this.GetMenuText(text) }
        launcherMenu.InitialText := this.Render(launcherMenu)
        return launcherMenu
    }

    static IsChanged(launcherMenu) {
        return this.Render(launcherMenu) !== launcherMenu.InitialText
    }

    ; 保存前の内容を、拡張子に.bakを付けたファイルに残す
    static Write(launcherMenu) {
        text := this.ReadText()
        ; 読み込んだ後に設定ファイルで編集された項目を失わないように、上書きしない
        if (this.GetMenuText(text) !== launcherMenu.Source) {
            throw Error(I18n.T("LauncherMenuConflict"))
        }
        newText := this.ReplaceSections(text, launcherMenu)
        DirCreate(Settings.Dir)
        if (FileExist(Settings.Path)) {
            FileCopy(Settings.Path, Settings.Path ".bak", true)
        }
        ; UTF-16 LE(BOM付き)以外では、日本語が文字化けする
        temporaryPath := Settings.Path ".tmp"
        output := FileOpen(temporaryPath, "w", "UTF-16")
        output.Write(newText)
        output.Close()
        FileMove(temporaryPath, Settings.Path, true)
        launcherMenu.Source := this.GetMenuText(newText)
        launcherMenu.InitialText := this.Render(launcherMenu)
    }

    static ReadText() {
        if (!FileExist(Settings.Path)) {
            return ""
        }
        ; BOMがない場合は、IniReadと同じくWindowsの既定の文字コードとして読み込む
        text := FileRead(Settings.Path, "CP0")
        return text = "" || SubStr(text, -1) = "`n" ? text : text "`r`n"
    }

    ; セクションごとに分割する(先頭のセクションより前の行は、Nameを空にする)
    ;   text  ReadTextで読み込んだ、改行で終わる内容
    static SplitSections(text) {
        blocks := [{ Name: "", Header: "", Lines: [] }]
        for line in StrSplit(SubStr(text, 1, -1), "`n") {
            if (RegExMatch(line, "^\s*\[(.*)\]", &match)) {
                blocks.Push({ Name: Trim(match[1]), Header: line, Lines: [] })
            } else {
                blocks[-1].Lines.Push(line)
            }
        }
        return blocks
    }

    static IsMenuSection(name) {
        return name = this.Section || InStr(name, this.Section ".") = 1
    }

    static CreateGroup(name) {
        return { Name: name, Entries: [], Trailing: [] }
    }

    ;   raw  設定ファイルに書き込む行
    static CreateEntry(type, raw, key := "", value := "") {
        return { Type: type, Raw: raw, Key: key, Value: value, Leading: [], Submenu: "" }
    }

    static ParseEntries(block) {
        group := this.CreateGroup(block.Name)
        blankLines := []
        for line in block.Lines {
            line := RTrim(line, "`r")
            if (Trim(line) = "") {
                blankLines.Push(line)
                continue
            }
            if (!(line ~= "^\s*;") && RegExMatch(line, "^\s*([^=]+?)\s*=\s*(.*?)\s*$", &match)) {
                entry := this.CreateEntry(match[1] = "-" ? "separator" : "item", line, match[1], match[2])
            } else {
                entry := this.CreateEntry("text", line)
            }
            entry.Leading := blankLines
            group.Entries.Push(entry)
            blankLines := []
        }
        group.Trailing := blankLines
        return group
    }

    ; パス/引数/アイコンのパスに分割する
    static SplitTarget(value) {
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

    ; SplitTargetで分割する前の形式に戻す(使用できない文字を含む場合は空文字を返す)
    static JoinTarget(target) {
        value := target.Arguments = "" ? target.Path : '"' target.Path '" ' target.Arguments
        if (target.Icon != "") {
            value .= " | " target.Icon
        }
        isValid := this.IsSameTarget(this.SplitTarget(value), target) && this.GetSubmenuName(value) = ""
        return isValid ? value : ""
    }

    static IsSameTarget(a, b) {
        return a.Path == b.Path && a.Arguments == b.Arguments && a.Icon == b.Icon
    }

    static IsValidLabel(label) {
        return label != "" && label != "-" && !(label ~= "=|^[;\[]")
    }

    ; サブメニューのセクション名を返す(サブメニューではない場合は空文字)
    static GetSubmenuName(value) {
        return RegExMatch(value, "i)^\[(" this.Section "\..+)\]$", &match) ? match[1] : ""
    }

    static CreateItem(label, value) {
        return this.CreateEntry("item", label "=" value, label, value)
    }

    static CreateSeparator() {
        return this.CreateEntry("separator", "-=", "-")
    }

    ; 空のサブメニューを、他のサブメニューと重複しないセクション名で作成する
    static CreateSubmenu(launcherMenu, label) {
        names := Map()
        names.CaseSense := "Off"
        for group in this.GetGroups(launcherMenu) {
            names[group.Name] := true
        }
        baseName := this.Section "." StrReplace(label, "]", "_")
        name := baseName
        while (names.Has(name)) {
            name := baseName "_" (A_Index + 1)
        }
        entry := this.CreateEntry("submenu", label "=[" name "]", label, "[" name "]")
        entry.Submenu := this.CreateGroup(name)
        return entry
    }

    ; 項目の表示名と値を変更する(同じ場合は元の行を変えない)
    static Change(entry, label, value) {
        if (entry.Key !== label || entry.Value !== value) {
            entry.Key := label
            entry.Value := value
            entry.Raw := label "=" value
        }
    }

    static HasVisibleEntry(group) {
        for entry in group.Entries {
            if (entry.Type = "separator" || entry.Type = "submenu" || entry.Value != "") {
                return true
            }
        }
        return false
    }

    ; 設定ファイルに書き込む順のグループを返す
    static GetGroups(launcherMenu) {
        groups := [launcherMenu.Root]
        names := Map()
        names.CaseSense := "Off"
        for entry in launcherMenu.Root.Entries {
            if (entry.Type = "submenu" && !names.Has(entry.Submenu.Name)) {
                names[entry.Submenu.Name] := true
                groups.Push(entry.Submenu)
            }
        }
        return groups
    }

    static Render(launcherMenu) {
        text := ""
        for group in this.GetGroups(launcherMenu) {
            text .= "[" group.Name "]`n"
            for line in this.RenderLines(group, "") {
                text .= line "`n"
            }
        }
        return text
    }

    static RenderLines(group, lineEnd) {
        lines := []
        for entry in group.Entries {
            for line in entry.Leading {
                lines.Push(line lineEnd)
            }
            lines.Push(entry.Raw lineEnd)
        }
        for line in group.Trailing {
            lines.Push(line lineEnd)
        }
        return lines
    }

    ; 競合を判定するために、メニューのセクションの空行以外の内容を返す
    static GetMenuText(text) {
        menuText := ""
        for block in this.SplitSections(text) {
            if (this.IsMenuSection(block.Name)) {
                menuText .= "[" block.Name "]`n"
                for line in block.Lines {
                    if (Trim(line, " `t`r") != "") {
                        menuText .= RTrim(line, "`r") "`n"
                    }
                }
            }
        }
        return menuText
    }

    static ReplaceSections(text, launcherMenu) {
        remaining := Map()
        remaining.CaseSense := "Off"
        groups := this.GetGroups(launcherMenu)
        for group in groups {
            remaining[group.Name] := group
        }
        seen := Map()
        seen.CaseSense := "Off"
        lines := []
        for block in this.SplitSections(text) {
            ; 同じ名前のセクションが複数ある場合、Windowsは先頭のものだけを使う
            isTarget := this.IsMenuSection(block.Name) && !seen.Has(block.Name)
            seen[block.Name] := true
            if (isTarget && !remaining.Has(block.Name)) {
                continue
            }
            if (block.Header != "") {
                lines.Push(block.Header)
            }
            lines.Push((isTarget ? this.RenderLines(remaining.Delete(block.Name), "`r") : block.Lines)*)
        }
        for group in groups {
            if (remaining.Has(group.Name)) {
                lines.Push("[" group.Name "]`r", this.RenderLines(group, "`r")*)
            }
        }
        newText := ""
        for line in lines {
            newText .= line "`n"
        }
        return newText
    }
}
