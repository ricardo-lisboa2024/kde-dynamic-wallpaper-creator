#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
# ==============================================================================
# Dynamic Wallpaper Creator (Day / Night) for KDE Plasma 6
# Builds a wallpaper package under ~/.local/share/wallpapers/<theme-id>/.
# ==============================================================================

set -Eeuo pipefail

readonly WALLPAPERS_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/wallpapers"
META_LICENSE="CC-BY-SA-4.0"
ASSUME_YES=0

die()  { printf 'Error: %s\n' "$*" >&2; exit 1; }
warn() { printf 'Warning: %s\n' "$*" >&2; }

usage() {
    cat <<EOF
Usage: $(basename "$0") [options]

Creates a day/night wallpaper package for KDE Plasma 6 in
$WALLPAPERS_DIR/<theme-id>/.

Options:
  -y, --yes            Overwrite an existing theme without asking
      --license SPDX   License written to metadata.json
                       (default: $META_LICENSE)
  -h, --help           Show this help

The script is interactive: it asks for the theme name, the author name and the
paths of the day and night images.
EOF
}

while (($#)); do
    case "$1" in
        -y|--yes)   ASSUME_YES=1 ;;
        --license)
            [[ -n "${2:-}" ]] || die "--license needs a value (e.g. MIT)"
            META_LICENSE="$2"
            shift
            ;;
        -h|--help)  usage; exit 0 ;;
        *)          die "unknown option: $1 (try --help)" ;;
    esac
    shift
done

command -v file >/dev/null 2>&1 || die "the 'file' utility is required (package: file)"

printf '==================================================================\n'
printf '     Dynamic Wallpaper Creator (Day/Night) - KDE Plasma 6         \n'
printf '==================================================================\n\n'

read -r -p "Theme name (e.g., My Dynamic Theme): " THEME_NAME
[[ -n "${THEME_NAME//[[:space:]]/}" ]] || die "theme name cannot be empty"

printf -v DEFAULT_AUTHOR '%s' "${USER:-$(id -un)}"
read -r -p "Author name [Default: $DEFAULT_AUTHOR]: " AUTHOR_NAME
AUTHOR_NAME="${AUTHOR_NAME:-$DEFAULT_AUTHOR}"

# Drag and drop quotes or escapes spaces; read already removes the escapes.
read -e -p "Path to the DAY image (drag and drop the file here): " DAY_IMG
read -e -p "Path to the NIGHT image (drag and drop the file here): " NIGHT_IMG

clean_path() {
    local p="$1"
    p="${p%$'\r'}"
    p="${p#"${p%%[![:space:]]*}"}"
    p="${p%"${p##*[![:space:]]}"}"
    p="${p#\'}"; p="${p%\'}"
    p="${p#\"}"; p="${p%\"}"
    case "$p" in
        "~/"*) p="$HOME/${p#\~/}" ;;
    esac
    printf '%s' "$p"
}

DAY_IMG="$(clean_path "$DAY_IMG")"
NIGHT_IMG="$(clean_path "$NIGHT_IMG")"

[[ -f "$DAY_IMG" ]]   || die "day image not found: $DAY_IMG"
[[ -f "$NIGHT_IMG" ]] || die "night image not found: $NIGHT_IMG"

slugify() {
    local s
    s="$(printf '%s' "$1" | iconv -f utf-8 -t ascii//TRANSLIT 2>/dev/null \
         || printf '%s' "$1")"
    s="$(printf '%s' "$s" | tr '[:upper:]' '[:lower:]')"
    printf '%s' "$s" | sed -e 's/[^a-z0-9]\+/-/g' -e 's/^-//' -e 's/-$//'
}

THEME_ID="$(slugify "$THEME_NAME")"
[[ -n "$THEME_ID" ]] || die "theme name must contain at least one Latin letter or digit (e.g. 'Sunrise')"

ext_of() { printf '%s' "${1##*.}" | tr '[:upper:]' '[:lower:]'; }
DAY_EXT="$(ext_of "$DAY_IMG")"
NIGHT_EXT="$(ext_of "$NIGHT_IMG")"

