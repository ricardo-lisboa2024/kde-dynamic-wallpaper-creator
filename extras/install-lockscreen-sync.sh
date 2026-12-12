#!/usr/bin/env bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Installing KDE Plasma lock screen wallpaper sync service..."

# Check dependency
if ! command -v inotifywait &> /dev/null; then
    echo "Error: 'inotify-tools' is not installed. Please install it first (e.g., sudo pacman -S inotify-tools)."
    exit 1
fi

mkdir -p "$HOME/.local/bin"
mkdir -p "$HOME/.config/systemd/user"

cp "$SCRIPT_DIR/sync-kde-lockscreen.sh" "$HOME/.local/bin/sync-kde-lockscreen.sh"
chmod +x "$HOME/.local/bin/sync-kde-lockscreen.sh"

cp "$SCRIPT_DIR/sync-kde-lockscreen.service" "$HOME/.config/systemd/user/sync-kde-lockscreen.service"

systemctl --user daemon-reload
systemctl --user enable sync-kde-lockscreen.service
systemctl --user restart sync-kde-lockscreen.service

echo "Done! Your lock screen wallpaper will now stay in sync with your desktop."

