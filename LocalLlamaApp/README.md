# LocalLlamaApp

A minimal React Native iOS app that runs a local LLM via [llama.rn](https://github.com/mybigday/llama.rn). One input field, one response field. Enforces a hard cap of **60% of device RAM** before loading the model.

## What's in this folder

```
App.tsx                     UI: input + response
src/llamaService.ts         Wrapper around llama.rn (load/generate/release)
src/ramBudget.ts            60% RAM budget check (refuses to load if over)
src/modelConfig.ts          Bundled model metadata
package.json                Dependencies reference
ios/Podfile.additions       Lines to add to the generated Podfile
setup.sh                    One-shot scaffold + dependency install
```

## Recommended model

**Llama 3.2 1B Instruct, Q4_K_M GGUF** — ~770 MB on disk, fits the 60% RAM budget on every iPhone that supports Metal (4 GB RAM and up).

Direct download:
```
https://huggingface.co/bartowski/Llama-3.2-1B-Instruct-GGUF/resolve/main/Llama-3.2-1B-Instruct-Q4_K_M.gguf
```

## Setup (run once)

The setup script generates a fresh React Native project using the official CLI, then drops the custom files in.

```bash
cd "/Users/harrychung/Documents/Claude/Projects/Decision Maker/LocalLlamaApp"
bash setup.sh
```

What it does:
1. `npx @react-native-community/cli@latest init LocalLlamaApp --skip-install` (fresh RN scaffold)
2. Copies the custom App.tsx and src/ over the generated ones
3. `npm install` + adds `llama.rn`, `react-native-device-info`, and `react-native-fs`
4. `cd ios && pod install`

After the script finishes, you'll have a working RN project at `./LocalLlamaApp/` (a subfolder).

## Add the model to the iOS bundle

The model is bundled as a static resource (your choice). The script can't add it to the Xcode project for you — that step is manual:

1. Download `Llama-3.2-1B-Instruct-Q4_K_M.gguf` from the URL above.
2. Open `ios/LocalLlamaApp.xcworkspace` in Xcode.
3. Drag the `.gguf` file into the project navigator. In the dialog, check **Copy items if needed** and **Add to target: LocalLlamaApp**.
4. Verify it appears under **Build Phases → Copy Bundle Resources**.

The app reads it at runtime from `MainBundle/Llama-3.2-1B-Instruct-Q4_K_M.gguf`.

## Run

```bash
cd LocalLlamaApp
npx react-native run-ios
```

First load takes 5–15 seconds depending on device. Subsequent generations are fast.

## RAM budget logic

`src/ramBudget.ts` resolves total physical RAM via `react-native-device-info` and refuses to call `initLlama` if the model file size exceeds 60% of that. Specifically:

- `budget = totalRAM × 0.6`
- `estimatedFootprint = modelFileSize × 1.15` (weights + KV cache headroom for n_ctx=2048)
- If `estimatedFootprint > budget` → load is rejected with a clear error in the response field.

We also pass `n_ctx=2048` to llama.rn, which keeps the KV cache well under the headroom margin for the 1B model.

## Why iOS only

llama.rn supports both platforms but the Metal acceleration path is iOS-specific and we're optimizing for that. `Platform.OS !== 'ios'` is rejected at startup.
