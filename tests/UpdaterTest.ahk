;------------------------------------------------------------
; lib/Updater.ahkのテスト
;------------------------------------------------------------
#Requires AutoHotkey v2.0

#Include %A_LineFile%\..\Assert.ahk
#Include %A_LineFile%\..\..\lib\Settings.ahk
#Include %A_LineFile%\..\..\lib\Updater.ahk

class UpdaterTest {
    static BeforeEach() {
        FakeUpdater.SetExeFolder(Settings.Dir)
        FakeUpdater.RunError := ""
        FakeUpdater.RunCount := 0
    }

    static IsNewer_新しいバージョンの場合のみtrueを返す() {
        Assert.Equal(Updater.IsNewer("1.10.0", "1.9.0"), true)
        Assert.Equal(Updater.IsNewer("1.9.0", "1.10.0"), false)
        Assert.Equal(Updater.IsNewer("1.10.0", "1.10.0"), false)
    }

    static GetLatestRelease_他の配布物があってもZIPの情報を返す() {
        FakeUpdater.SetRelease("v1.0.0", FakeUpdater.Asset("Other.zip", "b"), FakeUpdater.Asset("AnyImeToys_1.0.0.zip", "a"))
        release := FakeUpdater.GetLatestRelease()
        Assert.Equal(release.Version, "1.0.0")
        Assert.Equal(release.Url, "https://example.com/AnyImeToys_1.0.0.zip")
        Assert.Equal(release.Sha256, FakeUpdater.Sha256("a"))
    }

    static GetLatestRelease_ZIPのSHA256がない場合はエラーにする() {
        FakeUpdater.SetRelease("v1.0.0", FakeUpdater.Asset("AnyImeToys_1.0.0.zip", ""), FakeUpdater.Asset("Other.zip", "b"))
        e := Assert.Throws(() => FakeUpdater.GetLatestRelease())
        Assert.Equal(e.Message, "AnyImeToys_1.0.0.zipが見つかりませんでした。")
    }

    static GetSha256_16進数の小文字で返す() {
        expected := "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"
        data := Buffer(3)
        StrPut("abc", data, 3, "UTF-8")
        Assert.Equal(Updater.GetSha256(data.Ptr, data.Size), expected)
    }

    static Update_SHA256が一致しない場合は元のexeを残す() {
        ; VT_UI1(0x11)
        FakeUpdater.Body := ComObjArray(0x11, 3)
        release := { Url: "https://example.com/AnyImeToys_1.0.0.zip", Sha256: FakeUpdater.Sha256("a") }
        e := Assert.Throws(() => FakeUpdater.Update(release))
        Assert.Equal(e.Message, "ダウンロードしたファイルのSHA256が一致しませんでした。")
        Assert.Equal(FileRead(FakeUpdater.ExePath, "UTF-8"), "元のexe")
    }

    static ReplaceExe_前回の更新のファイルが残っていても入れ替えて起動する() {
        FileAppend("前回の残り", FakeUpdater.OldExePath, "UTF-8")
        FileAppend("前回の残り", FakeUpdater.NewExePath, "UTF-8")
        FakeUpdater.ReplaceExe(FakeUpdater.ExtractedPath)
        Assert.Equal(FileRead(FakeUpdater.ExePath, "UTF-8"), "新しいexe")
        Assert.Equal(FileRead(FakeUpdater.OldExePath, "UTF-8"), "元のexe")
        Assert.Equal(FileExist(FakeUpdater.NewExePath), "")
        Assert.Equal(FakeUpdater.RunCount, 1)
    }

    static ReplaceExe_起動できない場合は元のexeに戻す() {
        FakeUpdater.RunError := "起動できません"
        e := Assert.Throws(() => FakeUpdater.ReplaceExe(FakeUpdater.ExtractedPath))
        Assert.Equal(e.Message, "起動できません")
        Assert.Equal(FileRead(FakeUpdater.ExePath, "UTF-8"), "元のexe")
        Assert.Equal(FileExist(FakeUpdater.OldExePath), "")
        Assert.Equal(FileExist(FakeUpdater.NewExePath), "")
    }

    static ReplaceExe_元のexeの名前を変更できない場合は元のexeを残す() {
        ; 読み取りだけを共有して開くと、閉じるまで名前を変更できない
        lock := FileOpen(FakeUpdater.ExePath, "r -wd")
        Assert.Throws(() => FakeUpdater.ReplaceExe(FakeUpdater.ExtractedPath))
        lock.Close()
        Assert.Equal(FileRead(FakeUpdater.ExePath, "UTF-8"), "元のexe")
        Assert.Equal(FileExist(FakeUpdater.OldExePath), "")
        Assert.Equal(FileExist(FakeUpdater.NewExePath), "")
    }
}

; GitHubとの通信とexeの起動を置き換え、テスト用のフォルダのファイルを入れ替える
class FakeUpdater extends Updater {
    static Json := ""
    static Body := ""
    static ExtractedPath := ""

    ; 空文字以外の場合は、exeの起動でこのメッセージのエラーを発生させる
    static RunError := ""
    static RunCount := 0

    static SetExeFolder(dir) {
        this.ExePath := dir "\" this.ExeName
        this.OldExePath := this.ExePath ".old"
        this.NewExePath := this.ExePath ".new"
        this.WorkDir := dir "\update"
        this.ExtractedPath := dir "\work\" this.ExeName
        DirCreate(dir "\work")
        FileAppend("元のexe", this.ExePath, "UTF-8")
        FileAppend("新しいexe", this.ExtractedPath, "UTF-8")
    }

    static RunExe() {
        this.RunCount++
        if (this.RunError != "") {
            throw Error(this.RunError)
        }
    }

    static Request(_url) => { ResponseText: this.Json, ResponseBody: this.Body }

    static SetRelease(tag, assets*) {
        list := ""
        for asset in assets {
            list .= (A_Index = 1 ? "" : ",") asset
        }
        this.Json := '{"tag_name":"' tag '","assets":[' list "]}"
    }

    ;   digit  SHA256の代わりに64個並べる文字(空文字の場合はSHA256なし)
    static Asset(name, digit) {
        digest := digit = "" ? "null" : '"sha256:' this.Sha256(digit) '"'
        return '{"name":"' name '","digest":' digest ',"browser_download_url":"https://example.com/' name '"}'
    }

    static Sha256(digit) {
        return StrReplace(Format("{:064}", 0), "0", digit)
    }
}
