;------------------------------------------------------------
; 設定ウィンドウ
;
; 変更した項目のみを設定ファイルに保存し、スクリプトを再読み込みして反映する
; 設定ファイルを既定のアプリで開く
;------------------------------------------------------------
#Requires AutoHotkey v2.0

#Include %A_LineFile%\..\I18n.ahk
#Include %A_LineFile%\..\MenuTheme.ahk
#Include %A_LineFile%\..\Settings.ahk

class SettingsWindow {
    static Window := 0

    ; 各項目の保存先、開いたときの値、入力された値を返す関数
    static Fields := []

    ; ウィンドウを開いた後に、設定ファイルを開いたかどうか
    static FileOpened := false

    ;   features  機能のクラスの配列
    static Show(appName, features) {
        if (!this.Window) {
            this.CreateWindow(appName, features)
        }
        this.Window.Show()
    }

    static CreateWindow(appName, features) {
        this.Fields := []
        this.FileOpened := false
        this.Window := Gui(, appName " - " I18n.T("Settings"))
        this.Window.MarginX := 14
        this.Window.MarginY := 14
        this.Window.OnEvent("Close", (*) => this.Close())
        this.Window.OnEvent("Escape", (*) => this.Close())

        tabs := this.Window.AddTab3("w450", [I18n.T("GeneralTab")])
        this.AddGeneralTab()
        tabs.UseTab()

        openFileButton := this.Window.AddButton("xm", I18n.T("OpenSettingsFile"))
        openFileButton.OnEvent("Click", (*) => this.OpenFile(appName, features))
        buttonWidth := 80
        tabs.GetPos(&tabX, , &tabWidth)
        okX := tabX + tabWidth - buttonWidth * 2 - this.Window.MarginX
        okButton := this.Window.AddButton("Default yp x" okX " w" buttonWidth, I18n.T("OkButton"))
        okButton.OnEvent("Click", (*) => this.Apply(appName))
        cancelButton := this.Window.AddButton("x+m yp w" buttonWidth, I18n.T("CancelButton"))
        cancelButton.OnEvent("Click", (*) => this.Close())
    }

    static AddGeneralTab() {
        this.AddChoice("Section", I18n.T("LanguageLabel"), I18n.Section, "Language", I18n.DefaultLanguage, [
            ["system", I18n.T("UseWindowsSetting")],
            ["ja", "日本語"],
            ["en", "English"]
        ])
        this.AddChoice("xs", I18n.T("ThemeLabel"), MenuTheme.Section, "Theme", MenuTheme.DefaultTheme, [
            ["system", I18n.T("UseWindowsSetting")],
            ["light", I18n.T("LightTheme")],
            ["dark", I18n.T("DarkTheme")]
        ])
    }

    ; 選択肢から1つを選ぶ項目を追加する
    ;   position  見出しの位置を指定するオプション
    ;   choices   [設定ファイルの値, 表示名]の配列
    static AddChoice(position, label, section, key, default, choices) {
        current := Settings.ReadString(section, key, default)
        texts := []
        selected := 0
        for choice in choices {
            texts.Push(choice[2])
            ; 使用できない値の場合は、動作に合わせて既定値を選択する
            if (choice[1] = current || (!selected && choice[1] = default)) {
                selected := A_Index
            }
        }
        this.Window.AddText(position " w150", label)
        control := this.Window.AddDropDownList("x+0 yp-4 w260 Choose" selected, texts)
        this.AddField(section, key, (*) => choices[control.Value][1])
    }

    static AddField(section, key, getValue) {
        this.Fields.Push({ Section: section, Key: key, Initial: getValue(), GetValue: getValue })
    }

    static Apply(appName) {
        try {
            changed := this.Save()
        } catch as e {
            MsgBox(I18n.T("SaveSettingsFailed") "`n" e.Message, appName, "Icon! Owner" this.Window.Hwnd)
            return
        }
        this.Close()
        ; 設定ファイルを直接編集した内容も反映する
        if (changed || this.FileOpened) {
            Reload()
        }
    }

    ; 開いたときから変更した項目を保存し、変更があったかどうかを返す
    static Save() {
        changed := false
        for field in this.Fields {
            value := field.GetValue()
            ; 大文字小文字だけの変更も保存する
            if (value !== field.Initial) {
                Settings.WriteString(field.Section, field.Key, value)
                changed := true
            }
        }
        return changed
    }

    ; 編集できるように、存在しない項目を既定値で書き込んでから開く
    static OpenFile(appName, features) {
        try {
            I18n.WriteDefaultSettings()
            MenuTheme.WriteDefaultSettings()
            for feature in features {
                feature.WriteDefaultSettings()
            }
            Run('"' Settings.Path '"')
            this.FileOpened := true
        } catch as e {
            MsgBox(I18n.T("OpenSettingsFailed") "`n" e.Message, appName, "Icon! Owner" this.Window.Hwnd)
        }
    }

    ; 次に開いたときに設定ファイルから読み直すため、ウィンドウを残さない
    static Close() {
        this.Window.Destroy()
        this.Window := 0
    }
}
