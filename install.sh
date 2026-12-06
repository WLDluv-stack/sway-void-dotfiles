#!/bin/sh
set -e
cd "$(dirname "$0")"

# Este instalador es solo para Void Linux (usa xbps y servicios runit).
# Si se corre desde otra distro, se detiene antes de tocar nada.
if [ -f /etc/os-release ]; then
    . /etc/os-release
fi
if [ "${ID:-}" != "void" ] || ! command -v xbps-install >/dev/null 2>&1; then
    echo "Error: este instalador es solo para Void Linux." >&2
    echo "No se hizo ningún cambio." >&2
    exit 1
fi

# Respaldo de las configuraciones que ya existen en $HOME antes de
# sobreescribirlas con stow. Cada ejecución usa una carpeta con fecha y hora,
# así un respaldo nunca pisa a otro. Lo que ya está enlazado por stow no se
# toca: solo se respaldan los archivos reales que estorbarían.
BACKUP_DIR="$HOME/.local/share/dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
BACKED_UP=0
LIST="$(mktemp)"
find . -type f ! -path './.git/*' | sort > "$LIST"
while IFS= read -r f; do
    rel="${f#./}"
    target="$HOME/$rel"
    if [ -e "$target" ] || [ -L "$target" ]; then
        if [ -L "$target" ] && [ "$(readlink -f "$target")" = "$(pwd)/$rel" ]; then
            continue
        fi
        mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
        mv "$target" "$BACKUP_DIR/$rel"
        echo "Respaldo: $rel -> $BACKUP_DIR/$rel"
        BACKED_UP=$((BACKED_UP + 1))
    fi
done < "$LIST"
rm -f "$LIST"

if [ "$BACKED_UP" -gt 0 ]; then
    echo "Respaldo creado en: $BACKUP_DIR ($BACKED_UP archivos)"
else
    echo "No había configuraciones previas que respaldar."
fi

sudo xbps-install -Syu
sudo xbps-install -y stow $(cat packages.txt)

stow .

while read -r svc; do
  [ -e "/etc/sv/$svc" ] && sudo ln -sf "/etc/sv/$svc" /var/service/
done < services.txt

if [ "$BACKED_UP" -gt 0 ]; then
    echo "Listo. Tus configuraciones anteriores están en $BACKUP_DIR; para restaurarlas, mueve sus archivos de vuelta a tu \$HOME."
else
    echo "Listo."
fi
