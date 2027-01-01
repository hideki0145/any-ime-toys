# AnyImeToys

PCの操作を快適にする機能をまとめたアプリです。

AnyImeToys(/ˈeni ˈaɪmi tɔɪz/、エニィ アイミィ トイズ)の「Ime」は、「I / me(私)」とIMEの2つの意味を持ちます。

## Requirements

- [AutoHotkey v2](https://www.autohotkey.com/)

## Features

| 機能 | 動作 | 補足 |
| --- | --- | --- |
| AltIme | 左Alt単押しでIME OFF、右Alt単押しでIME ON | 他のキー 又は マウス操作(ボタン/ホイール)と組み合わせた場合 及び 長押しした場合は切り替えない。除外アプリは設定で変更できる(既定はなし) |
| VimIme | 対象アプリで対象キーを押下するとIME OFF | 対象アプリ 及び 対象キーは設定で変更できる(既定のアプリはVS Code 及び VS Code Insiders、既定のキーはEsc 又は Ctrl+[)。キー入力はそのまま渡す |
| ChatterCancel | 同じキーを前回押下してから一定時間未満で再び押下した場合に、チャタリングとみなして破棄する | 既定は無効。間隔は設定で変更できる。間に別のキーを押下した場合/キーリピート/修飾キー/ソフトウェアが送信したキーは破棄しない |
| Launcher | アイコンの左クリック 又は ホットキーで開くメニューから、登録したファイル/フォルダ/アプリを開く | 項目を登録した場合のみ動作する。ホットキーは設定で指定する(既定はなし)。一時停止中も左クリックでは使える |

## Tray Menu

タスクトレイに常駐し、アイコンの右クリックメニューから次の操作ができます。

| メニュー | 動作 |
| --- | --- |
| AltIme | AltImeを有効 又は 無効にする(チェックありで有効) |
| VimIme | VimImeを有効 又は 無効にする(チェックありで有効) |
| ChatterCancel | ChatterCancelを有効 又は 無効にする(チェックありで有効) |
| 設定 | 設定ウィンドウを開く |
| 再読み込み | スクリプトを再起動し、設定ファイルの変更を反映する |
| チャタリングの記録を表示 | ChatterCancelが破棄した押下の日時/キー/間隔を新しい順に表示する。記録はファイルに保存せず、終了 又は 再読み込みで消える |
| 一時停止 | 全ての機能を一時的に停止 又は 再開する(チェックありで停止中) |
| スタートアップに登録 | Windowsサインイン時の自動起動を登録 又は 解除する(チェックありで登録済み) |
| バージョン情報 | バージョン/コミット/日時/AutoHotkeyのバージョン/Windowsのバージョンを表示する。[コピー(C)]ボタンで内容をクリップボードにコピーする |
| 更新を確認 | 最新のReleaseを確認し、新しいバージョンがある場合は、確認の上でexeを入れ替えて再起動する |
| リリースページを開く | GitHubのリリースページをブラウザで開く |
| 終了 | スクリプトを終了する |

- アイコンにマウスを合わせると、バージョンと動作しているAutoHotkeyのバージョンを表示します(未コンパイル時はAutoHotkeyのバージョンのみ)。
- 「バージョン情報」のコミットと日時は、GitHub Actionsでコンパイルしたexeでのみ表示します。バージョンは未コンパイル時は表示しません。
- 「更新を確認」はexeでのみ表示します。選択したときだけGitHubに接続し、入れ替えるのはexeのみです。exeのあるフォルダに書き込めない場合は更新できません。
- 登録先は `HKCU\Software\Microsoft\Windows\CurrentVersion\Run` の `AnyImeToys` です。管理者権限は不要です。
- 管理者権限で動作しているウィンドウ上では、各機能は動作しません。
- 別の場所のexe 又は スクリプトが登録済みの場合や、タスクマネージャーで無効にされている場合はチェックなしで表示し、選択すると実行中のものに登録し直します。

## Settings

設定は `%APPDATA%\AnyImeToys\AnyImeToys.ini` に保存します。ファイル 又は 項目が存在しない場合は既定値で動作します。

```ini
[General]
Language=system
Theme=system
[AltIme]
Enabled=1
LongPressTime=1000
ExcludeApps=
[VimIme]
Enabled=1
TargetApps=Code.exe,Code - Insiders.exe
TargetKeys=Esc,^[
[ChatterCancel]
Enabled=0
DownUpDownTime=50
LogChatter=1
LogMax=1000
[Launcher]
OpenKeys=
OpenMonitor=focus
```

| 項目 | 設定ウィンドウの項目名 | 内容 | 既定値 |
| --- | --- | --- | --- |
| `Language` | 言語 | 画面の言語(`ja` / `en` / `system`。詳細は「画面の言語」を参照) | `system` |
| `Theme` | メニューの色 | Launcherのメニューとトレイメニューの色(`light` / `dark` / `system`。詳細は「メニューの色」を参照) | `system` |
| `Enabled` | (機能名)を有効にする | 機能の有効(1) 又は 無効(0)。トレイメニューで切り替えると保存し、次回起動時に復元する | `1`(ChatterCancelは `0`) |
| `LongPressTime` | 長押しとみなす時間 | AltImeでAltをこの時間(ミリ秒)を超えて押下してから離した場合は切り替えない。0で長押しを判定しない | `1000` |
| `ExcludeApps` | 除外アプリ | AltImeの除外アプリのexe名(カンマ区切り。例: `mstsc.exe,vmconnect.exe`) | なし |
| `TargetApps` | 対象アプリ | VimImeの対象アプリのexe名(カンマ区切り) | `Code.exe,Code - Insiders.exe` |
| `TargetKeys` | 対象キー | VimImeの対象キー(カンマ区切り。[AutoHotkeyのホットキーの表記](https://www.autohotkey.com/docs/v2/Hotkeys.htm)で指定する。例: `^[` はCtrl+[) | `Esc,^[` |
| `DownUpDownTime` | チャタリングとみなす間隔 | ChatterCancelで同じキーを前回押下してからこの時間(ミリ秒)未満で再び押下した場合に破棄する | `50` |
| `LogChatter` | 破棄した押下を記録する | ChatterCancelが破棄した押下を記録する(1) 又は 記録しない(0) | `1` |
| `LogMax` | 記録の最大件数 | ChatterCancelの記録の最大件数。超えた場合は古いものから削除する。0で制限しない | `1000` |
| `OpenKeys` | メニューを開くキー | Launcherのメニューを開くホットキー(カンマ区切り。詳細は「ホットキーで開く」を参照) | なし |
| `OpenMonitor` | 表示するモニタ | Launcherのメニューをホットキーで開くときのモニタ(`focus` / `cursor` / `primary`。詳細は「ホットキーで開く」を参照) | `focus` |

- これらの項目は、トレイメニューの「設定」で開く設定ウィンドウで変更できます。[OK]ボタンを押下すると、変更した項目を保存し、再読み込みして反映します。
- Launcherのメニューの項目は、設定ウィンドウの「Launcher」タブ 又は 設定ファイルで登録します。設定ウィンドウで項目を変更して保存すると、保存前の内容を `AnyImeToys.ini.bak` に残します。
- 設定ウィンドウの[設定ファイルを開く]ボタンを押下すると、設定ファイルを既定のアプリで開きます(存在しない項目は既定値で書き込みます)。
- 設定ファイルを編集した場合は、設定ウィンドウの[OK]ボタン 又は トレイメニューの「再読み込み」で反映されます。

### 画面の言語

`[General]` セクションの `Language` で、メニューやメッセージなどの言語を選択できます。

| 値 | 内容 |
| --- | --- |
| `ja` | 日本語 |
| `en` | 英語 |
| `system` | Windowsの表示言語を使用(既定)。日本語の場合は日本語、それ以外の場合は英語で表示する |

- 設定ファイルの変更は、トレイメニューの「再読み込み」で反映されます。
- メッセージのボタンやエラーの詳細など、Windows 又は AutoHotkeyが用意する文言の言語は変わりません。

### メニューの色

`[General]` セクションの `Theme` で、Launcherのメニューとトレイメニューの色を選択できます。

| 値 | 内容 |
| --- | --- |
| `light` | ライト |
| `dark` | ダーク |
| `system` | Windowsテーマを使用(既定)。Windowsの設定でタスクバーがダークの場合はダーク、ライトの場合はライトで表示する |

- 設定ファイル 又は Windowsの設定の変更は、次にメニューを開いたときに反映されます。「再読み込み」は不要です。
- トレイメニューの色はWindowsの非公開の機能で切り替えるため、Windowsのバージョンによっては、ダークを選択してもライトのまま表示される場合があります。
- 設定ウィンドウや「バージョン情報」などのダイアログの色は変わりません。

### Launcher

設定ウィンドウの「Launcher」タブで、項目/区切り線/サブメニューを追加できます。

設定ファイルでは、 `[LauncherMenu]` セクションに `表示名=パス` の形式で登録します。 `[LauncherMenu.名前]` セクションに登録した項目は、サブメニューにまとめて表示します。

```ini
[LauncherMenu]
サンプル.xlsx=\\ServerName\ShareName\サンプル 資料.xlsx
-=
フォルダ=[LauncherMenu.フォルダ]
アプリを指定=[LauncherMenu.アプリを指定]
-=
サンプル.csv=C:\Path\To\サンプル.csv
[LauncherMenu.フォルダ]
サンプルフォルダ=C:\Path\To\Folder\ | C:\Path\To\サンプル.ico
-=
ドキュメント=%USERPROFILE%\Documents\
[LauncherMenu.アプリを指定]
サンプル.txt="%WINDIR%\notepad.exe" "C:\Path\To\サンプル.txt"
```

- 項目は設定ファイルに書いた順に表示します。
- 区切り線を入れる場合は、その位置に `-=` と書きます。サブメニューの中でも使えます。
- サブメニューの位置は、 `[LauncherMenu]` セクションに `表示名=[LauncherMenu.名前]` の形式で指定します。指定しない場合は、メニューの末尾に区切り線を付けて表示します。
- ファイルは関連付けられたアプリで開きます。別のアプリで開く場合は、 `"アプリのパス" "ファイルのパス"` のようにそれぞれを引用符で囲みます。
- アイコンを変更する場合は、 `パス | アイコンのパス` のように `|` で区切って `.exe` 又は `.ico` のパスを書きます。共有フォルダなど、PC本体のドライブ以外にあるアイコンは使えません。
- 共有フォルダのパスや `%USERPROFILE%` などの環境変数も使えます。空白を含むパスもそのまま書けます。
- 項目を一時的に隠す場合は、行の先頭に `;` を付けます。
- 表示名に `=` は使えません。また、表示名の先頭に `;` 又は `[` は使えません。
- 登録したパスが存在するかどうかは、開くときまで確認しません。名前に `.` を含むフォルダは、パスの末尾に `\` を付けるとフォルダのアイコンで表示します。
- 設定ファイルの文字コードはUTF-16 LE(BOM付き)のまま保存してください。UTF-8で保存すると日本語が文字化けします。

#### ホットキーで開く

`[Launcher]` セクションの `OpenKeys` にキーを指定すると、マウスを使わずにメニューを開けます。

```ini
[Launcher]
OpenKeys=^!l
OpenMonitor=focus
```

メニューは、 `OpenMonitor` で指定したモニタの右下に表示します。

| 値 | 表示するモニタ |
| --- | --- |
| `focus` | アクティブウィンドウがあるモニタ(既定)。デスクトップを選択中の場合は、メインのモニタ |
| `cursor` | マウスカーソルがあるモニタ |
| `primary` | メインのモニタ |

- `OpenKeys` は[AutoHotkeyのホットキーの表記](https://www.autohotkey.com/docs/v2/Hotkeys.htm)で指定します(例: `^!l` はCtrl+Alt+L)。カンマ区切りで複数指定できます。
- メニューの項目は↑ 又は ↓で選択し、Enterで開きます。サブメニューは→で開き、←で戻ります。Escで閉じます。
- 指定したキーは他のアプリに渡しません。他のアプリで使っていないキーを指定してください。
- 一時停止中はホットキーでは開けません。

## Files

| ファイル | 内容 |
| --- | --- |
| `AnyImeToys.ahk` | メインスクリプト(ここから起動) |
| `features/AltIme.ahk` | 左右AltでのIME ON/OFF |
| `features/VimIme.ahk` | 対象キーでのIME OFF |
| `features/ChatterCancel.ahk` | チャタリングによる入力の破棄 |
| `features/Launcher.ahk` | 左クリック 又は ホットキーで開くランチャー |
| `images/AnyImeToys.ico` | アプリアイコン(コンパイル時はexeに埋め込み、未コンパイル時はトレイアイコンに使用) |
| `images/AnyImeToys.png` | アプリアイコンの元画像 |
| `images/AnyImeToysSuspended.ico` | 一時停止中のトレイアイコン(コンパイル時はexeに埋め込み、未コンパイル時はAutoHotkeyの標準のアイコンを使用) |
| `images/AnyImeToysSuspended.png` | 一時停止中のトレイアイコンの元画像 |
| `lib/Ime.ahk` | IMEの制御 |
| `lib/ChatterLog.ahk` | チャタリングの記録と表示 |
| `lib/MenuPainter.ahk` | ランチャーのメニューの描画 |
| `lib/MenuTheme.ahk` | ランチャーとトレイメニューの色 |
| `lib/Settings.ahk` | 設定ファイルの読み書き |
| `lib/I18n.ahk` | 画面の言語の判定と文言の取得 |
| `lib/DialogIcon.ahk` | ダイアログのタイトルバーに表示するアプリアイコン |
| `lib/Startup.ahk` | スタートアップ登録(HKCUのRunキー) |
| `lib/BuildInfo.ahk` | バージョン/コンパイル元のコミット/リポジトリの情報 |
| `lib/VersionDialog.ahk` | バージョン情報のダイアログ |
| `lib/Updater.ahk` | 最新のReleaseの確認とexeの入れ替え |
| `lib/LauncherMenuFile.ahk` | ランチャーのメニューの項目の読み書き |
| `lib/LauncherMenuDialog.ahk` | ランチャーのメニューの項目を入力するウィンドウ |
| `lib/LauncherMenuEditor.ahk` | ランチャーのメニューの項目の編集 |
| `lib/SettingsWindow.ahk` | 設定ウィンドウ |
| `lib/TrayMenu.ahk` | タスクトレイのアイコンとメニュー(機能の切り替え/一時停止/スタートアップ登録) |
| `licenses/` | exeに同梱するライセンス文書 |
| `locales/Ja.ahk` | 日本語の文言 |
| `locales/En.ahk` | 英語の文言 |
| `tests/` | 自動テスト(`RunTests.ahk` から実行) |

## Test

```PowerShell
[Console]::OutputEncoding = [Text.Encoding]::UTF8; & "$env:LOCALAPPDATA\Programs\AutoHotkey\v2\AutoHotkey64.exe" ".\tests\RunTests.ahk" | Write-Output
```

- GitHub Actionsでは、コンパイルの前に実行します。
- 設定ファイルのテストには一時フォルダを使い、実際の設定ファイルは変更しません。
- 対象は、設定の読み書きや、キーの押下とメニューの色の判定などの処理です。実際のIMEの切り替えやメニューの見た目は、実機で確認します。

## Compile

```PowerShell
& "$env:LOCALAPPDATA\Programs\AutoHotkey\Compiler\Ahk2Exe.exe" /in ".\AnyImeToys.ahk"
```

- ベースファイル/アイコン/バージョン情報は `AnyImeToys.ahk` の `;@Ahk2Exe-` で始まるディレクティブで指定しています。
- ベースファイルは `Ahk2Exe.exe` のフォルダから見た `..\v2\AutoHotkey64.exe` を使います(AutoHotkey v2の標準のインストール先の構成)。

## Release

mainブランチにpushすると、GitHub Actions(`.github/workflows/release.yml`)でSetFileVersionを確認し、同じバージョンのタグが存在しない場合はexeのコンパイル/タグの作成/Releaseの作成を自動で行います。

1. `AnyImeToys.ahk` の `;@Ahk2Exe-SetFileVersion` を新しいバージョンに変更してコミットする
2. プルリクエストを作成し、mainブランチにマージする(例: 1.0.0の場合は `v1.0.0` のタグとReleaseが作成される)

- コンパイルとタグの対象は、SetFileVersionを最後に変更したコミットです。後に続くコミットをまとめてマージした場合も、そのコミットにタグが付きます。
- コンパイルの直前に、対象のコミットのハッシュと日時を `lib/BuildInfo.ahk` に書き込みます(コミットはしません)。
- Releaseには、exeとライセンス文書をまとめたZIPと、AutoHotkeyのソースコードを添付します。
- リリースノートには、前回のタグ(最初のReleaseでは最初のコミット)から対象のコミットまでの一覧を載せます。
- テスト 又は コンパイルに失敗した場合、タグ 及び Releaseは作成されません。スクリプトを修正した上で、SetFileVersionを更に新しいバージョンに変更し、mainブランチにマージします。
- プルリクエストを作成 又は 更新した場合と、Actionsの画面から手動で実行した場合は、Releaseは作成せず、同じ内容をArtifactとして7日間保存します。
- コンパイルに使うAutoHotkey 及び Ahk2Exeのバージョンは、ワークフローの `env` で固定しています(SHA256も照合)。
- AutoHotkeyのバージョンを更新する場合は、 `licenses/THIRD_PARTY_NOTICES.txt` の内容とバージョンも見直します。バージョンが一致しない場合は、コンパイルを失敗させます。
- exeのプロパティのファイルバージョンにはこのスクリプトのバージョン、製品バージョンにはコンパイルに使ったAutoHotkeyのバージョンが入ります。

## License

このリポジトリのソースコードと画像は、[MIT License](LICENSE)です。

Releaseのexeには、AutoHotkey本体を含むため、exeは[GPL v3](https://www.gnu.org/licenses/gpl-3.0.html)の条件で配布します。AutoHotkeyに含まれる第三者のソフトウェアのライセンスは、exeに同梱の `THIRD_PARTY_NOTICES.txt` に記載しています。AutoHotkeyのソースコードは、exeと同じReleaseに添付しています。

## Copyright

(c) 2026-2027 Hideki Miyamoto
