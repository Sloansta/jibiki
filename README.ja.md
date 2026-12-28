# 字引 Jibiki

[English](README.md) | **日本語**

紙の国語辞典のような見た目と使い心地を目指した、EPWING辞書ビューアーです。手持ちの辞書をまとめて引いて、すぐ読書に戻れます。

![三つの辞書で「言葉」を同時に引いた画面](docs/images/lookup.png)

日本語の本を、辞書を片手に読む人のためのアプリです。[qolibri](https://github.com/mvf/qolibri) に着想を得て、[Blood](https://github.com/anomalyco/blood) というプログラミング言語で一から作りました。

> **辞書データは付属していません。** EPWING形式の辞書をご自身でご用意ください。

## 主な機能

**言葉を引く**

- すべての辞書を一度に検索し、好きな順番で一つのページに表示します。
- 活用した形からも引けます。「走っていた」と入力すると「走る」が見つかります。
- 漢字、かな、ローマ字のどれでも検索できます。
- 入力中に候補を表示します。よく使われる言葉が先に並びます。
- クリップボードを見張り、コピーした日本語の言葉を自動で引くこともできます（初期設定ではオフ）。

**読む**

- 横書きと縦書きをいつでも切り替えられます。
- ライトモードとダークモードがあります。
- マウスを置いた語釈が強調されるので、長い項目も目で追いやすくなっています。
- 辞書に入っている外字と画像を表示します。参照先への移動と音声の再生もできます。

**めくる**

- 画面右端のかなを選ぶと、紙の辞書の「つめ見出し」のように、一冊の辞書を順にめくれます。
- 「Nearby words」を押すと、読んでいる項目の前後の言葉を見られます。

**コピーする**

- 見出し語だけ、項目全体、選んだ部分のどれでもコピーできます。
- ダブルクリックで単語を、トリプルクリックで行を選択します。

**辞書を管理する**

- 辞書をまとめて入れてあるフォルダーを指定すれば、一度に全部追加できます。
- ドラッグで辞書の順番を変えられます。

## スクリーンショット

| 縦書き | ダークモードと活用形の検索 |
|---|---|
| ![「読む」の項目を縦書きで表示した画面](docs/images/vertical.png) | ![ダークモードで「走っていた」から「走る」を引いた画面](docs/images/dark.png) |

| かなからめくる | 辞書の管理 |
|---|---|
| ![「こ」から辞書をめくっている画面](docs/images/browse.png) | ![順番を変えられる辞書の一覧](docs/images/books.png) |

画像の中の辞書は、スクリーンショット用に作ったものです。「見本国語辞典」と「見本類語辞典」は短い見本で、「JMdict 和英辞典」は [JMdict](https://www.edrdg.org/wiki/index.php/JMdict-EDICT_Dictionary_Project)（EDRDG、CC BY-SA 4.0）から作りました。このリポジトリには含まれていません。

## ダウンロード

1. [最新のリリース](https://github.com/Sloansta/jibiki/releases/latest)から `Jibiki-windows-x64.zip` をダウンロードします。
2. 右クリックして「すべて展開」を選び、`Jibiki` フォルダーを好きな場所に置きます。中のファイルは分けずに、同じフォルダーに入れておいてください。
3. `Jibiki.exe` を開きます。

署名のないアプリのため、初回に「WindowsによってPCが保護されました」と表示されることがあります。実行してよければ、「詳細情報」を押してから「実行」を選んでください。64ビット版のWindowsと、AVX2に対応したプロセッサ（2015年ごろ以降のほとんどのPC）が必要です。

## Windowsでのビルド

必要なものは次のとおりです。

- Windows 11
- [Blood](https://github.com/anomalyco/blood)（`PATH` を通しておくこと）。開発にはバージョン0.0.22を使いました。Bloodはまだ変化の速い言語なので、ほかのバージョンでは動かないことがあります。
- Visual Studio または Build Tools（C++のツールを含む）
- [LLVM/Clang](https://releases.llvm.org/)。Bloodが見つけられない場合は、環境変数 `BLOOD_CC` に `clang.exe` のフルパスを設定してください。

用意ができたら、次のコマンドを実行します。

```powershell
git clone https://github.com/Sloansta/jibiki.git
cd jibiki
powershell -ExecutionPolicy Bypass -File scripts/release.ps1
```

好きな場所に置いて使える `dist/Jibiki` フォルダーと、そのzipファイルができます。

テストは次のコマンドで実行します。

```powershell
powershell -ExecutionPolicy Bypass -File scripts/b.ps1 test
```

macOSとLinux向けのコードも入っていますが、動作はまだ確認していません。

## 使い方

1. Jibikiを開き、「Dictionaries」を押します。
2. 辞書の入っているフォルダーを選びます。その中のフォルダーも自動で探します。
3. 見つかった辞書を追加するかどうか確認します。
4. 辞書を好きな順番に並べ替えたら、検索を始められます。

EPWING辞書とは、`CATALOGS` というファイルが入ったフォルダーのことです。EPWINGの圧縮形式とebzip（`.ebz`）で圧縮された辞書は、そのまま読めます。

| キー | 動作 |
|---|---|
| `Enter` | 言葉を引く |
| `↑` `↓` | 候補を選ぶ |
| `Esc` または `Ctrl+L` | 検索欄に戻る |
| `Alt+←` | 前の画面に戻る |
| `Page Up` `Page Down` | スクロールする |
| `Ctrl+C` | 選んだ文字をコピーする |
| `Ctrl+V` | コピーした言葉を引く |

## 制限事項

- 動作を確認したのはWindows 11だけです。
- ボタンやメッセージは英語です。
- かなからめくるには、辞書にかなの索引が必要です。外国語の辞書の多くには、この索引がありません。
- 同じ項目が二度登録されている一部の辞書では、「Previous page」で戻る位置が少しずれることがあります。

## プライバシー

Jibikiはオフラインで動きます。アカウント登録も広告も利用状況の収集もなく、辞書のファイルを書き換えることもありません。設定は `%APPDATA%\Jibiki` に保存されます。

## ライセンス

Jibikiのコードは、[GNU General Public License v3.0](LICENSE) で公開している自由ソフトウェアです。

`data` フォルダーの次の二つには、別のライセンスが適用されます。

- 検索候補に使う `words.tsv` は、[Electronic Dictionary Research and Development Group](https://www.edrdg.org/)（EDRDG）が権利を持つJMdictから作ったもので、同グループの[ライセンス](https://www.edrdg.org/edrdg/licence.html)に従って使用しています。[CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) で公開しています。
- フォントのNoto Sans JPとNoto Serif JPには、[SIL Open Font License 1.1](data/fonts/OFL.txt) が適用されます。
