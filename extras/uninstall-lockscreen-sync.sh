#!/usr/bin/env bash
set -e

echo "Uninstalling KDE Plasma lock screen wallpaper sync service..."

if systemctl --user is-enabled --quiet sync-kde-lockscreen.service 2>/dev/null || \
   systemctl --user is-active --quiet sync-kde-lockscreen.service 2>/dev/null; then
    systemctl --user disable --now sync-kde-lockscreen.service
fi

rm -f "$HOME/.local/bin/sync-kde-lockscreen.sh"
rm -f "$HOME/.config/systemd/user/sync-kde-lockscreen.service"

systemctl --user daemon-reload

echo "Done! Lock screen wallpaper sync service has been removed."
