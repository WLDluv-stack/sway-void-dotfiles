![Sway Void dotfiles](assets/welcome-card.png)

# Sway Void dotfiles

![Void Linux](https://img.shields.io/badge/Void_Linux-478061?style=for-the-badge&logo=voidlinux&logoColor=white)
![Sway](https://img.shields.io/badge/Sway-1e1e2e?style=for-the-badge&logo=wayland&logoColor=white)
![Waybar](https://img.shields.io/badge/Waybar-cba6f7?style=for-the-badge&logoColor=11111b)
![zsh](https://img.shields.io/badge/zsh-89b4fa?style=for-the-badge&logo=gnubash&logoColor=11111b)
![License: GPL-3.0](https://img.shields.io/badge/License-GPL--3.0-a6e3a1?style=for-the-badge)

Mis dotfiles de **Void Linux**: Sway + Waybar + fuzzel + kitty + zsh, con instalador por GNU Stow.

## Capturas

![fastfetch en kitty](assets/screenshot-fastfetch.jpg)

![Escritorio Sway](assets/screenshot-desktop.jpg)

## Qué hay dentro

| Archivo | Qué es |
|---|---|
| `.bashrc` | Bash con prompt a color e historial |
| `.zshrc` | zsh con Oh My Zsh + Powerlevel10k |
| `.profile` | PATH de `~/bin` y `~/.local/bin` |
| `.config/sway/` | Sway, colores Catppuccin Mocha, atajos estilo vim, cursor Niko |
| `.config/waybar/` | Waybar: clima según tu ubicación, visualizador cava, media, batería, red, capturas |
| `.config/fuzzel/` | Lanzador con tema Catppuccin y bordes redondeados |
| `.config/cava/` | Config del visualizador para Waybar |
| `.icons/Niko/` | Tema de cursor animado (de minimoonbun) |
| `.local/share/fonts/` | JetBrainsMono Nerd Font |
| `install.sh` | Instalador: paquetes + stow + servicios |
| `packages.txt` | 100 paquetes con versión fijada (xbps) |
| `services.txt` | 18 servicios runit |

## Instalación

```bash
git clone https://github.com/WLDluv-stack/sway-void-dotfiles.git ~/sway-void-dotfiles
cd ~/sway-void-dotfiles
bash install.sh
```

El instalador actualiza el sistema, instala los 100 paquetes de `packages.txt`, enlaza los dotfiles a `$HOME` con `stow` y activa los servicios de `services.txt` (NetworkManager, sddm, bluetoothd, sshd, tlp…).

Solo funciona en **Void Linux**: si lo corres desde otra distro, se detiene antes de hacer ningún cambio. Y si ya tienes configuraciones en `$HOME`, primero las mueve a un respaldo con fecha y hora en `~/.local/share/dotfiles-backup/` y luego enlaza las del repo, así no se pierde nada. Lo que ya está enlazado por `stow` no se toca, y correr el instalador dos veces no crea respaldos vacíos.

## Antes de instalar

Oh My Zsh, Powerlevel10k y sus plugins **no** vienen en el repo, se instalan aparte:

```bash
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k
git clone https://github.com/zsh-users/zsh-autosuggestions ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions
git clone https://github.com/zsh-users/zsh-syntax-highlighting.git ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting
git clone https://github.com/zsh-users/zsh-history-substring-search ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-history-substring-search
```

Después corre `p10k configure` para generar tu `~/.p10k.zsh`.

## Notas

- Las rutas usan `$HOME`, no un usuario fijo: los dotfiles funcionan en cualquier máquina sin editar nada.
- Respaldo: tus configuraciones previas se guardan en `~/.local/share/dotfiles-backup/<fecha-hora>/`; para restaurarlas, mueve sus archivos de vuelta a tu `$HOME`.
- El clima de Waybar se detecta por IP con [wttr.in](https://wttr.in), sin clave API y sin ciudad fija.
- El `.bashrc` es la plantilla clásica de Debian: funciona en Void tal cual.

## Licencia

GPL-3.0. Ver [LICENSE](LICENSE).
