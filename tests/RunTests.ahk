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
#Include %A_LineFile%\..\I18nTest.ahk
#Include %A_LineFile%\..\LauncherMenuFileTest.ahk
#Include %A_LineFile%\..\SettingsTest.ahk
#Include %A_LineFile%\..\SettingsWindowTest.ahk
#Include %A_LineFile%\..\StartupTest.ahk
#Include %A_LineFile%\..\UpdaterTest.ahk
#Include %A_LineFile%\..\AltImeTest.ahk
#Include %A_LineFile%\..\ChatterCancelTest.ahk
#Include %A_LineFile%\..\LauncherTest.ahk
#Include %A_LineFile%\..\DefaultSettingsTest.ahk

TestRunner.Run([MenuThemeTest, I18nTest, LauncherMenuFileTest, SettingsTest, SettingsWindowTest, StartupTest, UpdaterTest, AltImeTest, ChatterCancelTest, LauncherTest, DefaultSettingsTest])

class TestRunner {
    static TempDir := A_Temp "\AnyImeToysTests"

    ; 文字色を指定するANSIエスケープシーケンスの番号(0:標準の色)
    static Red := 31
    static Green := 32

    ; 各クラスの静的メソッドを、1つずつテストとして実行する
    ; BeforeEachとAfterEachが定義されている場合は、各テストの前後に実行する
    static Run(testClasses) {
        passed := 0
        failed := 0
        earlyExitHandler := ObjBindMethod(this, "OnEarlyExit")
        OnExit(earlyExitHandler)
        for testClass in testClasses {
            this.Write(testClass.Prototype.__Class)
            for name in testClass.OwnProps() {
                if (name = "__Init" || name = "BeforeEach" || name = "AfterEach" || !testClass.HasMethod(name)) {
                    continue
                }
                try {
                    this.ResetSettings()
                    if (testClass.HasMethod("BeforeEach")) {
                        testClass.BeforeEach()
                    }
                    try {
                        testClass.%name%()
                    } finally {
                        if (testClass.HasMethod("AfterEach")) {
                            testClass.AfterEach()
                        }
                    }
                    passed++
                    this.Write("  OK  " name, this.Green)
                } catch as e {
                    failed++
                    this.Write("  NG  " name, this.Red)
                    this.WriteError(e)
                }
            }
        }
        OnExit(earlyExitHandler, 0)
        this.DeleteTempDir()
        succeeded := failed = 0 && passed > 0
        this.Write("成功: " passed "件 / 失敗: " failed "件", succeeded ? this.Green : this.Red)
        ExitApp(succeeded ? 0 : 1)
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

    ; テスト対象のコードがExitAppを実行した場合に、成功として終了するのを防ぐ
    static OnEarlyExit(_reason, exitCode) {
        if (exitCode = 0) {
            this.Write("テストの途中で終了しました", this.Red)
            ExitApp(1)
        }
    }

    static WriteError(e) {
        if (e is Error) {
            SplitPath(e.File, &fileName)
            this.Write("      " fileName ":" e.Line " " e.Message (e.Extra = "" ? "" : " (" e.Extra ")"))
        } else {
            this.Write("      エラー以外の値がthrowされました")
        }
    }

    static Write(text, color := 0) {
        FileAppend(Chr(27) "[" color "m" text Chr(27) "[0m`n", "*", "UTF-8")
    }
}
