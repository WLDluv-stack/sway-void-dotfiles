#!/bin/sh
set -e
cd "$(dirname "$0")"

# Opciones: --dry-run (modo de prueba), --todo (apps + tema) y
# --solo-tema (solo los dotfiles, sin paquetes ni servicios). Si no se
# elige modo, el instalador pregunta.
MODE=""
DRY_RUN=0
for arg in "$@"; do
    case "$arg" in
        --dry-run) DRY_RUN=1 ;;
        --solo-tema) MODE=tema ;;
        --todo) MODE=todo ;;
        *) echo "Opción desconocida: $arg" >&2; exit 1 ;;
    esac
done
if [ "$DRY_RUN" -eq 1 ]; then
    echo "Modo de prueba: no se hará ningún cambio."
fi

# Este instalador funciona en Void Linux (xbps y servicios runit) y en
# Fedora (dnf y servicios systemd). Si se corre desde otra distro, se
# detiene antes de tocar nada.
if [ -f /etc/os-release ]; then
    . /etc/os-release
fi
PM=""
if [ "${ID:-}" = "void" ] && command -v xbps-install >/dev/null 2>&1; then
    PM=xbps
elif [ "${ID:-}" = "fedora" ] && command -v dnf >/dev/null 2>&1; then
    PM=dnf
fi
if [ -z "$PM" ]; then
    echo "Error: este instalador solo funciona en Void Linux y Fedora." >&2
    echo "No se hizo ningún cambio." >&2
    exit 1
fi
if [ "$PM" = "xbps" ]; then
    PKGS_FILE=packages.txt
else
    PKGS_FILE=packages-fedora.txt
fi

# Si no se pasó --todo ni --solo-tema, se pregunta. Sin respuesta (o si
# no hay entrada), se instala todo, como antes.
if [ -z "$MODE" ]; then
    echo "¿Qué quieres instalar?"
    echo "  1) Todo: apps (paquetes) + tema"
    echo "  2) Solo el tema del repo (dotfiles, sin paquetes ni servicios)"
    printf "Elige 1 o 2 [1]: "
    read -r answer || answer=""
    case "$answer" in
        2) MODE=tema ;;
        *) MODE=todo ;;
    esac
fi

# Respaldo de las configuraciones que ya existen en $HOME antes de
# sobreescribirlas con stow. Cada ejecución usa una carpeta con fecha y hora,
# así un respaldo nunca pisa a otro. Lo que ya está enlazado por stow no se
# toca: solo se respaldan los archivos reales que estorbarían.
BACKUP_DIR="$HOME/.local/share/dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
BACKED_UP=0
LIST="$(mktemp)"
# Los archivos del repo que no son dotfiles (README, scripts, listas,
# assets) ya no se enlazan a $HOME (ver .stow-local-ignore), así que
# tampoco se respaldan.
find . -type f ! -path './.git/*' \
    ! -name 'README.md' ! -name 'LICENSE' \
    ! -name 'install.sh' ! -name 'uninstall.sh' ! -name 'update-packages.sh' \
    ! -name 'packages.txt' ! -name 'packages-fedora.txt' \
    ! -name 'services.txt' ! -name 'services-fedora.txt' \
    ! -name '.gitignore' ! -name '.stow-local-ignore' \
    ! -path './assets/*' | sort > "$LIST"
while IFS= read -r f; do
    rel="${f#./}"
    target="$HOME/$rel"
    if [ -e "$target" ] || [ -L "$target" ]; then
        if [ -L "$target" ] && [ "$(readlink -f "$target")" = "$(pwd)/$rel" ]; then
            continue
        fi
        if [ "$DRY_RUN" -eq 1 ]; then
            echo "Respaldo: $rel"
        else
            mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
            mv "$target" "$BACKUP_DIR/$rel"
            echo "Respaldo: $rel -> $BACKUP_DIR/$rel"
        fi
        BACKED_UP=$((BACKED_UP + 1))
    fi
done < "$LIST"
rm -f "$LIST"

if [ "$BACKED_UP" -gt 0 ]; then
    if [ "$DRY_RUN" -eq 1 ]; then
        echo "Se respaldarían $BACKED_UP archivos en: $BACKUP_DIR"
    else
        echo "Respaldo creado en: $BACKUP_DIR ($BACKED_UP archivos)"
    fi
else
    echo "No había configuraciones previas que respaldar."
fi

