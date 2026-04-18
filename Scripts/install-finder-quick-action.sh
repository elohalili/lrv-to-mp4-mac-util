#!/bin/zsh

set -euo pipefail

REPO_ROOT=${0:A:h:h}
WORKFLOW_NAME="LRV to MP4"
TEMPLATE_DIR="$REPO_ROOT/FinderQuickActionTemplate"
RUNNER_SOURCE="$REPO_ROOT/Scripts/finder-quick-action-runner.sh"
SUPPORT_DIR="$HOME/Library/Application Support/LRVToMP4MacUtil"
BIN_DIR="$SUPPORT_DIR/bin"
SERVICES_DIR="$HOME/Library/Services"
WORKFLOW_DIR="$SERVICES_DIR/$WORKFLOW_NAME.workflow"
TEMP_DIR=$(mktemp -d)

cleanup() {
  rm -rf "$TEMP_DIR"
}

trap cleanup EXIT

xml_escape() {
  local value="$1"
  value=${value//&/&amp;}
  value=${value//</&lt;}
  value=${value//>/&gt;}
  print -r -- "$value"
}

echo "Building Finder CLI helper..."
cd "$REPO_ROOT"
swift build -c release --product lrv-to-mp4-cli

mkdir -p "$BIN_DIR" "$SERVICES_DIR"
cp ".build/release/lrv-to-mp4-cli" "$BIN_DIR/lrv-to-mp4-cli"
cp "$RUNNER_SOURCE" "$BIN_DIR/finder-quick-action-runner.sh"
chmod +x "$BIN_DIR/lrv-to-mp4-cli" "$BIN_DIR/finder-quick-action-runner.sh"

mkdir -p "$TEMP_DIR/$WORKFLOW_NAME.workflow/Contents/Resources"
cp "$TEMPLATE_DIR/Contents/Info.plist" "$TEMP_DIR/$WORKFLOW_NAME.workflow/Contents/Info.plist"
cp "$TEMPLATE_DIR/Contents/version.plist" "$TEMP_DIR/$WORKFLOW_NAME.workflow/Contents/version.plist"

RUNNER_PATH="$BIN_DIR/finder-quick-action-runner.sh"
ESCAPED_RUNNER_PATH=$(xml_escape "$RUNNER_PATH")
ESCAPED_RUNNER_PATH=${ESCAPED_RUNNER_PATH//&/\\&}
ESCAPED_RUNNER_PATH=${ESCAPED_RUNNER_PATH//|/\\|}

sed "s|__RUNNER_PATH__|$ESCAPED_RUNNER_PATH|g" \
  "$TEMPLATE_DIR/Contents/Resources/document.wflow.template" \
  > "$TEMP_DIR/$WORKFLOW_NAME.workflow/Contents/Resources/document.wflow"

plutil -lint "$TEMP_DIR/$WORKFLOW_NAME.workflow/Contents/Info.plist" >/dev/null
plutil -lint "$TEMP_DIR/$WORKFLOW_NAME.workflow/Contents/Resources/document.wflow" >/dev/null

rm -rf "$WORKFLOW_DIR"
cp -R "$TEMP_DIR/$WORKFLOW_NAME.workflow" "$WORKFLOW_DIR"

touch "$SERVICES_DIR"

echo ""
echo "Installed Quick Action:"
echo "  $WORKFLOW_DIR"
echo ""
echo "Helper files:"
echo "  $BIN_DIR/lrv-to-mp4-cli"
echo "  $BIN_DIR/finder-quick-action-runner.sh"
echo ""
echo "Next steps:"
echo "1. Open Finder."
echo "2. Right-click a folder that contains .LRV files."
echo "3. Open Quick Actions or Services."
echo "4. Choose \"$WORKFLOW_NAME\"."
echo ""
echo "If it does not appear immediately, relaunch Finder or log out and back in."
