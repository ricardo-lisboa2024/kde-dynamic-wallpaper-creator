# Dynamic Wallpaper Creator (Day / Night) — KDE Plasma 6
![Dynamic Wallpaper Creator Preview](Dynamic_wallpaper_preview.jpg)

A simple, native tool to create dynamic wallpapers that automatically switch between a **Day** and a **Night** version in **KDE Plasma 6**, without needing to install third-party plugins or external applications.

This is a personal project, not an official KDE tool.

## Requirements

- KDE Plasma 6 with the default wallpaper plugin (no extra package needed).
- Bash and the `file` utility (usually already installed; on Arch it comes from the `file` package).
- `jq` is optional: when present, the generated `metadata.json` is validated.
- No root access: everything is written under `~/.local/share/wallpapers/`
  (or `$XDG_DATA_HOME/wallpapers/` if you set that variable).

## How It Works in KDE Plasma 6

KDE Plasma natively supports day/night wallpapers when organized as local packages inside `~/.local/share/wallpapers/` using the following directory structure:

```text
my-theme/
├── metadata.json
└── contents/
    ├── images/
    │   └── 1920x1080.jpg       # Image displayed during the day
    └── images_dark/
        └── 1920x1080.jpg       # Image displayed at night (dark mode)
```

## Method 1: Using the Automated Script (Recommended)

1. Clone this repository:
   ```bash
   git https://github.com/ricardo-lisboa2024/kde-dynamic-wallpaper-creator
   cd kde-dynamic-wallpaper-creator
   ```

2. Run the interactive script:
   ```bash
   chmod +x create-dynamic-wallpaper.sh
   ./create-dynamic-wallpaper.sh
   ```

3. Enter the **theme name**, **author name**, and the **file paths** for the day and night images (you can simply drag and drop the image files directly into the terminal window).

The theme name is turned into a folder id (`My Theme` becomes `my-theme`), so it needs at least one Latin letter or digit. If a theme with the same name already exists, the script asks before replacing it.

### Options

| Option | Effect |
|---|---|
| `-y`, `--yes` | Replace an existing theme without asking |
| `--license SPDX` | License written to `metadata.json` (default: `CC-BY-SA-4.0`) |
| `-h`, `--help` | Show the usage summary |

## Method 2: Manual Setup

If you prefer to set it up manually:

1. Create the folders inside your user directory:
   ```bash
   mkdir -p ~/.local/share/wallpapers/my-theme/contents/{images,images_dark}
   ```
2. Copy the light image to `contents/images/` and the dark image to `contents/images_dark/`, renaming both to match their resolution (e.g., `1920x1080.png` or `1920x1080.jpg`).
3. Create the `metadata.json` file in the root of `~/.local/share/wallpapers/my-theme/`:
   ```json
   {
       "KPackageStructure": "Plasma/Wallpaper",
       "KPlugin": {
           "Authors": [
               {
                   "Name": "Your Name"
               }
           ],
           "Id": "my-theme",
           "License": "CC-BY-SA-4.0",
           "Name": "My Theme"
       }
   }
   ```

The `License` field describes the wallpaper package, not this script, and it is
shown in the Plasma wallpaper settings. The script writes `CC-BY-SA-4.0` by
default; pass `--license` (for example `--license MIT`) or edit the field if
your images use another license.

## How to Enable in KDE Plasma 6

1. Right-click on the Desktop and select **Desktop and Wallpaper** (or **Configure Desktop and Wallpaper**).
2. Under **Switch dynamic wallpapers**, select **Based on day-night cycle** (or *Use dark version when dark color scheme is active*).
3. Select your newly created theme from the list and click **Apply**.

## Bonus: Auto-Sync Desktop & Lock Screen Wallpaper (Plasma 6)

By default, KDE Plasma does not automatically apply your desktop wallpaper (or dynamic day/night theme) to the lock screen. This repository includes a lightweight `systemd` user service using `inotifywait` that mirrors any desktop wallpaper change directly to your lock screen in real time.

### Prerequisites
- `inotify-tools` (e.g., `sudo pacman -S inotify-tools` on Arch Linux)

### Installation
```bash
chmod +x extras/install-lockscreen-sync.sh
./extras/install-lockscreen-sync.sh
```

### Uninstall
```bash
chmod +x extras/uninstall-lockscreen-sync.sh
./extras/uninstall-lockscreen-sync.sh
```

## License

Copyright (C) 2026 Ricardo Lisboa

This project is licensed under the **GNU General Public License, version 2 or
any later version** (GPL-2.0-or-later): you may copy, modify and redistribute
it under the same terms, without warranty. The full text is in
[LICENSE](LICENSE).
