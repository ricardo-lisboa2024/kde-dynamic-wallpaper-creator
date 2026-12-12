#!/usr/bin/env bash

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}"
PLASMA_RC="plasma-org.kde.plasma.desktop-appletsrc"

sync_wallpaper() {
    # Extract the [Wallpaper][org.kde.image][General] section from the desktop config
    SECTION=$(awk '/\[Wallpaper\]\[org\.kde\.image\]\[General\]/{flag=1; next} /^\[/{flag=0} flag' "$CONFIG_DIR/$PLASMA_RC")

    RAW_IMAGE=$(echo "$SECTION" | grep "^Image=" | head -n 1 | cut -d'=' -f2-)
    DYNAMIC_MODE=$(echo "$SECTION" | grep "^DynamicMode=" | head -n 1 | cut -d'=' -f2-)
    SCHEDULE_STATE=$(echo "$SECTION" | grep "^DarkLightScheduleState=" | head -n 1 | cut -d'=' -f2-)

    # Build a clean path to verify that the target file or theme directory exists on disk
    # Strip leading 'file://' and any trailing '#...' fragment (such as '#day-night')
    CLEAN_PATH="${RAW_IMAGE#file://}"
    CLEAN_PATH="${CLEAN_PATH%%#*}"

    # Resolve relative theme names against standard Plasma wallpaper directories
    if [[ -n "$CLEAN_PATH" && "$CLEAN_PATH" != /* ]]; then
        if [[ -e "$DATA_DIR/wallpapers/$CLEAN_PATH" ]]; then
            CLEAN_PATH="$DATA_DIR/wallpapers/$CLEAN_PATH"
            RAW_IMAGE="file://$CLEAN_PATH"
        elif [[ -e "/usr/share/wallpapers/$CLEAN_PATH" ]]; then
            CLEAN_PATH="/usr/share/wallpapers/$CLEAN_PATH"
            RAW_IMAGE="file://$CLEAN_PATH"
        fi
    fi

    # Write the full original URI (including '#day-night' if present) to kscreenlockerrc
    if [[ -n "$CLEAN_PATH" && -e "$CLEAN_PATH" ]]; then
        kwriteconfig6 --file kscreenlockerrc \
            --group Greeter --group Wallpaper --group org.kde.image --group General \
            --key Image "$RAW_IMAGE"

        if [[ -n "$DYNAMIC_MODE" ]]; then
            kwriteconfig6 --file kscreenlockerrc \
                --group Greeter --group Wallpaper --group org.kde.image --group General \
                --key DynamicMode "$DYNAMIC_MODE"
        else
            kwriteconfig6 --file kscreenlockerrc \
                --group Greeter --group Wallpaper --group org.kde.image --group General \
                --key DynamicMode --delete
        fi

        if [[ -n "$SCHEDULE_STATE" ]]; then
            kwriteconfig6 --file kscreenlockerrc \
                --group Greeter --group Wallpaper --group org.kde.image --group General \
                --key DarkLightScheduleState "$SCHEDULE_STATE"
        else
            kwriteconfig6 --file kscreenlockerrc \
                --group Greeter --group Wallpaper --group org.kde.image --group General \
                --key DarkLightScheduleState --delete
        fi
    fi
}

# Sync immediately when the service starts
sync_wallpaper

# Watch ~/.config for atomic writes/moves performed by Plasma
inotifywait -m -e close_write,moved_to --format '%f' "$CONFIG_DIR" | while read -r FILE; do
    if [[ "$FILE" == "$PLASMA_RC" ]]; then
        sleep 0.5
        sync_wallpaper
    fi
done
