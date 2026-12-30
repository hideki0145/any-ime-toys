;------------------------------------------------------------
; アプリの更新
;
; GitHubの最新のReleaseを確認し、ダウンロードしたexeに入れ替えて再起動する
;------------------------------------------------------------
#Requires AutoHotkey v2.0

#Include %A_LineFile%\..\BuildInfo.ahk

class Updater {
    static LatestReleaseUrl := "https://api.github.com/repos/" BuildInfo.Repository "/releases/latest"
    static ExeName := "AnyImeToys.exe"
    static WorkDir := A_Temp "\AnyImeToysUpdate"

    static ExePath := A_ScriptFullPath

    ; 実行中のexeは削除できないため、入れ替え時はこの名前に変更し、次回の起動時に削除する
    static OldExePath := this.ExePath ".old"

    ; 入れ替えを改名だけで終えるために、新しいexeを先に同じフォルダへ置くときの名前
    static NewExePath := this.ExePath ".new"

    ; 更新後の最初の起動の場合、古いexeを削除して更新の完了を通知する
    static Start(appName) {
        if (A_IsCompiled && FileExist(this.OldExePath)) {
            ; 古いexeのプロセスが終了するのを待つ
            SetTimer(ObjBindMethod(this, "FinishUpdate", appName), -1000)
        }
    }

    static FinishUpdate(appName) {
        ; 削除できない場合は、次回の起動時に再び試す
        try {
            FileDelete(this.OldExePath)
            TrayTip(BuildInfo.GetVersion() "に更新しました。", appName)
        }
    }

    static CheckForUpdate(appName) {
        current := BuildInfo.GetVersion()
        latest := this.GetLatestRelease()
        if (!this.IsNewer(latest.Version, current)) {
            MsgBox("最新のバージョンを使用しています。`n`n現在のバージョン: " current, appName, "Iconi")
            return
        }
        message := "新しいバージョンがあります。更新して再起動しますか?`n`n"
            . "現在のバージョン: " current "`n新しいバージョン: " latest.Version
        if (MsgBox(message, appName, "YesNo Iconi") = "Yes") {
            this.Update(latest)
        }
    }

    static IsNewer(version, current) {
        return VerCompare(version, current) > 0
    }

    ; バージョンと、配布物(ZIP)のURL 及び SHA256を返す
    static GetLatestRelease() {
        json := this.Request(this.LatestReleaseUrl).ResponseText
        if (!RegExMatch(json, '"tag_name":\s*"v([\d.]+)"', &tag)) {
            throw Error("最新のバージョンを取得できませんでした。")
        }
        zipName := "AnyImeToys_" tag[1] ".zip"
        pattern := 's)"name":\s*"\Q' zipName '\E".*?"digest":\s*"sha256:([0-9a-f]{64})".*?"browser_download_url":\s*"([^"]+/\Q' zipName '\E)"'
        if (!RegExMatch(json, pattern, &asset)) {
            throw Error(zipName "が見つかりませんでした。")
        }
        return { Version: tag[1], Url: asset[2], Sha256: asset[1] }
    }

    static Update(release) {
        body := this.Request(release.Url).ResponseBody
        ; SAFEARRAYのpvData
        data := NumGet(ComObjValue(body), 8 + A_PtrSize, "Ptr")
        size := body.MaxIndex() + 1
        if (this.GetSha256(data, size) != release.Sha256) {
            throw Error("ダウンロードしたファイルのSHA256が一致しませんでした。")
        }

        this.DeleteWorkDir()
        DirCreate(this.WorkDir)
        try {
            zip := FileOpen(this.WorkDir "\update.zip", "w")
            zip.RawWrite(data, size)
            zip.Close()
            ; パスの文字コードの影響を受けないように、作業フォルダからの相対パスで指定する
            exitCode := RunWait('"' A_WinDir '\System32\tar.exe" -xf update.zip ' this.ExeName, this.WorkDir, "Hide")
            if (exitCode != 0) {
                throw Error("ZIPを展開できませんでした(終了コード: " exitCode ")。")
            }
            this.ReplaceExe(this.WorkDir "\" this.ExeName)
        } finally {
            ; 削除できない場合は、次回の更新時に削除する
            try {
                this.DeleteWorkDir()
            }
        }
        ExitApp()
    }

    ; 失敗した場合は、元のexeに戻す
    static ReplaceExe(extractedExePath) {
        try {
            FileMove(extractedExePath, this.NewExePath, true)
            FileMove(this.ExePath, this.OldExePath, true)
            try {
                FileMove(this.NewExePath, this.ExePath)
                this.RunExe()
            } catch as e {
                FileMove(this.OldExePath, this.ExePath, true)
                throw e
            }
        } catch as e {
            try {
                FileDelete(this.NewExePath)
            }
            throw e
        }
    }

    static RunExe() {
        Run('"' this.ExePath '"')
    }

    static DeleteWorkDir() {
        if (DirExist(this.WorkDir)) {
            DirDelete(this.WorkDir, true)
        }
    }

    static Request(url) {
        request := ComObject("WinHttp.WinHttpRequest.5.1")
        ; 応答を待つ間もキー入力の処理を滞らせないように、非同期で送信する
        request.Open("GET", url, true)
        ; 名前解決/接続/送信/受信のタイムアウト(ミリ秒)。名前解決の既定は無制限
        request.SetTimeouts(10000, 10000, 30000, 30000)
        ; GitHubのAPIはUser-Agentが必須
        request.SetRequestHeader("User-Agent", "AnyImeToys")
        request.Send()
        request.WaitForResponse()
        if (request.Status != 200) {
            throw Error("サーバがエラーを返しました(HTTP " request.Status ")。")
        }
        return request
    }

    ; 16進数の小文字で返す
    static GetSha256(data, size) {
        hash := Buffer(32)
        ; BCRYPT_SHA256_ALG_HANDLE(0x41)
        status := DllCall("bcrypt\BCryptHash", "Ptr", 0x41, "Ptr", 0, "UInt", 0, "Ptr", data, "UInt", size, "Ptr", hash, "UInt", hash.Size, "UInt")
        if (status != 0) {
            throw Error("SHA256を計算できませんでした(" Format("0x{:08X}", status) ")。")
        }
        text := ""
        loop hash.Size {
            text .= Format("{:02x}", NumGet(hash, A_Index - 1, "UChar"))
        }
        return text
    }
}
