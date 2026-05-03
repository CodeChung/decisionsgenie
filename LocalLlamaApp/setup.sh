#!/usr/bin/env bash
# One-shot scaffold for LocalLlamaApp.
#
# Generates a fresh React Native project alongside this folder, then drops the
# custom App.tsx + src/ into it and installs llama.rn + react-native-device-info.
#
# Re-runnable: if ./LocalLlamaApp already exists, the script skips `init` and
# just refreshes the source files + dependencies.

set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_DIR="$HERE/LocalLlamaApp"

if ! command -v node >/dev/null 2>&1; then
  echo "Node.js is required. Install Node 18+ and re-run." >&2
  exit 1
fi
if ! command -v pod >/dev/null 2>&1; then
  echo "CocoaPods is required. Install with: sudo gem install cocoapods" >&2
  exit 1
fi
if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "iOS builds require macOS." >&2
  exit 1
fi

if [[ ! -d "$APP_DIR" ]]; then
  echo "==> Scaffolding new React Native project at $APP_DIR"
  cd "$HERE"
  npx --yes @react-native-community/cli@latest init LocalLlamaApp --skip-install
else
  echo "==> Reusing existing $APP_DIR"
fi

echo "==> Copying custom App.tsx and src/"
cp "$HERE/App.tsx" "$APP_DIR/App.tsx"
mkdir -p "$APP_DIR/src"
cp "$HERE/src/"*.ts "$APP_DIR/src/"

echo "==> Installing JS dependencies"
cd "$APP_DIR"
npm install
npm install llama.rn@^0.11.2 react-native-device-info@^14.0.1 react-native-fs@^2.20.0

echo "==> Running pod install"
cd "$APP_DIR/ios"
pod install

cat <<'EOF'

==> Done.

Next steps (manual):
  1. Download the model:
       curl -L -o ~/Downloads/Llama-3.2-1B-Instruct-Q4_K_M.gguf \
         https://huggingface.co/bartowski/Llama-3.2-1B-Instruct-GGUF/resolve/main/Llama-3.2-1B-Instruct-Q4_K_M.gguf

  2. Open the workspace in Xcode:
       open LocalLlamaApp/ios/LocalLlamaApp.xcworkspace

  3. Drag the .gguf into the Xcode project navigator.
     - Check "Copy items if needed"
     - Check "Add to target: LocalLlamaApp"
     - Verify it lands in Build Phases > Copy Bundle Resources

  4. Run:
       cd LocalLlamaApp
       npx react-native run-ios

EOF
