# MacBookChecker

**古い Mac に Linux（Debian・ZacOS 9）を入れたら、スリープがうまくいかない。**
そんなときのための、小さな道具です。

- ふたを閉じても眠らない
- 眠ったと思ったら、すぐ起きてしまう
- 起きたら Wi-Fi がつながらない

入れるだけで、よくある原因（Wi-Fi のドライバ）への対策が働きます。
それでも直らないときは、`macbookchecker` というコマンドで原因を調べて、
報告のファイルを作れます。そのファイルを開発者に送れば、原因を一緒に探せます。

> いまは最初の版（0.1.0）です。対策がどの機種で効くかは、まだ確かめている
> 途中です。結果を教えてもらえると助かります。

---

## どの Mac が対象？

**2008〜2015 年ごろの、Intel の CPU を積んだ Mac** です。

- MacBook / MacBook Air / MacBook Pro / iMac / Mac mini など
- その上で **Debian 13** か **ZacOS 9（ZacOS 9 JA）** を使っている

この年代の Mac の多くは、Wi-Fi に Broadcom（ブロードコム）という会社の
部品を使っています。Linux ではこれを `wl` というドライバで動かすのですが、
この `wl` がスリープの邪魔をすることがよくあります。

自分の Mac の機種名は、端末（ターミナル）で次のように打つと出ます。

```
cat /sys/class/dmi/id/product_name
```

`MacBookAir3,2` のように出れば Mac です。数字は機種と年代を表します。

> 新しい Mac（2016 年ごろ以降）や、Wi-Fi が Broadcom でない機械に入れても
> 害はありません。そういう機械では、対策の部分は何もしません。
> 調べるコマンドは、どの機械でも使えます。

---

## 入れかた

### 1. ファイルをダウンロードする

このページの右側にある **Releases**（リリース）を開き、いちばん新しい版の
`macbookchecker_0.1.0_all.deb` をクリックしてダウンロードします。

直接のリンク:
<https://github.com/wainohito/macbookchecker/releases/latest>

ファイルは、ふつうはホームフォルダの「ダウンロード」（`~/ダウンロード`
または `~/Downloads`）に入ります。

### 2. 端末で入れる

端末（ターミナル）を開いて、次の 2 行を 1 行ずつ打ちます。
`sudo` のところでパスワードを聞かれたら、ログインのパスワードを入れます
（打っても画面には何も出ませんが、入力はされています）。

```
cd ~/ダウンロード
sudo apt install ./macbookchecker_0.1.0_all.deb
```

「ダウンロード」フォルダがないと言われたら、1 行目を `cd ~/Downloads` に
変えてください。

これで入れ終わりです。**再起動は要りません。** 次に眠らせたときから、
Wi-Fi の対策が働きます。

---

## 使いかた

### まずは、ふつうに眠らせてみる

入れたら、いつもどおりに眠らせてみてください。

- ふたを閉じる
- または、メニューの「スリープ」を選ぶ

ちゃんと眠って、起こしたら元どおりになれば、それで解決です。

### 直らなかったら：原因を調べる

1. **一度、眠らせてみます**（失敗してもかまいません）。
2. 起きたら（起きなかったら、電源ボタンを長押しして起動し直してから）、
   端末で次のように打ちます。

   ```
   sudo macbookchecker
   ```

3. 画面に報告が出て、ホームフォルダに
   `MacBookChecker-20261214-180000.txt` のような名前のファイルが
   保存されます。

