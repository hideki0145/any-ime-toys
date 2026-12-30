;------------------------------------------------------------
; チャタリングの記録
;
; 検出した日時/キー/間隔をメモリ上に記録し、ウィンドウに新しい順で表示する
; ファイルには保存しないため、スクリプトを終了すると消える
;------------------------------------------------------------
#Requires AutoHotkey v2.0

#Include %A_LineFile%\..\I18n.ahk

class ChatterLog {
    ; 記録する最大件数(0:制限しない)
    static MaxCount := 0

    ; 古い順の記録
    static Entries := []

    static Window := 0
    static ListView := 0

    ;   key       仮想キーコード
    ;   interval  前回の押下からの間隔(ミリ秒)
    static Add(key, interval) {
        entry := [FormatTime(, "yyyy/MM/dd HH:mm:ss"), GetKeyName(Format("vk{:X}", key)), interval]
        this.Entries.Push(entry)
        if (this.MaxCount > 0 && this.Entries.Length > this.MaxCount) {
            this.Entries.RemoveAt(1)
        }
        if (this.Window) {
            ; キー入力の処理を滞らせないように、表示の更新は後で実行する
            SetTimer(ObjBindMethod(this, "InsertRow", entry), -1)
        }
    }

    static Show() {
        if (!this.Window) {
            this.CreateWindow()
        }
        this.Window.Show()
    }

    static CreateWindow() {
        this.Window := Gui(, I18n.T("ChatterLogTitle"))
        this.ListView := this.Window.AddListView("w360 h300", [I18n.T("ChatterLogTime"), I18n.T("ChatterLogKey"), I18n.T("ChatterLogInterval")])
        this.ListView.ModifyCol(1, 150)
        this.ListView.ModifyCol(2, 100)
        this.ListView.ModifyCol(3, "80 Integer")
        clearButton := this.Window.AddButton("w80", I18n.T("ChatterLogClear"))
        clearButton.OnEvent("Click", (*) => this.Clear())
        for entry in this.Entries {
            this.InsertRow(entry)
        }
    }

    static InsertRow(entry) {
        this.ListView.Insert(1, , entry*)
        if (this.MaxCount > 0 && this.ListView.GetCount() > this.MaxCount) {
            this.ListView.Delete(this.MaxCount + 1)
        }
    }

    static Clear() {
        this.Entries := []
        this.ListView.Delete()
    }
}
