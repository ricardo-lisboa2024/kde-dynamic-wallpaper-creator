#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
set -e

# ==============================================================================
# Dynamic Wallpaper Generator (Day / Night) for KDE Plasma 6
# ==============================================================================

echo "=================================================================="
echo "     Dynamic Wallpaper Creator (Day/Night) - KDE Plasma 6         "
echo "=================================================================="
echo ""

# 1. Collect user input
read -p "Theme name (e.g., My Dynamic Theme): " THEME_NAME
if [ -z "$THEME_NAME" ]; then
    echo "Error: Theme name cannot be empty."
    exit 1
fi

read -p "Author name [Default: $USER]: " AUTHOR_NAME
AUTHOR_NAME=${AUTHOR_NAME:-$USER}

read -e -p "Path to the DAY image (drag and drop the file here): " DAY_IMG
DAY_IMG="${DAY_IMG//\'/}"
DAY_IMG="${DAY_IMG//\"/}"
DAY_IMG=$(echo "$DAY_IMG" | xargs)

read -e -p "Path to the NIGHT image (drag and drop the file here): " NIGHT_IMG
NIGHT_IMG="${NIGHT_IMG//\'/}"
NIGHT_IMG="${NIGHT_IMG//\"/}"
NIGHT_IMG=$(echo "$NIGHT_IMG" | xargs)

# Validate that the files exist
if [ ! -f "$DAY_IMG" ] || [ ! -f "$NIGHT_IMG" ]; then
    echo "Error: One or both images were not found. Please check the file paths."
    exit 1
fi

# 2. Generate a clean ID for the folder (lowercase, no spaces or accents)
THEME_ID=$(echo "$THEME_NAME" | iconv -t ascii//TRANSLIT 2>/dev/null || echo "$THEME_NAME")
THEME_ID=$(echo "$THEME_ID" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9]/-/g' | sed 's/--*/-/g' | sed 's/^-//;s/-$//')

DESTINATION="$HOME/.local/share/wallpapers/$THEME_ID"

echo ""
echo ">>> Creating directory structure in $DESTINATION..."
rm -rf "$DESTINATION"
mkdir -p "$DESTINATION/contents/images"
mkdir -p "$DESTINATION/contents/images_dark"

# 3. Detect image resolution or fallback to 1920x1080
DAY_EXT="${DAY_IMG##*.}"
NIGHT_EXT="${NIGHT_IMG##*.}"

RESOLUTION=$(file "$DAY_IMG" 2>/dev/null | grep -oE '[0-9]{3,5} ?x ?[0-9]{3,5}' | head -n1 | tr -d ' ')
RESOLUTION=${RESOLUTION:-"1920x1080"}

cp "$DAY_IMG" "$DESTINATION/contents/images/${RESOLUTION}.${DAY_EXT}"
cp "$NIGHT_IMG" "$DESTINATION/contents/images_dark/${RESOLUTION}.${NIGHT_EXT}"

# 4. Create metadata.json following the KDE Plasma 6 standard
cat << JSON_EOF > "$DESTINATION/metadata.json"
{
    "KPackageStructure": "Plasma/Wallpaper",
    "KPlugin": {
        "Authors": [
            {
                "Name": "$AUTHOR_NAME"
            }
        ],
        "Id": "$THEME_ID",
        "License": "CC-BY-SA-4.0",
        "Name": "$THEME_NAME"
    }
}
JSON_EOF

echo ""
echo "=================================================================="
echo "Success! The wallpaper '$THEME_NAME' has been installed."
echo "Open: System Settings > Wallpaper"
echo "And select: Switch dynamic wallpapers > Based on day-night cycle"
echo "=================================================================="
exit 0
