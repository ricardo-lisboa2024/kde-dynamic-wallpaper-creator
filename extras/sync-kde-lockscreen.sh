#!/usr/bin/env bash

CONFIG_DIR="$HOME/.config"
PLASMA_RC="plasma-org.kde.plasma.desktop-appletsrc"

sync_wallpaper() {
    # Captura apenas o bloco [Wallpaper][org.kde.image][General]
    SECTION=$(awk '/\[Wallpaper\]\[org\.kde\.image\]\[General\]/{flag=1; next} /^\[/{flag=0} flag' "$CONFIG_DIR/$PLASMA_RC")

    RAW_IMAGE=$(echo "$SECTION" | grep "^Image=" | head -n 1 | cut -d'=' -f2-)
    DYNAMIC_MODE=$(echo "$SECTION" | grep "^DynamicMode=" | head -n 1 | cut -d'=' -f2-)
    SCHEDULE_STATE=$(echo "$SECTION" | grep "^DarkLightScheduleState=" | head -n 1 | cut -d'=' -f2-)

    # Cria um caminho limpo apenas para validar se o arquivo/pasta existe no disco
    # Remove 'file://' do início e qualquer sufixo '#...' (como '#day-night') do final
    CLEAN_PATH="${RAW_IMAGE#file://}"
    CLEAN_PATH="${CLEAN_PATH%%#*}"

    # Resolve caso seja um nome relativo de tema
    if [[ -n "$CLEAN_PATH" && "$CLEAN_PATH" != /* ]]; then
        if [[ -e "$HOME/.local/share/wallpapers/$CLEAN_PATH" ]]; then
            CLEAN_PATH="$HOME/.local/share/wallpapers/$CLEAN_PATH"
            RAW_IMAGE="file://$CLEAN_PATH"
        elif [[ -e "/usr/share/wallpapers/$CLEAN_PATH" ]]; then
            CLEAN_PATH="/usr/share/wallpapers/$CLEAN_PATH"
            RAW_IMAGE="file://$CLEAN_PATH"
        fi
    fi

    # Se o caminho limpo existir no disco, grava a string original completa (com #day-night) no kscreenlockerrc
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

sync_wallpaper

inotifywait -m -e close_write,moved_to --format '%f' "$CONFIG_DIR" | while read -r FILE; do
    if [[ "$FILE" == "$PLASMA_RC" ]]; then
        sleep 0.5
        sync_wallpaper
    fi
done