if [ "$DRY_RUN" -eq 1 ]; then
    if [ "$MODE" = "todo" ]; then
        PKGS=$(grep -cve '^\s*$' "$PKGS_FILE" || true)
        if [ "$PM" = "xbps" ]; then
            echo "Se actualizaría el sistema y se instalarían $PKGS paquetes con xbps (más stow)."
        else
            echo "Se actualizaría el sistema y se instalarían $PKGS paquetes con dnf (más stow)."
            echo "Se activaría RPM Fusion (free y nonfree) para steam."
        fi
    else
        echo "Solo se instalaría el tema: se enlazarían los dotfiles, sin paquetes ni servicios."
    fi
    if [ -d "$HOME/.oh-my-zsh" ]; then
        echo "Oh My Zsh ya está instalado: no se reinstalaría."
    else
        echo "Se instalaría Oh My Zsh, el tema Powerlevel10k y los plugins: zsh-autosuggestions, zsh-syntax-highlighting, zsh-history-substring-search."
    fi
    echo "Se enlazarían los dotfiles a \$HOME con stow."
    echo "Se reconstruiría la caché de fuentes."
    for f in README.md LICENSE install.sh uninstall.sh update-packages.sh packages.txt packages-fedora.txt services.txt services-fedora.txt .gitignore .stow-local-ignore assets; do
        target="$HOME/$f"
        if [ -L "$target" ] && [ "$(readlink -f "$target")" = "$(pwd)/$f" ]; then
            echo "Se quitaría el enlace viejo: $f"
        fi
    done
    if [ "$MODE" = "todo" ]; then
        if [ "$PM" = "xbps" ]; then
            while read -r svc; do
                if [ -e "/etc/sv/$svc" ]; then
                    echo "Se activaría el servicio: $svc"
                else
                    echo "Servicio no disponible en el sistema: $svc"
                fi
            done < services.txt
        else
            while read -r unit; do
                echo "Se activaría el servicio (systemd): $unit"
            done < services-fedora.txt
        fi
    else
        echo "No se activaría ningún servicio."
    fi
    echo "Fin del modo de prueba."
    exit 0
fi

if [ "$MODE" = "todo" ]; then
    if [ "$PM" = "xbps" ]; then
        sudo xbps-install -Syu
        sudo xbps-install -y stow $(cat packages.txt)
    else
        # RPM Fusion (free y nonfree): hace falta para steam, que no está en
        # los repos oficiales de Fedora. Si ya está activado, dnf no hace nada.
        FEDORA_VER="$(rpm -E %fedora)"
        sudo dnf install -y \
            "https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$FEDORA_VER.noarch.rpm" \
            "https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$FEDORA_VER.noarch.rpm"
        sudo dnf upgrade -y
        sudo dnf install -y stow $(cat packages-fedora.txt)
    fi
fi

# Oh My Zsh, tema Powerlevel10k y plugins (se saltan si ya están instalados).
# KEEP_ZSHRC=yes evita que el instalador de Oh My Zsh toque tu .zshrc:
# el respaldo de arriba ya se encarga de él.
if [ ! -d "$HOME/.oh-my-zsh" ]; then
    echo "Instalando Oh My Zsh..."
    KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
if [ ! -d "$ZSH_CUSTOM/themes/powerlevel10k" ]; then
    echo "Instalando Powerlevel10k..."
    git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$ZSH_CUSTOM/themes/powerlevel10k"
fi
for plugin in zsh-autosuggestions zsh-syntax-highlighting zsh-history-substring-search; do
    if [ ! -d "$ZSH_CUSTOM/plugins/$plugin" ]; then
        echo "Instalando plugin: $plugin"
        git clone "https://github.com/zsh-users/$plugin" "$ZSH_CUSTOM/plugins/$plugin"
    fi
done

stow .

# Reconstruye la caché de fuentes para que JetBrainsMono se vea desde el
# primer inicio (las fuentes se enlazan con stow, pero fontconfig no las
# ve hasta que se reconstruye la caché).
if command -v fc-cache >/dev/null 2>&1; then
    fc-cache -f "$HOME/.local/share/fonts" >/dev/null 2>&1 || true
fi

# Limpieza: los archivos del repo que ya no se enlazan (ver
# .stow-local-ignore) pueden haber quedado como enlaces viejos de una
# instalación anterior. Se quitan solo si apuntan a este repo.
for f in README.md LICENSE install.sh uninstall.sh update-packages.sh packages.txt packages-fedora.txt services.txt services-fedora.txt .gitignore .stow-local-ignore assets; do
    target="$HOME/$f"
    if [ -L "$target" ] && [ "$(readlink -f "$target")" = "$(pwd)/$f" ]; then
        rm "$target"
        echo "Limpieza: se quitó el enlace viejo $f"
    fi
done

if [ "$MODE" = "todo" ]; then
    if [ "$PM" = "xbps" ]; then
        while read -r svc; do
          [ -e "/etc/sv/$svc" ] && sudo ln -sf "/etc/sv/$svc" /var/service/
        done < services.txt
    else
        # En Fedora los servicios son unidades de systemd. Se activan (sin
        # iniciarlos todavía: arrancan al reiniciar). Los servicios de runit
        # sin equivalente (agetty, dbus, udevd, elogind) ya los gestiona
        # systemd por su cuenta.
        while read -r unit; do
            sudo systemctl enable "$unit" || echo "Aviso: no se pudo activar $unit"
        done < services-fedora.txt
    fi
fi

if [ "$BACKED_UP" -gt 0 ]; then
    echo "Listo. Tus configuraciones anteriores están en $BACKUP_DIR; para restaurarlas, mueve sus archivos de vuelta a tu \$HOME."
else
    echo "Listo."
fi
if [ "$MODE" = "tema" ]; then
    echo "Solo se instaló el tema (sin paquetes ni servicios)."
fi
