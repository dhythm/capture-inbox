# Capture Inbox

macOS のメニューバーに常駐し、⌥⌘C でクリップボードの内容を日付別の Markdown に追記します。画像は Vision OCR で読み取り、Foundation Models で分類します。取り込みから保存まで完全にオフラインで動作します。

## できること

- テキストや画像を、作業中のアプリを切り替えずに保存
- 日本語と英語の画像から本文を抽出し、元画像も PNG で保存
- 予定・お金・メモ・連絡・その他の分類、最大3つのタグ、一言要約を自動付与
- OCR や分類に失敗しても、取得できた内容を未分類で保存

## 使い方

1. アプリを起動し、メニューバーのトレイアイコンから「設定を開く…」で出力先を確認します。初期値は `~/Documents/CaptureInbox` です。
2. テキストか画像をコピーし、⌥⌘C を押します。両方が含まれる場合は画像を優先します。メニューの「今すぐ取り込む」でも実行できます。
3. メニューで結果を確認し、「出力フォルダを開く」でその日のファイルを開いてください。アプリを止めるには「終了」を選びます。

たとえば、画像から読み取った予定は `2026-12-27.md` に次のように記録されます。

```markdown
# 2026-12-27

## 14:32:05

- 分類: 予定
- タグ: #打ち合わせ #企画
- 要約: 12月28日10時から企画会議。

![capture](attachments/2026-12-27-143205.png)

12月28日 10:00 企画会議
会議室A
```

同じ秒に保存した画像には `-1`、`-2` の順に番号を付けます。

## 前提条件

| 項目 | 条件 |
| --- | --- |
| Mac | Apple Silicon |
| OS | macOS 26 以降 |
| 開発環境 | Xcode 26、Swift 5 モード |
| 自動分類 | Apple Intelligence を有効化し、モデルの準備を完了 |

## ビルド手順（Mac 上）

**このリポジトリのコードは Linux 環境で作成されており、Mac 上の Xcode でのビルド確認は未実施です**

1. このリポジトリを `git clone` します。
2. Xcode 26 で `CaptureInbox.xcodeproj` を開きます。
3. CaptureInbox ターゲットの Signing & Capabilities で Team に自分の Personal Team を選びます。Bundle ID は `com.dhythm.CaptureInbox` です。
4. 実行先を My Mac にして ⌘R を押します。Dock には表示されません。メニューバーのトレイアイコンを確認してください。

### うまく動かないとき

ホットキーの登録に失敗した場合は、ほかのアプリで ⌥⌘C が使われていないか確認し、Capture Inbox を再起動してください。保存エラーが出たら、設定で書き込み可能なフォルダを選んで再度取り込んでください。

## 仕組み

- Carbon の `RegisterEventHotKey` で ⌥⌘C を登録します。ホットキーのための追加の許可は不要です。
- Vision の認識言語は主言語の `ja-JP` を先頭にし、次に `en-US` を指定します。読めない画像は未分類とし、画像リンクだけを残します。
- Foundation Models のコンテキストは 4,096 トークンです。指示や生成結果の余地を確保するため、毎回新しいセッションに本文の先頭800文字だけを渡します。Markdown には本文全体を保存します。
- モデルが使えない場合や生成に失敗した場合は未分類とし、タグと要約を省きます。生成された分類名が5種類に一致しない場合は「その他」にします。

## v1 の制限

- OCR は横書きが前提です。縦書きや段組みでは文字や読み順を誤ることがあります。
- ホットキーは ⌥⌘C 固定です。
- 画面キャプチャ自体は行いません。スクリーンショットを使う場合は先にクリップボードにコピーしてください。

## ファイル構成

| パス（Swift ファイルとアセットは CaptureInbox/ 内） | 役割 |
| --- | --- |
| CaptureInbox.xcodeproj/project.pbxproj | Xcode プロジェクト設定 |
| CaptureInboxApp.swift、AppDelegate.swift | シーンと起動処理 |
| AppState.swift | 状態管理と取り込み処理 |
| HotKeyManager.swift、ClipboardReader.swift | キー登録とクリップボードの読み取り |
| OCRService.swift | Vision による文字認識 |
| Classifier.swift、ClassificationModels.swift | 分類と出力形式 |
| MarkdownWriter.swift | Markdown 追記と画像保存 |
| MenuBarView.swift、SettingsView.swift | メニューと設定画面 |
| Assets.xcassets | AppIcon と AccentColor |

## プライバシー

ネットワーク送信コードはありません。OCR と分類は端末内で実行します。本文と画像は指定フォルダにそのまま保存されます。端末内だけに保管する場合は、クラウド同期の対象外のフォルダを選んでください。
