#!/usr/bin/env bash
# mallangbrain-server base toolchain (no reboot, no GPU driver).
# Idempotent: safe to re-run.
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
LOG() { echo "[$(date +%H:%M:%S)] $*"; }
SDK="$HOME/sdk"
mkdir -p "$SDK" "$HOME/.local/bin"

LOG "apt base packages"
sudo apt-get update -qq
sudo apt-get install -y -qq build-essential curl git unzip xz-utils zip jq tmux ffmpeg \
  libglu1-mesa openjdk-17-jdk-headless ca-certificates gnupg >/dev/null

LOG "GitHub CLI (official apt repo)"
if ! command -v gh >/dev/null; then
  sudo mkdir -p -m 755 /etc/apt/keyrings
  curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg \
    | sudo tee /etc/apt/keyrings/githubcli-archive-keyring.gpg >/dev/null
  sudo chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" \
    | sudo tee /etc/apt/sources.list.d/github-cli.list >/dev/null
  sudo apt-get update -qq && sudo apt-get install -y -qq gh >/dev/null
fi

LOG "Node.js 24 (NodeSource)"
if ! command -v node >/dev/null || [ "$(node -v | cut -d. -f1 | tr -d v)" -lt 22 ]; then
  curl -fsSL https://deb.nodesource.com/setup_24.x | sudo -E bash - >/dev/null
  sudo apt-get install -y -qq nodejs >/dev/null
fi

LOG "uv (Python manager)"
if ! command -v uv >/dev/null && [ ! -x "$HOME/.local/bin/uv" ]; then
  curl -LsSf https://astral.sh/uv/install.sh | env UV_NO_MODIFY_PATH=1 sh >/dev/null
fi

LOG "Flutter SDK"
if [ ! -x "$SDK/flutter/bin/flutter" ]; then
  REL=$(curl -fsSL https://storage.googleapis.com/flutter_infra_release/releases/releases_linux.json)
  ARCHIVE=$(echo "$REL" | jq -r '.releases[] | select(.channel=="stable" and .version=="3.47.5") | .archive' | head -1)
  if [ -z "$ARCHIVE" ] || [ "$ARCHIVE" = "null" ]; then
    LOG "3.47.5 not in release list; using latest stable"
    HASH=$(echo "$REL" | jq -r '.current_release.stable')
    ARCHIVE=$(echo "$REL" | jq -r --arg h "$HASH" '.releases[] | select(.hash==$h) | .archive' | head -1)
  fi
  LOG "downloading $ARCHIVE"
  curl -fsSL "https://storage.googleapis.com/flutter_infra_release/releases/$ARCHIVE" -o /tmp/flutter.tar.xz
  tar -xJf /tmp/flutter.tar.xz -C "$SDK" && rm /tmp/flutter.tar.xz
fi
git config --global --add safe.directory "$SDK/flutter" || true

LOG "Android command-line tools"
ANDROID_HOME="$SDK/android"
if [ ! -x "$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager" ]; then
  XML=$(curl -fsSL https://dl.google.com/android/repository/repository2-3.xml)
  ZIP=$(echo "$XML" | grep -oE 'commandlinetools-linux-[0-9]+_latest\.zip' | sort -V | tail -1)
  LOG "downloading $ZIP"
  curl -fsSL "https://dl.google.com/android/repository/$ZIP" -o /tmp/cmdline.zip
  mkdir -p "$ANDROID_HOME/cmdline-tools"
  rm -rf /tmp/cmdline-tools && unzip -q /tmp/cmdline.zip -d /tmp
  rm -rf "$ANDROID_HOME/cmdline-tools/latest" && mv /tmp/cmdline-tools "$ANDROID_HOME/cmdline-tools/latest"
  rm /tmp/cmdline.zip
fi
SDKM="$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager"
LOG "Android SDK packages (platform 37, platform-tools, latest build-tools)"
yes | "$SDKM" --sdk_root="$ANDROID_HOME" --licenses >/dev/null 2>&1 || true
LIST=$("$SDKM" --sdk_root="$ANDROID_HOME" --list 2>/dev/null | awk '{print $1}')
BT=$(echo "$LIST" | grep -E '^build-tools/[0-9]+\.[0-9]+\.[0-9]+$' | sort -V | tail -1)
PLAT=$(echo "$LIST" | grep -E '^platforms/android-37(\.[0-9]+)?$' | sort -V | head -1)
LOG "installing platform-tools $PLAT $BT"
"$SDKM" --sdk_root="$ANDROID_HOME" "platform-tools" "$PLAT" "$BT"
yes | "$SDKM" --sdk_root="$ANDROID_HOME" --licenses >/dev/null 2>&1 || true

LOG "shared PATH profile (/etc/profile.d/mallang-tools.sh)"
sudo tee /etc/profile.d/mallang-tools.sh >/dev/null <<EOP
export ANDROID_HOME="$ANDROID_HOME"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export PATH="$HOME/.local/bin:$SDK/flutter/bin:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:\$PATH"
EOP
grep -q 'mallang-tools.sh' "$HOME/.bashrc" || echo '[ -f /etc/profile.d/mallang-tools.sh ] && . /etc/profile.d/mallang-tools.sh' >> "$HOME/.bashrc"
. /etc/profile.d/mallang-tools.sh

LOG "Flutter first run"
flutter config --no-analytics >/dev/null 2>&1 || true
flutter config --android-sdk "$ANDROID_HOME" >/dev/null
flutter --version
yes | flutter doctor --android-licenses >/dev/null 2>&1 || true

LOG "Claude Code (native installer)"
if ! command -v claude >/dev/null; then
  curl -fsSL https://claude.ai/install.sh | bash >/dev/null
fi
LOG "Codex CLI (npm global)"
if ! command -v codex >/dev/null; then
  sudo npm install -g @openai/codex >/dev/null 2>&1
fi

LOG "versions"
echo "gh: $(gh --version | head -1)"
echo "node: $(node -v)"
echo "uv: $(uv --version)"
echo "java: $(java -version 2>&1 | head -1)"
echo "claude: $(claude --version 2>/dev/null || echo missing)"
echo "codex: $(codex --version 2>/dev/null || echo missing)"
flutter doctor -v 2>&1 | grep -E '^\[|•' | head -40
df -h / | tail -1
LOG "DONE"
