# AnyImeToys

PCの操作を快適にする機能をまとめたアプリです。

AnyImeToys(/ˈeni ˈaɪmi tɔɪz/、エニィ アイミィ トイズ)の「Ime」は、「I / me(私)」とIMEの2つの意味を持ちます。

## Requirements

- [AutoHotkey v2](https://www.autohotkey.com/)

## Features

| 機能 | 動作 | 補足 |
| --- | --- | --- |
| AltIme | 左Alt単押しでIME OFF、右Alt単押しでIME ON | 他のキー 又は マウス操作(ボタン/ホイール)と組み合わせた場合 及び 長押しした場合は切り替えない |
| VimIme | VS Code上でCtrl+[ 又は Escと同時にIME OFF | 対象アプリは設定ファイルで変更できる(既定はVS Code 及び VS Code Insiders)。キー入力はそのまま渡す |

## Tray Menu

タスクトレイに常駐し、アイコンの右クリックメニューから次の操作ができます。

| メニュー | 動作 |
| --- | --- |
| AltIme | AltImeを有効 又は 無効にする(チェックありで有効) |
| VimIme | VimImeを有効 又は 無効にする(チェックありで有効) |
| 設定ファイルを開く | 設定ファイルを既定のアプリで開く(存在しない項目は既定値で書き込む) |
| 再読み込み | スクリプトを再起動し、設定ファイルの変更を反映する |
| 一時停止 | 全ての機能を一時的に停止 又は 再開する(チェックありで停止中) |
| スタートアップに登録 | Windowsサインイン時の自動起動を登録 又は 解除する(チェックありで登録済み) |
| 終了 | スクリプトを終了する |

- 登録先は `HKCU\Software\Microsoft\Windows\CurrentVersion\Run` の `AnyImeToys` です。管理者権限は不要です。
- 管理者権限で動作しているウィンドウ上では、各機能は動作しません。
- 別の場所のexe 又は スクリプトが登録済みの場合や、タスクマネージャーで無効にされている場合はチェックなしで表示し、選択すると実行中のものに登録し直します。

## Settings

設定は `%APPDATA%\AnyImeToys\AnyImeToys.ini` に保存します。ファイル 又は 項目が存在しない場合は既定値で動作します。

```ini
[AltIme]
Enabled=1
LongPressTime=1000
[VimIme]
Enabled=1
TargetApps=Code.exe,Code - Insiders.exe
```

| 項目 | 内容 | 既定値 |
| --- | --- | --- |
| `Enabled` | 機能の有効(1) 又は 無効(0)。トレイメニューで切り替えると保存し、次回起動時に復元する | `1` |
| `LongPressTime` | AltImeでAltをこの時間(ミリ秒)を超えて押下してから離した場合は切り替えない。0で長押しを判定しない | `1000` |
| `TargetApps` | VimImeの対象アプリのexe名(カンマ区切り) | `Code.exe,Code - Insiders.exe` |

- 設定ファイルを編集した場合は、トレイメニューの「再読み込み」で反映されます。

## Files

| ファイル | 内容 |
| --- | --- |
| `AnyImeToys.ahk` | メインスクリプト(ここから起動) |
| `features/AltIme.ahk` | 左右AltでのIME ON/OFF |
| `features/VimIme.ahk` | VS Code上のCtrl+[ 又は EscでのIME OFF |
| `images/AnyImeToys.ico` | アイコン(exeのアイコン。未コンパイル時はトレイアイコンに使用) |
| `images/AnyImeToys.png` | アイコンの元画像 |
| `lib/Ime.ahk` | IMEの制御 |
| `lib/Settings.ahk` | 設定ファイルの読み書き |
| `lib/Startup.ahk` | スタートアップ登録(HKCUのRunキー) |
| `lib/TrayMenu.ahk` | タスクトレイのアイコンとメニュー(機能の切り替え/一時停止/スタートアップ登録) |

## Compile

```PowerShell
& "$env:LOCALAPPDATA\Programs\AutoHotkey\Compiler\Ahk2Exe.exe" /in ".\AnyImeToys.ahk"
```

- ベースファイル/アイコン/バージョン情報は `AnyImeToys.ahk` の `;@Ahk2Exe-` で始まるディレクティブで指定しています。
- ベースファイルは `Ahk2Exe.exe` のフォルダから見た `..\v2\AutoHotkey64.exe` を使います(AutoHotkey v2の標準のインストール先の構成)。

## Copyright

(c) 2026 Hideki Miyamoto
