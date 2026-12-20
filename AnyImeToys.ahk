;------------------------------------------------------------
; PCの操作を快適にする機能をまとめたアプリ
;
; 機能:
;   AltIme  左Alt単押しでIME OFF、右Alt単押しでIME ON
;   VimIme  VS Code上でCtrl+[ 又は Escと同時にIME OFF
;------------------------------------------------------------
#Requires AutoHotkey v2.0

; 既存のインスタンスが存在する場合、終了して新たにインスタンスを開始する
#SingleInstance Force

; スクリプトのタスクトレイアイコンを非表示にする
#NoTrayIcon

; 共通ライブラリ
#Include lib\Ime.ahk

; 機能
#Include features\AltIme.ahk
#Include features\VimIme.ahk

; 各機能を開始する
AltIme.Start()
VimIme.Start()
