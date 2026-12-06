#!/bin/sh
# Desinstala los dotfiles: quita los enlaces de stow y restaura el respaldo
# más reciente de ~/.local/share/dotfiles-backup/ (el respaldo se conserva).
# No desinstala paquetes ni desactiva servicios.
set -e
cd "$(dirname "$0")"

if ! command -v stow >/dev/null 2>&1; then
    echo "Error: stow no está instalado." >&2
    exit 1
fi

FORCE=0
if [ "$1" = "--si" ]; then
    FORCE=1
fi

BACKUP_PARENT="$HOME/.local/share/dotfiles-backup"
LATEST="$(ls -d "$BACKUP_PARENT"/*/ 2>/dev/null | sort | tail -n 1)"

if [ "$FORCE" -eq 0 ]; then
    echo "Esto quitará los enlaces de stow de $HOME."
    if [ -n "$LATEST" ]; then
        echo "Y restaurará el respaldo más reciente: $LATEST"
    else
        echo "No hay ningún respaldo para restaurar."
    fi
    printf "¿Seguro? [s/N] "
    read -r answer || true
    case "$answer" in
        s|S|si|sí|y|Y|yes) ;;
        *) echo "Cancelado, no se hizo ningún cambio."; exit 0 ;;
    esac
fi

stow -D .

if [ -n "$LATEST" ]; then
    cp -a "$LATEST." "$HOME/"
    echo "Respaldo restaurado desde: $LATEST (el respaldo se conserva)."
else
    echo "No había respaldo que restaurar."
fi

echo "Listo. Los paquetes y servicios instalados no se tocaron."
