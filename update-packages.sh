#!/bin/sh
# Actualiza packages.txt con las versiones actuales de Void Linux.
# Lee las plantillas de void-linux/void-packages y reescribe cada pin
# como nombre-version_revision. Los paquetes que no se pueden resolver
# se quedan como están y se avisan al final.
# Uso: bash update-packages.sh [--dry-run]
set -e
cd "$(dirname "$0")"

DRY_RUN=0
if [ "$1" = "--dry-run" ]; then
    DRY_RUN=1
    echo "Modo de prueba: packages.txt no se modificará."
fi

# Paquete binario -> directorio de la plantilla cuando difieren.
src_for() {
    case "$1" in
        libdrm-32bit) echo libdrm ;;
        libgcc-32bit|libstdc++-32bit) echo gcc ;;
        libglvnd-32bit) echo libglvnd ;;
        vulkan-loader-32bit) echo vulkan-loader ;;
        mesa-dri|mesa-vulkan-intel|mesa-vulkan-radeon) echo mesa ;;
        mesa-dri-32bit|mesa-vulkan-intel-32bit|mesa-vulkan-radeon-32bit) echo mesa ;;
        grub-i386-efi|grub-x86_64-efi) echo grub ;;
        nerd-fonts-ttf) echo nerd-fonts ;;
        alsa-pipewire) echo pipewire ;;
        cmus-pulseaudio) echo cmus ;;
        void-docs-browse) echo void-docs ;;
        *) echo "$1" ;;
    esac
}

TMP="$(mktemp)"
CHANGED=0
UNCHANGED=0
FAILED=""
while IFS= read -r line; do
    [ -z "$line" ] && continue
    name="${line%-*}"
    src="$(src_for "$name")"
    lower="$(printf '%s' "$src" | tr 'A-Z' 'a-z')"
    new=""
    if [ "$lower" = "$src" ]; then
        candidates="$src"
    else
        candidates="$src $lower"
    fi
    for cand in $candidates; do
        tpl="$(curl -fsSL --max-time 20 "https://raw.githubusercontent.com/void-linux/void-packages/master/srcpkgs/$cand/template" 2>/dev/null || true)"
        [ -z "$tpl" ] && continue
        ver="$(printf '%s' "$tpl" | grep -m1 '^version=' | cut -d= -f2- | tr -d '"' | tr -d ' ')"
        rev="$(printf '%s' "$tpl" | grep -m1 '^revision=' | cut -d= -f2- | tr -d '"' | tr -d ' ')"
        case "$ver" in
            [0-9]*)
                case "$rev" in
                    ''|*[!0-9]*) rev=1 ;;
                esac
                new="${name}-${ver}_${rev}"
                break
                ;;
        esac
    done
    if [ -z "$new" ]; then
        printf '%s\n' "$line" >> "$TMP"
        FAILED="$FAILED $name"
        echo "SIN RESOLVER: $line (se queda como está)"
    elif [ "$new" = "$line" ]; then
        printf '%s\n' "$line" >> "$TMP"
        UNCHANGED=$((UNCHANGED + 1))
    else
        printf '%s\n' "$new" >> "$TMP"
        CHANGED=$((CHANGED + 1))
        echo "ACTUALIZADO: $line -> $new"
    fi
done < packages.txt

if [ "$DRY_RUN" -eq 1 ]; then
    rm -f "$TMP"
else
    mv "$TMP" packages.txt
fi

echo "Resumen: $CHANGED actualizados, $UNCHANGED sin cambios."
if [ -n "$FAILED" ]; then
    echo "Sin resolver:$FAILED"
fi
