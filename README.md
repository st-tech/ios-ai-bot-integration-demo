# ios-anthropic-bot-demo
Demo for integrating an AI bot into an existing iOS app

*[日本語版はこちら](#日本語)*

## Project structure
- `Bot Demo/Bot Demo.xcodeproj` — the demo iOS app ("Bot Demo" / ParkourPro).
- `Bot Demo/Frameworks/BotClient` — a local Swift package providing the chat bot UI and WebKit bridge. The bot's actual logic (Anthropic SDK calls, tools, system prompt) is TypeScript, bundled into the package as a WebKit resource.

## Setup

### 1. Build the BotClient JavaScript bundle
The bot's TypeScript source lives in `Bot Demo/Frameworks/BotClient/Sources/BotClient/Resources/source` and is compiled into `Resources/BotClientWebResources/bundle.js`, which the Swift package loads into a hidden `WKWebView` at runtime. This bundle is **not** committed to the repo — generate it before building the Xcode project:

```sh
cd "Bot Demo/Frameworks/BotClient/Sources/BotClient/Resources/source"
npm install
npm run build
```

Re-run `npm run build` (or `npm run watch` for continuous rebuilds) any time you change the `.ts` files or prompts under `prompts/`.

### 2. Add your Anthropic API key
Set your key in `Bot Demo/Bot Demo/FakeApp/Bot/BotConfig.swift` (`BotConfig.apiKey`). The key is used client-side (`dangerouslyAllowBrowser`), which is fine for this demo but not something to do in a shipping app.

### 3. Open and run the app
Open `Bot Demo/Bot Demo.xcodeproj` in Xcode and run the "Bot Demo" scheme.

## License
[MIT](LICENSE)

---

## 日本語

*[Read this in English](#ios-anthropic-bot-demo)*

既存のiOSアプリにAIボットを統合するデモです。

### プロジェクト構成
- `Bot Demo/Bot Demo.xcodeproj` — デモ用のiOSアプリ（「Bot Demo」/ ParkourPro）。
- `Bot Demo/Frameworks/BotClient` — チャットボットのUIとWebKitブリッジを提供するローカルSwiftパッケージ。ボットの実処理（Anthropic SDKの呼び出し、各種ツール、システムプロンプト）はTypeScriptで実装されており、WebKitリソースとしてパッケージにバンドルされています。

### セットアップ

#### 1. BotClientのJavaScriptバンドルをビルドする
ボットのTypeScriptソースは `Bot Demo/Frameworks/BotClient/Sources/BotClient/Resources/source` にあり、コンパイルされて `Resources/BotClientWebResources/bundle.js` になります。Swiftパッケージは実行時にこれを非表示の`WKWebView`へ読み込みます。このバンドルはリポジトリに**コミットされていません**。Xcodeプロジェクトをビルドする前に、次のコマンドで生成してください。

```sh
cd "Bot Demo/Frameworks/BotClient/Sources/BotClient/Resources/source"
npm install
npm run build
```

`.ts`ファイルや`prompts/`以下のプロンプトを変更した場合は、`npm run build`（継続的にビルドしたい場合は`npm run watch`）を再実行してください。

#### 2. Anthropic APIキーを設定する
`Bot Demo/Bot Demo/FakeApp/Bot/BotConfig.swift` の`BotConfig.apiKey`に、自分のAPIキーを設定してください。このキーはクライアント側で直接使用されます（`dangerouslyAllowBrowser`）。このデモでは問題ありませんが、実際にリリースするアプリでは絶対に行わないでください。

#### 3. アプリを開いて実行する
Xcodeで`Bot Demo/Bot Demo.xcodeproj`を開き、「Bot Demo」スキームを実行してください。

### ライセンス
[MIT](LICENSE)
