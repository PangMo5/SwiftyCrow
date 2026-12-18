<!-- LANGUAGE-LINKS:START -->
[English](../CONFIGURATION.md) · [한국어](../ko/CONFIGURATION.md) · [日本語](CONFIGURATION.md) · [简体中文](../zh-Hans/CONFIGURATION.md) · [繁體中文](../zh-Hant/CONFIGURATION.md)
<!-- LANGUAGE-LINKS:END -->

<a id="configuration"></a>
# 設定

このガイドは`main`ブランチの内容に基づいています。お使いのバージョンの設定を確認するには、対応する[リリースタグ](https://github.com/PangMo5/SwiftyCrow/tags)からこのファイルを開いてください。

設定ファイルの標準の保存先は次のとおりです。

```
~/.config/SwiftyCrow/config.toml
```

環境変数`$XDG_CONFIG_HOME`を設定している場合は、`$XDG_CONFIG_HOME/SwiftyCrow/config.toml`を使います。初回起動時にファイルが作成され、設定を変更するたびに保存されます。アプリの起動中にファイルを直接編集しても変更が反映されます。

各テーブルはアプリの設定画面の項目に対応しています。

- **`[capture]`** 範囲をキャプチャするタイミング
- **`[languages]`** 原文の言語と翻訳先の言語
- **`[overlay]`** ライブ翻訳の表示方法
- **`[shortcuts]`** グローバルショートカットとキャプチャウインドウのショートカット
- **`[translation]`** 翻訳方式と文字認識
- **`[updates]`** アップデートの自動確認

最後に選んだ翻訳範囲は、設定ファイルとは別に保存されます。

- 範囲の位置とサイズは`~/Library/Application Support/SwiftyCrow/overlay-frame.json`に保存されます。

<a id="shortcut-syntax"></a>
## ショートカットの書式

ショートカットはskhd形式で記述します。修飾キーを`+`でつなぎ、` - `の後にキー名を入力します。修飾キーがなければ、キー名だけを入力します。

```
cmd + shift - c
ctrl + alt - space
cmd + ctrl + shift + alt - z
```

修飾キーには`cmd`、`ctrl`、`alt`（Option）、`shift`を使えます。キー名には英字、数字、`tab`、`return`、`space`、矢印キー（`left`、`right`、`up`、`down`）、記号などを指定します。割り当てを解除するには、空文字列を指定してください。

ライブ翻訳中は、画面の変化に合わせてキャプチャの間隔を調整します。画面が静止しているときは間隔を延ばし、表示が変わらない部分には以前の認識結果を使います。スクロールが止まるとすぐに再確認します。旧設定の`[capture].interval`は使われず、次回の保存時に削除されます。

<a id="capture"></a>
## `[capture]`

|キー|型|初期値|説明|
| --- | --- | --- | --- |
|`freezeBeforeSelection`|bool|`false`|通常はドラッグを終えた時点で選択範囲をキャプチャします。「設定」→「一般」で**範囲選択中に画面を固定**をオンにすると、範囲を選ぶ前にすべてのディスプレイをキャプチャします。メニューやポップオーバーが閉じても選択できます。ウインドウの選択とライブ翻訳では、引き続き現在の画面を使います。|

<a id="languages"></a>
## `[languages]`

原文の言語と翻訳先の言語は別々のテーブルで指定します。`code`にはBCP 47の言語タグを指定してください。原文の言語は自動検出も選べます。どちらもMacで翻訳できる言語で、原文の言語は文字認識にも対応している必要があります。翻訳方式に応じて必要なモデルをダウンロードします。

```toml
[languages.source]
code = "auto"

[languages.target]
code = "ko-KR"
```

|キー|型|初期値|説明|
| --- | --- | --- | --- |
|`source.code`|string|`"auto"`|**原文の言語**を指定します。初期値の`"auto"`では、行ごとに言語を判別します。言語を固定するには、`"en-US"`のように言語コードを入力してください。|
|`target.code`|string|システムの言語|**翻訳先の言語**を指定します。初期値はMacの優先言語です。|

<a id="overlay"></a>
## `[overlay]`

メニューバーの「**ライブ翻訳**」か`liveOverlay`のショートカットを使い、範囲やウインドウを選びます。同じボタンで選び直せます。訳文の上から元のアプリをクリックできます。操作ボタン、サイズ変更用の枠、開いている案内をクリックすると、SwiftyCrowが反応します。「**ライブ**」で一時停止・再開し、「**×**」で閉じます。

範囲を選ぶと、`toggleLiveOverlay`のショートカットまたは「**訳文を表示**」スイッチで訳文の表示を切り替えられます。非表示にするとキャプチャと翻訳が止まり、再表示すると同じ範囲で再開します。範囲を選ぶまでは、スイッチとショートカットは使えません。

|キー|型|初期値|説明|
| --- | --- | --- | --- |
|`hideOnHover`|bool|`false`|訳文にポインタを重ねている間は、原文を読めるように訳文を隠します。|
|`liveMode`|string|`"inPlace"`|`inPlace`では原文に訳文を重ねます。`window`では選択範囲に細い枠だけを残し、別のウインドウに訳文を表示します。|

<a id="shortcuts"></a>
## `[shortcuts]`

上記のskhd形式でショートカットを指定します。項目を省略した場合は、キャプチャに⇧⌘1、ライブ翻訳の範囲選択に⇧⌘2が割り当てられます。自分で設定したキーは保持されます。空文字列を指定すると、初期設定の割り当ても解除できます。

**グローバルショートカット**はほかのアプリを使っているときも有効です。

|キー|操作|
| --- | --- |
|`selectRegion`|範囲をドラッグするか、Spaceキーを押してウインドウをクリックするとキャプチャできます。|
|`liveOverlay`|ライブ翻訳する範囲やウインドウを選びます。もう一度押すと選び直せます。|
|`toggleLiveOverlay`|**前回選んだ範囲**でライブ翻訳を非表示にしたり、再開したりします。非表示にするとキャプチャと翻訳が止まります。|
|`toggleLive`|訳文を表示したままライブ翻訳を一時停止・再開します。|
|`toggleLiveMode`|「原文に重ねて表示」と「別のウインドウ」を切り替えます。|

**キャプチャウインドウのショートカット**は、キャプチャウインドウがアクティブなときだけ使えます。初期設定は次の表のとおりです。

|キー|操作|初期値|
| --- | --- | --- |
|`regionSave`|画像を保存|`cmd - s`|
|`regionCopyImage`|画像をコピー|`cmd - c`|
|`regionCopyOriginal`|原文をコピー|`cmd - o`|
|`regionCopyTranslation`|訳文をコピー|`cmd - t`|

```toml
[shortcuts]
selectRegion = "cmd + shift - c"
liveOverlay = "cmd + shift - o"
toggleLiveOverlay = "cmd + shift - k"
toggleLive = "cmd + shift - l"
toggleLiveMode = "cmd + shift - m"
```

> **2.6.0から**、`toggleOverlay`の名前が`liveOverlay`に変わりました。`toggleOverlay`は無視されるので、`liveOverlay`にショートカットを設定し直してください。

<a id="translation"></a>
## `[translation]`

|キー|型|初期値|説明|
| --- | --- | --- | --- |
|`strategy`|string|`"lowLatency"`|`lowLatency`は「速度優先」、`highFidelity`は「品質優先」です。「品質優先」にはmacOS 26.4以降と、使用可能な状態のApple Intelligenceが必要です。選択したモデルが使えなくても、別の方式に自動では切り替わりません。|
|`keepOCRReady`|bool|`false`|しばらく使わなかった後の待ち時間を短くするため、約10分ごととディスプレイのスリープ解除時に、アプリ内のサンプル文字を読み取ります。直前に文字を認識した場合や、ディスプレイのスリープ中、低電力モード、高温時、メモリ不足のときは実行しません。消費電力が増える場合があります。この処理で画面をキャプチャすることはありません。|

<a id="updates"></a>
## `[updates]`

|キー|型|初期値|説明|
| --- | --- | --- | --- |
|`automaticChecks`|bool|`true`|バックグラウンドで新しいバージョンを定期的に確認します。|
|`checkInterval`|string|`"daily"`|アップデートの確認間隔を`hourly`、`daily`、`weekly`から選べます。|
