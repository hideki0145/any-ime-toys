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

## Files

| ファイル | 内容 |
| --- | --- |
| `AnyImeToys.ahk` | メインスクリプト(ここから起動) |
| `features/AltIme.ahk` | 左右AltでのIME ON/OFF |
| `features/VimIme.ahk` | VS Code上のCtrl+[ 又は EscでのIME OFF |
| `images/AnyImeToys.ico` | exe用アイコン(Ahk2Exeの /icon で指定) |
| `images/AnyImeToys.png` | アイコンの元画像 |
| `lib/Ime.ahk` | IMEの制御 |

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
