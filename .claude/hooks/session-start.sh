#!/usr/bin/env bash
# Installs the pinned Flutter SDK in Claude Code on the web sandboxes, where
# Flutter is not preinstalled. Does nothing on a local machine.
set -euo pipefail

[ "${CLAUDE_CODE_REMOTE:-}" = "true" ] || exit 0

FLUTTER_VERSION="3.50.3"
FLUTTER_HOME="$HOME/flutter"

if ! command -v flutter >/dev/null 2>&1 && [ ! -x "$FLUTTER_HOME/bin/flutter" ]; then
  git clone --depth 1 --branch "$FLUTTER_VERSION" \
    https://github.com/flutter/flutter.git "$FLUTTER_HOME" >/dev/null 2>&1
fi

export PATH="$FLUTTER_HOME/bin:$PATH"
if [ -n "${CLAUDE_ENV_FILE:-}" ]; then
  echo "export PATH=\"$FLUTTER_HOME/bin:\$PATH\"" >> "$CLAUDE_ENV_FILE"
fi

flutter config --no-analytics >/dev/null 2>&1 || true
cd "${CLAUDE_PROJECT_DIR:-.}"
flutter pub get >/dev/null
echo "Flutter $(flutter --version | head -1 | awk '{print $2}') ready"
