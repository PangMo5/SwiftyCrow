<!-- LANGUAGE-LINKS:START -->
[English](../../README.md) · [한국어](../ko/README.md) · [日本語](README.md) · [简体中文](../zh-Hans/README.md) · [繁體中文](../zh-Hant/README.md)
<!-- LANGUAGE-LINKS:END -->

<!--
SPDX-FileCopyrightText: 2021-2026 PangMo5 and contributors
SPDX-License-Identifier: MPL-2.0 OR AGPL-3.0-only
-->

<a id="swiftycrow"></a>
# SwiftyCrow <img src="../../Resources/Marketing/app-icon.png" align="right" height="128" />

[![最新リリース](https://img.shields.io/github/v/release/PangMo5/SwiftyCrow?sort=semver)](https://github.com/PangMo5/SwiftyCrow/releases/latest) [![ダウンロード](https://img.shields.io/github/downloads/PangMo5/SwiftyCrow/total)](https://github.com/PangMo5/SwiftyCrow/releases) ![macOS 26+](https://img.shields.io/badge/macOS-26%2B-blue) [![ライセンス: AGPL-3.0-only](https://img.shields.io/badge/License-AGPL--3.0--only-blue.svg)](../../LICENSE)

文字認識も翻訳もMac上で行う画面翻訳アプリです。

画面上の範囲やウインドウを選ぶと、そこにある文字を翻訳できます。訳文を保存・コピーするにはキャプチャ翻訳を、新しく表示される文字も続けて読むにはライブ翻訳を使います。文字認識も翻訳もMac上で行うので、アカウントやクラウドAPIは不要です。

<a id="see-swiftycrow-in-action"></a>
## SwiftyCrowの使用例

[![乗り場変更の案内をライブ翻訳する様子を見る](../../DemoLab/Edits/media/ja/tour.jpg)](https://swiftycrow.pangmo5.dev/ja/#demo-tour)

最終便の乗り場が変わりました。案内板の範囲を一度選んで変更内容を読み、翻訳されたボタンをクリックして徒歩ルートを確認します。下の動画では、カメラの説明書、会議の共有画面にある表、動画の字幕、ゲームのセリフ、縦書きの雑誌を翻訳します。

<a id="why-swiftycrow"></a>
## こんなときに便利です

画像の中の文字や動画の字幕など、選択してコピーできない文字でも、画面から直接読み取って翻訳できます。使っているアプリを切り替える必要はありません。

- **画面から直接翻訳** ファイルの保存やほかのアプリへの貼り付けは不要です。翻訳したい範囲を選ぶだけです。
- **用途に合わせて選択** 1ページずつ読むにはキャプチャ翻訳を、次々に表示される文字を読むにはライブ翻訳を使います。
- **保存とコピー** 翻訳した画像を保存・コピーできます。原文や訳文だけをコピーすることもできます。

<a id="features"></a>
## 主な機能

<a id="capture-and-reuse"></a>
### キャプチャ翻訳

<a href="https://swiftycrow.pangmo5.dev/ja/#demo-capture"><img align="right" src="../../DemoLab/Edits/media/ja/capture.jpg" width="160" alt="" /></a>

- **範囲やウインドウを選択** ドラッグで範囲を選びます。**Space** キーを押してからウインドウをクリックすると、全体をキャプチャできます。
- **画像の中で訳文を確認** キャプチャウインドウに、元のレイアウトに合わせて訳文を表示します。
- **拡大とサイズ調整** 小さな文字を拡大したり、画像全体をウインドウに合わせたりできます。表示倍率が100%のときは、画像の1ピクセルが画面の1ピクセルに対応します。
- **保存とコピー** 翻訳した画像をPNGで保存できます。画像、原文、訳文のいずれかをコピーすることもできます。拡大したり表示位置を動かしたりしても、保存・コピーされるのは元の解像度の画像全体です。

<br clear="right" />

<a id="read-a-shared-screen"></a>
### 共有画面の表を読む

<a href="https://swiftycrow.pangmo5.dev/ja/#demo-work"><img align="right" src="../../DemoLab/Edits/media/ja/work.jpg" width="160" alt="" /></a>

- **表をキャプチャ** 会議で共有された資料の文字を選択できなくても、表を範囲選択して翻訳できます。タスク、担当チーム、進捗状況を同じ行で確認できます。

<br clear="right" />

<a id="follow-changing-content"></a>
### ライブ翻訳

<a href="https://swiftycrow.pangmo5.dev/ja/#demo-live"><img align="right" src="../../DemoLab/Edits/media/ja/live.jpg" width="160" alt="" /></a>

- **新しい文字も自動で翻訳** 範囲やウインドウを一度選ぶと、その中に新しく表示される文字も翻訳されます。
- **元のアプリを操作** 訳文の上から元のアプリをクリックしたり、スクロールしたりできます。
- **一時停止と再開** 「**ライブ**」をクリックすると一時停止または再開します。「**×**」で閉じます。
- **前回の範囲で再開** 訳文を隠すとキャプチャと翻訳が止まります。もう一度表示すると、範囲を選び直さずに再開できます。同じ文章には以前の訳文を再利用できる場合があります。

<br clear="right" />

<a id="keep-the-original-in-view"></a>
#### 原文も見ながら読む

<a href="https://swiftycrow.pangmo5.dev/ja/#demo-compare"><img align="right" src="../../DemoLab/Edits/media/ja/compare.jpg" width="160" alt="" /></a>

- **表示方法を選択** 訳文を原文に重ねて表示するか、別のウインドウで読むかを選べます。
- **ゲーム画面の横でセリフを読む** ゲームを隠さずに、隣のウインドウで新しい訳文を読めます。動画では「設定」→「ショートカット」で割り当てた⌃⌥Mで表示を切り替えています。

<br clear="right" />

<a id="read-images-and-documents"></a>
### 画像や文書を読む

<a href="https://swiftycrow.pangmo5.dev/ja/#demo-layout"><img align="right" src="../../DemoLab/Edits/media/ja/layout.jpg" width="160" alt="" /></a>

- **読む順序** 縦書きの日本語や中国語、段組みの文章を読む順に認識します。
- **ページの構造** 見出し、本文、写真の説明、囲み記事を区別して読み取ります。
- **原文をコピー** 雑誌で気になった一節をメモに貼り付けられます。縦書きの文章も、読み順どおりにコピーできます。

<br clear="right" />

<a id="languages-and-translation"></a>
### 言語と翻訳

- **言語の選択** macOSが対応している言語から原文と翻訳先の言語を選び、必要なモデルをダウンロードします。原文の言語を「**自動検出**」にすると、複数の言語が混在する画面でも行ごとに言語を判別できます。
- **翻訳方式の選択** 速さを重視するなら「**速度優先**」を選びます。macOS 26.4以降でApple Intelligenceを有効にしたMacでは、より自然な表現を目指す「**品質優先**」も選べます。

<a id="interface-and-settings"></a>
### インターフェイスと設定

- **メニューバー** キャプチャ翻訳やライブ翻訳を開始できます。「設定」でそれぞれにショートカットを割り当てられます。
- **起動とアップデート** ログイン時に起動するかどうかと、アップデートを確認する頻度を設定できます。
- **設定ファイル** アプリで変更した設定はTOMLファイルに保存され、ファイルを直接編集した内容もアプリに反映されます。

<a id="install"></a>
## インストール

**macOS 26以降**が必要です。

**Homebrewでインストール**（推奨）

```sh
brew install --cask PangMo5/tap/swiftycrow
```

**直接ダウンロード** [リリースページ](https://github.com/PangMo5/SwiftyCrow/releases/latest)から最新の`.dmg`ファイルをダウンロードして開き、SwiftyCrowを「アプリケーション」フォルダにドラッグします。各リリースには、そのバージョンのソースコードへのリンクもあります。

初回起動時は「クイック設定」で、画面収録の許可、言語のダウンロード、最初のキャプチャまでを案内します。「システム設定」を開く前に進行状況と選んだ言語が保存されるので、アプリが再起動しても続きから設定できます。画面収録の許可は「設定」→「一般」→「アクセス権」で確認できます。

<a id="usage"></a>
## 使い方

1. 「設定」（`⌘,`）→「言語」で「**原文の言語**」と「**翻訳先の言語**」を選びます。
2. メニューバーの「**キャプチャ翻訳**」かショートカットを使います。範囲をドラッグするか、**Space** キーを押してウインドウをクリックします。タイトルバーをドラッグしてプレビューを移動し、`⌘+`と`⌘−`で拡大・縮小できます。倍率をクリックするか`⌘0`を押すとウインドウに収まります。`⌘S`で保存、`⌘C`で画像、`⌘O`で原文、`⌘T`で訳文をコピーし、`Esc`で閉じます。画像の保存やコピーには、元の解像度の画像全体が含まれます。
3. 「**ライブ翻訳**」をクリックし、範囲やウインドウを選びます。同じボタンでもう一度選び直せます。「**ライブ**」で翻訳を一時停止・再開し、`⌘C`で訳文全体をコピーできます。「**×**」で閉じます。
4. 範囲を選ぶと、「ライブ翻訳」の横にある「**訳文を表示**」スイッチが使えるようになります。オフにするとキャプチャと翻訳が止まり、オンに戻すと同じ範囲で再開します。

初期設定では、⇧⌘1でキャプチャ、⇧⌘2でライブ翻訳の範囲選択を開始します。この2つは「クイック設定」で変更できます。保存やコピーを含むすべてのショートカットは「設定」→「ショートカット」で変更できます。

<a id="troubleshooting"></a>
## トラブルシューティング

<a id="unable-to-translate-or-a-missing-model-hint"></a>
### 翻訳エラーやモデル未インストールの案内

「**翻訳できません**」と表示されたら、詳細を確認します。「**速度優先**」では必要な言語のダウンロード状況を、「**品質優先**」ではApple Intelligenceの準備状況を確認してください。

**「速度優先」に必要な言語のダウンロード**

1. **システム設定** → **一般** → **言語と地域**を開いてください。
2. 下にスクロールし、「**翻訳言語…**」を選びます。
3. 原文と翻訳先の両方の言語で「**ダウンロード**」をクリックします。「**自動検出**」を使う場合は、画面に出てくる言語をすべてダウンロードしてください。
4. SwiftyCrowを再起動して、もう一度お試しください。

エラーの詳細はキャプチャ結果やメニューバーで確認できます。ライブ翻訳中は警告アイコンをクリックします。「**言語と地域**」を開くと、Macの「翻訳言語」で必要な言語をダウンロードしたり、使わない言語を削除したりできます。「**設定を開く**」ではSwiftyCrowの翻訳方式を変更できます。

詳しくは[docs/LANGUAGE_MODELS.md](LANGUAGE_MODELS.md)をご覧ください。

<a id="configuration"></a>
## 設定

設定は`~/.config/SwiftyCrow/config.toml`に保存されます。`[languages]`、`[overlay]`、`[shortcuts]`、`[translation]`、`[updates]`の各テーブルがアプリの設定項目に対応しています。アプリとファイルのどちらで変更しても、もう一方に反映されます。

設定項目と初期値の一覧やショートカットの書式は、[設定ガイド](CONFIGURATION.md)をご覧ください。

<a id="development"></a>
## 開発

<a id="requirements"></a>
### 必要な環境

- Swift 6.4.2とmacOS 27.2 SDKを含むXcode 27.2
- [mise](https://mise.jdx.dev)（`.mise.toml`でSwiftFormatとビルドタスクを管理）
- バージョン管理用の[Jujutsu](https://docs.jj-vcs.dev)（`jj`）

<a id="building-from-source"></a>
### ソースからビルド

```sh
export SWIFTYCROW_DEVELOPMENT_IDENTITY="Apple Development: YOUR_NAME (CERTIFICATE_ID)"
mise install               # installs the pinned SwiftFormat version
mise run generate          # resolves SPM dependencies
mise run build             # builds and signs the Debug app
mise run test              # runs the app tests through SwiftPM
open Package.swift         # opens the package in Xcode
```

`.xcode-version`で指定したXcode 27.2を使います。miseはシステム全体のXcodeの選択を変えずに、このプロジェクト用の`DEVELOPER_DIR`を設定します。シェルでmiseが自動的に有効にならない場合は`mise exec -- swift ...`を使ってください。SDKは選択したXcodeのものを使い、動作対象はmacOS 26.0以降です。

`mise run format`でAirbnbのスタイルに整え、`mise run format:check`で書式を確認します。元にした設定のリビジョンは`.swiftformat`に記載しています。

<a id="version-control"></a>
### バージョン管理

Gitと同じ作業ディレクトリで`jj`を使います。既存のGitの履歴やGitHubのリモート設定はそのまま使えます。クローンしたら最初に`jj git init --colocate`を一度実行し、続けて`jj bookmark track main@origin`を実行します。`jj status`と`jj diff`で変更を確認し、`jj new -m "description"`で作業を始めます。作業用ブックマークの名前は`pangmo5/`で始めてください。リモートの変更は`jj git fetch`で取得します。

DebugビルドはApple Development証明書で署名します。`SWIFTYCROW_DEVELOPMENT_IDENTITY`に証明書の名前かフィンガープリントを指定してください。Debug専用のバンドルIDと同じ署名用証明書を使い続けると、再ビルド後も画面収録の許可を維持できます。シェルのプロファイルかローカルの`.mise.local.toml`に設定を保存してください。

```toml
[env]
SWIFTYCROW_DEVELOPMENT_IDENTITY = "Apple Development: YOUR_NAME (CERTIFICATE_ID)"
# Optional when several distribution certificates are installed:
# SWIFTYCROW_DISTRIBUTION_IDENTITY = "Developer ID Application: YOUR_NAME (TEAM_ID)"
```

`App/Info.plist`には公式フィードの更新を検証する公開鍵が入っています。フォークでは独自のフィードを用意し、パッケージ作成時に対応する公開鍵を`SWIFTYCROW_SPARKLE_PUBLIC_ED_KEY`に設定してください。署名用の秘密鍵はリポジトリの外で管理してください。

アプリとWebサイトのバージョンはどちらも`VERSION`で指定します。`mise run build release`を実行すると、Developer IDで署名したarm64とx86_64対応のユニバーサルアプリが作成されます。Debugビルドの出力先は`DerivedData/Build/Products/Debug`、Releaseビルドの出力先は`DerivedData/Build/Products/Release`です。

<a id="localization-and-site-previews"></a>
### ローカライズとサイトのプレビュー

用語と文体については[docs/LOCALIZATION.md](../LOCALIZATION.md)を参照してください。アプリ、ドキュメント、Webサイトは同じ5言語に対応しています。ビルドのたびに、生成したファイルが翻訳カタログと一致するか確認します。

```sh
swift run --package-path Tools swiftycrow-tools check
swift run --package-path Tools swiftycrow-tools docs
swift run --package-path Tools swiftycrow-tools site --output DerivedData/Site
swift run --package-path Tools swiftycrow-tools serve --output DerivedData/Site --port 8085
```

<a id="tech-stack"></a>
### 技術構成

- **Swift Package Manager** でアプリのモジュール、依存関係、テストを管理します。Appleのツールを使って、Xcodeプロジェクトなしでアプリをパッケージ化して署名します。
- アプリとキャプチャの状態は**TCA**（`swift-composable-architecture`）で管理し、依存関係は`@DependencyClient`で接続します。
- **swift-sharing** の`fileStorage`で設定を保存し、**swift-toml** でTOMLファイルを読み書きします。
- **Magnet** でグローバルショートカットを登録し、専用の入力欄でキーの組み合わせを設定します。
- アプリ内の更新には**Sparkle**を使います。
- 文字認識には**Apple Vision**、翻訳には**Apple翻訳**、キャプチャには**ScreenCaptureKit**を使います。
- `.swiftformat`にある[Airbnb SwiftFormat](https://github.com/airbnb/swift)設定でソースコードの書式を統一します。

<a id="support-development"></a>
## 開発への支援

SwiftyCrowが役に立ったら、コーヒー1杯分のご支援をいただけるとうれしいです。

<a href="https://buymeacoffee.com/pangmo5"><img src="https://pangmo5.dev/buy-me-a-coffee.png" alt="Buy Me a Coffee" width="144"></a>

<a id="license"></a>
## ライセンス

[GNU Affero General Public License v3.0 only](../../LICENSE) (`AGPL-3.0-only`). Copyright (C) 2021-2026 PangMo5.

変更したバージョンを配布する場合は、対応するソースコードを同じライセンスで提供する必要があります。第13条では、ネットワーク経由で使われる変更版について、遠隔の利用者にも対応するソースコードを提供することを求めています。

このREADMEと`docs/LANGUAGE_MODELS.md`には、MPL-2.0で提供された以前の文書の寄稿が含まれています。各ファイルの表示どおり、[MPL-2.0](https://www.mozilla.org/MPL/2.0/)またはAGPL-3.0-onlyのどちらかで利用できます。プロジェクトは2021年にMITライセンスで始まり、2026年にMPL-2.0を経てAGPL-3.0-onlyへ移行しました。

利用しているパッケージのライセンスと正確なソースリビジョンは[THIRD_PARTY_NOTICES.md](../../THIRD_PARTY_NOTICES.md)に記録しています。このファイルとライセンスは配布アプリにも含まれます。