4. そのファイルを開いて中身を確かめてから、開発者に送ってください
   （GitHub の [Issues](https://github.com/wainohito/macbookchecker/issues)
   に貼るか、添付してください）。

このコマンドは **調べるだけで、何も変更しません。** 何度実行しても大丈夫です。

> **報告に入るもの**：機種名、ドライバの名前、スリープの回数と記録、
> 起動のときの設定など。**入らないもの**：ホスト名（コンピュータの名前）、
> シリアル番号、パスワード、ファイルの中身。

---

## 報告の「見立て」の読みかた

報告のいちばん上には「見立て」として、調べた結果から分かったことが
まとめてあります。よく出るものの意味は次のとおりです。

| 見立て | どういうこと？ |
|---|---|
| 眠る準備に失敗したことが N 回 | どれかの部品が「まだ眠れない」と断った。書かれた部品が怪しい |
| 眠ってすぐ起きています | 眠った直後に、何かに起こされた。「起こす元」が怪しい |
| ふたを閉じても眠らなかった | 外部ディスプレイがつながっていると思われているか、起動した直後（30 秒以内）だった、などの理由 |
| 放っておいても眠りません | ZacOS 9 の「省エネルギー」で、自動で眠る設定が「しない」になっている（最初はこの設定です） |
| deep（S3）が使えず s2idle だけ | 深く眠るしくみが使えず、浅く眠るだけ。起きやすく、電池も減りやすい |

### 上級者向け：起こす元を一つずつ切って試す

「眠ってすぐ起きています」と出たときは、起こす元（`/proc/acpi/wakeup`
の一覧で `*enabled` になっているもの）を一つずつ切って試せます。

```
echo ARPT | sudo tee /proc/acpi/wakeup
```

- `ARPT` のところを、試したい名前に変えます。
- 同じ名前を書くたびに、入と切が入れ替わります。
- **再起動すると元に戻ります**。試すだけなら安全です。
- `LID0`（ふた）を切ると、ふたを開けても起きなくなります。そのときは
  電源ボタンを押して起こしてください。

---

## Wi-Fi の対策について

入れると、眠る直前に Wi-Fi のドライバ（`wl`）をいったん外し、起きたら
読み込み直すようになります。

- 起きてから Wi-Fi がつながるまで、数秒だけ余分にかかります。
- `wl` を使っていない機械では、何もしません。
- 何をしたかは記録に残ります。見るには: `journalctl -t macbookchecker`

**この対策を止めたいとき**は、設定のファイルを開いて、

```
sudo nano /etc/default/macbookchecker
```

`WL_RELOAD=yes` を `WL_RELOAD=no` に書き換えて保存します
（nano では Ctrl+O で保存、Ctrl+X で終わり）。再起動は要りません。

---

## 取り除くには

```
sudo apt remove macbookchecker
```

設定のファイルまで消すなら `remove` を `purge` にします。

---

## よくある質問

**Q. Mac を壊したりしませんか？**
A. 調べるコマンドは、読むだけで何も変更しません。Wi-Fi の対策は、眠る前と
起きた後に Wi-Fi のドライバを外して入れ直すだけです。取り除けば、入れる前と
まったく同じに戻ります。

**Q. 起きたら Wi-Fi がつながりません。**
A. 少し（10 秒ほど）待ってみてください。それでもつながらなければ、端末で
`sudo modprobe wl` と打つか、再起動してください。そのあと
`sudo macbookchecker` の報告を送ってもらえると、原因を探せます。

**Q. macOS（Mac 本来の OS）でも使えますか？**
A. いいえ。Linux（Debian・ZacOS 9）のための道具です。

---

## 開発者向け

- ソースの中身:
  - `macbookchecker`：調べて報告を作るコマンド（bash）
  - `macbookchecker-wl`：`/usr/lib/systemd/system-sleep/` に入る、眠る前と
    起きた後に動く処理（sh）
  - `default/macbookchecker`：設定（`/etc/default/macbookchecker`）
  - `tests/`：テスト（偽の modprobe・sysfs・/proc を使う）
- パッケージを作る: `dpkg-buildpackage -us -uc -b`（テストも流れます）
- テストだけ: `sh tests/test-wl.sh && sh tests/test-checker.sh`
- 確かめた環境: Debian 13（trixie）、systemd 257、ZacOS 9 JA 1.18.69+ja1

---

## English

MacBookChecker helps Intel Macs (about 2008–2015) running Debian 13 or
ZacOS 9 that won't sleep, wake straight away, or lose Wi-Fi after waking.

- It unloads Broadcom's `wl` Wi-Fi driver (broadcom-sta) before sleep and
  loads it again on wake (a systemd-sleep hook). It does nothing when `wl`
  isn't loaded. Turn it off with `WL_RELOAD=no` in
  `/etc/default/macbookchecker`.
- `sudo macbookchecker` gathers drivers, sleep states and failures, ACPI
  wake-up sources, the lid and logind's view of it (Docked), inhibitors and
  the sleep and lid events in the journal, summarises what they point to (in
  Japanese) and saves the report in your home folder. It changes nothing.

Install the `.deb` from
[Releases](https://github.com/wainohito/macbookchecker/releases/latest) with
`sudo apt install ./macbookchecker_0.1.0_all.deb`.

---

## ライセンス

GPL-3.0-or-later（[LICENSE](LICENSE)）
