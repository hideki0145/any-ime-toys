# AnyImeToys

PCの操作を快適にする機能をまとめたアプリです。

AnyImeToys(/ˈeni ˈaɪmi tɔɪz/、エニィ アイミィ トイズ)の「Ime」は、「I / me(私)」とIMEの2つの意味を持ちます。

## Requirements

- [AutoHotkey v2](https://www.autohotkey.com/)

## Features

| 機能 | 動作 | 補足 |
| --- | --- | --- |
| AltIme | 左Alt単押しでIME OFF、右Alt単押しでIME ON | 他のキー 又は マウスボタンと組み合わせた場合は切り替えない |
| VimIme | VS Code上でCtrl+[ 又は Escと同時にIME OFF | Insiders版も対象。キー入力はそのまま渡す |

## Tray Menu

タスクトレイに常駐し、アイコンの右クリックメニューから次の操作ができます。

| メニュー | 動作 |
| --- | --- |
| AltIme | AltImeを有効 又は 無効にする(チェックありで有効) |
| VimIme | VimImeを有効 又は 無効にする(チェックありで有効) |
| 一時停止 | 全ての機能を一時的に停止 又は 再開する(チェックありで停止中) |
| スタートアップに登録 | Windowsサインイン時の自動起動を登録 又は 解除する(チェックありで登録済み) |
| 終了 | スクリプトを終了する |

- 登録先は `HKCU\Software\Microsoft\Windows\CurrentVersion\Run` の `AnyImeToys` です。管理者権限は不要です。
- 管理者権限で動作しているウィンドウ上では、各機能は動作しません。
- 別の場所のexe 又は スクリプトが登録済みの場合や、タスクマネージャーで無効にされている場合はチェックなしで表示し、選択すると実行中のものに登録し直します。

## Settings

トレイメニューで切り替えた各機能の有効/無効は `%APPDATA%\AnyImeToys\AnyImeToys.ini` に保存し、次回起動時に復元します。`Enabled` は1で有効、0で無効です。ファイルが存在しない場合は全ての機能が有効になります。

```ini
[AltIme]
Enabled=1
[VimIme]
Enabled=1
```

## Files

| ファイル | 内容 |
| --- | --- |
| `AnyImeToys.ahk` | メインスクリプト(ここから起動) |
| `features/AltIme.ahk` | 左右AltでのIME ON/OFF |
| `features/VimIme.ahk` | VS Code上のCtrl+[ 又は EscでのIME OFF |
| `images/AnyImeToys.ico` | アイコン(Ahk2Exeの /icon で指定。未コンパイル時はトレイアイコンに使用) |
| `images/AnyImeToys.png` | アイコンの元画像 |
| `lib/Ime.ahk` | IMEの制御 |
| `lib/Settings.ahk` | 設定ファイルの読み書き |
| `lib/Startup.ahk` | スタートアップ登録(HKCUのRunキー) |
| `lib/TrayMenu.ahk` | タスクトレイのアイコンとメニュー(機能の切り替え/一時停止/スタートアップ登録) |

## Compile

```PowerShell
& "$env:LOCALAPPDATA\Programs\AutoHotkey\Compiler\Ahk2Exe.exe" `
    /in ".\AnyImeToys.ahk" `
    /out ".\AnyImeToys.exe" `
    /icon ".\images\AnyImeToys.ico" `
    /base "$env:LOCALAPPDATA\Programs\AutoHotkey\v2\AutoHotkey64.exe"
```

## Copyright

(c) 2026 Hideki Miyamoto