case "$DAY_EXT" in
    jpg|jpeg|png|webp|avif) ;;
    *) die "unsupported day image type: .$DAY_EXT (jpg, jpeg, png, webp or avif)" ;;
esac
case "$NIGHT_EXT" in
    jpg|jpeg|png|webp|avif) ;;
    *) die "unsupported night image type: .$NIGHT_EXT (jpg, jpeg, png, webp or avif)" ;;
esac

if [[ "$DAY_EXT" != "$NIGHT_EXT" ]]; then
    warn "day ($DAY_EXT) and night ($NIGHT_EXT) images have different extensions"
fi

# Pick the largest "WxH" in `file` output: density values such as 300x300 lose
# to the real dimensions of any wallpaper-sized image.
detect_resolution() {
    file -b "$1" 2>/dev/null \
        | grep -oE '[0-9]{3,5}[[:space:]]*x[[:space:]]*[0-9]{3,5}' \
        | tr -d ' ' \
        | awk -F'x' '{ if ($1 * $2 > best) { best = $1 * $2; line = $0 } }
                     END { if (line) print line }'
}

RESOLUTION="$(detect_resolution "$DAY_IMG" || true)"
if [[ -z "$RESOLUTION" ]]; then
    RESOLUTION="1920x1080"
    warn "could not detect the day image resolution; using $RESOLUTION"
fi

NIGHT_RESOLUTION="$(detect_resolution "$NIGHT_IMG" || true)"
if [[ -n "$NIGHT_RESOLUTION" && "$NIGHT_RESOLUTION" != "$RESOLUTION" ]]; then
    warn "night image is $NIGHT_RESOLUTION but the day image is $RESOLUTION; both files are named $RESOLUTION"
fi

DESTINATION="$WALLPAPERS_DIR/$THEME_ID"

# Never let the cleanup below reach $WALLPAPERS_DIR itself.
case "$DESTINATION" in
    "$WALLPAPERS_DIR"/?*) ;;
    *) die "refusing to write to '$DESTINATION'" ;;
esac

if [[ -e "$DESTINATION" ]]; then
    if ((ASSUME_YES)); then
        printf '>>> Replacing the existing theme %s\n' "$THEME_ID"
    else
        read -r -p "Theme '$THEME_ID' already exists. Overwrite? [y/N] " answer
        case "$answer" in
            [yY]|[yY][eE][sS]) ;;
            *) die "cancelled" ;;
        esac
    fi
    rm -rf -- "$DESTINATION"
fi

printf '\n>>> Creating directory structure in %s...\n' "$DESTINATION"
mkdir -p "$DESTINATION/contents/images" "$DESTINATION/contents/images_dark"

cp -- "$DAY_IMG"   "$DESTINATION/contents/images/${RESOLUTION}.${DAY_EXT}"
cp -- "$NIGHT_IMG" "$DESTINATION/contents/images_dark/${RESOLUTION}.${NIGHT_EXT}"

json_escape() {
    local s="$1"
    s="${s//\\/\\\\}"
    s="${s//\"/\\\"}"
    printf '%s' "$s"
}

cat > "$DESTINATION/metadata.json" <<JSON
{
    "KPackageStructure": "Plasma/Wallpaper",
    "KPlugin": {
        "Authors": [
            {
                "Name": "$(json_escape "$AUTHOR_NAME")"
            }
        ],
        "Id": "$(json_escape "$THEME_ID")",
        "License": "$(json_escape "$META_LICENSE")",
        "Name": "$(json_escape "$THEME_NAME")"
    }
}
JSON

if command -v jq >/dev/null 2>&1; then
    jq empty "$DESTINATION/metadata.json" \
        || die "generated metadata.json is not valid JSON"
fi

printf '\n==================================================================\n'
printf "Success! The wallpaper '%s' has been installed.\n" "$THEME_NAME"
printf 'Open: System Settings > Wallpaper\n'
printf 'And select: Switch dynamic wallpapers > Based on day-night cycle\n'
printf '==================================================================\n'
