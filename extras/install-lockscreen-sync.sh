#!/usr/bin/env bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Instalando sincronizador de papel de parede da tela de bloqueio..."

# Verifica dependência
if ! command -v inotifywait &> /dev/null; then
    echo "Erro: 'inotify-tools' não está instalado. Instale-o antes de continuar (ex: sudo pacman -S inotify-tools)."
    exit 1
fi

mkdir -p "$HOME/.local/bin"
mkdir -p "$HOME/.config/systemd/user"

cp "$SCRIPT_DIR/sync-kde-lockscreen.sh" "$HOME/.local/bin/sync-kde-lockscreen.sh"
chmod +x "$HOME/.local/bin/sync-kde-lockscreen.sh"

cp "$SCRIPT_DIR/sync-kde-lockscreen.service" "$HOME/.config/systemd/user/sync-kde-lockscreen.service"

systemctl --user daemon-reload
systemctl --user enable --now sync-kde-lockscreen.service

echo "Concluído! A tela de bloqueio agora será sincronizada automaticamente com a área de trabalho."
