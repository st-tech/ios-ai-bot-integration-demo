# ios-anthropic-bot-demo
Demo for integrating an AI bot into an existing iOS app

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
