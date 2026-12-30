;------------------------------------------------------------
; 自動テストの実行
;
; 結果を標準出力に書き込む
; 1件でも失敗した場合 又は テストが1件もない場合は、終了コード1で終了する
;------------------------------------------------------------
#Requires AutoHotkey v2.0
#ErrorStdOut "UTF-8"
; 既定ではダイアログを表示して止まる
#Warn All, StdOut

; クラスの初期化で発生したエラーも扱えるように、#Includeより前に登録する
OnError(ObjBindMethod(TestRunner, "OnUnhandledError"))

#Include %A_LineFile%\..\Assert.ahk
#Include %A_LineFile%\..\..\lib\Settings.ahk
#Include %A_LineFile%\..\MenuThemeTest.ahk
#Include %A_LineFile%\..\SettingsTest.ahk
#Include %A_LineFile%\..\ChatterCancelTest.ahk
#Include %A_LineFile%\..\LauncherTest.ahk

TestRunner.Run([MenuThemeTest, SettingsTest, ChatterCancelTest, LauncherTest])

class TestRunner {
    static TempDir := A_Temp "\AnyImeToysTests"

    ; 各クラスの静的メソッドを、1つずつテストとして実行する
    ; BeforeEachが定義されている場合は、各テストの前に実行する
    static Run(testClasses) {
        passed := 0
        failed := 0
        for testClass in testClasses {
            this.Write(testClass.Prototype.__Class)
            for name in testClass.OwnProps() {
                if (name = "__Init" || name = "BeforeEach" || !testClass.HasMethod(name)) {
                    continue
                }
                try {
                    this.ResetSettings()
                    if (testClass.HasMethod("BeforeEach")) {
                        testClass.BeforeEach()
                    }
                    testClass.%name%()
                    passed++
                    this.Write("  OK  " name)
                } catch as e {
                    failed++
                    this.Write("  NG  " name)
                    this.WriteError(e)
                }
            }
        }
        this.DeleteTempDir()
        this.Write("成功: " passed "件 / 失敗: " failed "件")
        ExitApp(failed = 0 && passed > 0 ? 0 : 1)
    }

    ; 実際の設定ファイルを読み書きしないように、一時フォルダの空の状態から始める
    static ResetSettings() {
        this.DeleteTempDir()
        Settings.Dir := this.TempDir
        Settings.Path := this.TempDir "\AnyImeToys.ini"
    }

    static DeleteTempDir() {
        if (DirExist(this.TempDir)) {
            DirDelete(this.TempDir, true)
        }
    }

    ; ダイアログを表示して止まらないように、テスト以外の場所で発生したエラーを書き込んで終了する
    static OnUnhandledError(e, _mode) {
        this.WriteError(e)
        ExitApp(1)
    }

    static WriteError(e) {
        if (e is Error) {
            SplitPath(e.File, &fileName)
            this.Write("      " fileName ":" e.Line " " e.Message (e.Extra = "" ? "" : " (" e.Extra ")"))
        } else {
            this.Write("      エラー以外の値がthrowされました")
        }
    }

    static Write(text) {
        FileAppend(text "`n", "*", "UTF-8")
    }
}
