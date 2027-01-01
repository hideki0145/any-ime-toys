;------------------------------------------------------------
; PCの操作を快適にする機能をまとめたアプリ
;
; 機能:
;   AltIme  左Alt単押しでIME OFF、右Alt単押しでIME ON
;   VimIme  対象アプリで対象キー(既定はEsc 又は Ctrl+[)を押下するとIME OFF
;   ChatterCancel  キーボードのチャタリングによる入力を破棄
;   Launcher  トレイアイコンの左クリック 又は ホットキーで開くメニューからファイル/フォルダ/アプリを開く
;------------------------------------------------------------
#Requires AutoHotkey v2.0

; Ahk2Exeでコンパイルする際の設定
; BaseのパスはAhk2Exe.exeのフォルダからの相対パス
;@Ahk2Exe-Base ..\v2\AutoHotkey64.exe
;@Ahk2Exe-SetMainIcon %A_ScriptDir%\images\AnyImeToys.ico
; 206は、AutoHotkeyが一時停止中のトレイアイコンに使うリソースID
;@Ahk2Exe-AddResource %A_ScriptDir%\images\AnyImeToysSuspended.ico, 206
; 製品バージョンはコンパイルに使ったAutoHotkeyのバージョンのまま残す
;@Ahk2Exe-SetFileVersion 1.4.0
;@Ahk2Exe-SetName AnyImeToys
;@Ahk2Exe-SetDescription AnyImeToys
;@Ahk2Exe-SetCopyright AnyImeToys (c) 2026-2027 Hideki Miyamoto
;@Ahk2Exe-SetOrigFilename AnyImeToys.exe

; 既存のインスタンスが存在する場合、終了して新たにインスタンスを開始する
#SingleInstance Force

; 共通ライブラリ
#Include lib\Ime.ahk
#Include lib\ChatterLog.ahk
#Include lib\MenuPainter.ahk
#Include lib\MenuTheme.ahk
#Include lib\Settings.ahk
#Include lib\I18n.ahk
#Include lib\DialogIcon.ahk

; 画面の文言
#Include locales\Ja.ahk
#Include locales\En.ahk

; タスクトレイ
#Include lib\Startup.ahk
#Include lib\BuildInfo.ahk
#Include lib\VersionDialog.ahk
#Include lib\Updater.ahk
#Include lib\LauncherMenuFile.ahk
#Include lib\LauncherMenuDialog.ahk
#Include lib\LauncherMenuEditor.ahk
#Include lib\SettingsWindow.ahk
#Include lib\TrayMenu.ahk

; 機能
#Include features\AltIme.ahk
#Include features\VimIme.ahk
#Include features\ChatterCancel.ahk
#Include features\Launcher.ahk

; 以降に表示する文言の言語を決める
I18n.Start()

; MsgBoxにもアプリアイコンを表示する
DialogIcon.Start()

; 各機能とタスクトレイのメニューを開始する
AltIme.Start()
VimIme.Start()
ChatterCancel.Start()
Launcher.Start()
TrayMenu.Start([AltIme, VimIme, ChatterCancel, Launcher])
