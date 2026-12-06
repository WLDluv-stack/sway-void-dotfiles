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
| `.local/share/backgrounds/` | Fondo de pantalla (winged-girl-rice-fields, también en el repo de wallpapers) |
| `install.sh` | Instalador: paquetes + stow + servicios |
| `uninstall.sh` | Desinstalador: quita los enlaces y restaura el respaldo más reciente |
| `update-packages.sh` | Actualiza los pins de `packages.txt` con las versiones actuales de Void |
| `.stow-local-ignore` | Evita que stow enlace los archivos del repo (README, scripts, listas, assets) a `$HOME` |
| `packages.txt` | 100 paquetes con versión fijada (xbps) |
| `services.txt` | 18 servicios runit |

## Requisitos

- **Void Linux** (x86_64). El instalador lo verifica y se detiene si lo corres desde otra distro.
- **git**, para clonar el repo.
- **sudo**, para instalar los paquetes y activar los servicios.
- Conexión a internet (xbps, Oh My Zsh y el clima de Waybar).

El resto (stow, curl, Oh My Zsh, Powerlevel10k y los plugins) lo instala el propio instalador.

## Instalación

```bash
git clone https://github.com/WLDluv-stack/sway-void-dotfiles.git ~/sway-void-dotfiles
cd ~/sway-void-dotfiles
bash install.sh
```

El instalador actualiza el sistema, instala los 100 paquetes de `packages.txt`, enlaza los dotfiles a `$HOME` con `stow` y activa los servicios de `services.txt` (NetworkManager, sddm, bluetoothd, sshd, tlp…).

Solo funciona en **Void Linux**: si lo corres desde otra distro, se detiene antes de hacer ningún cambio. Y si ya tienes configuraciones en `$HOME`, primero las mueve a un respaldo con fecha y hora en `~/.local/share/dotfiles-backup/` y luego enlaza las del repo, así no se pierde nada. Lo que ya está enlazado por `stow` no se toca, y correr el instalador dos veces no crea respaldos vacíos.

## Modo de prueba

```bash
bash install.sh --dry-run
```

Muestra qué respaldaría, qué paquetes instalaría, qué servicios activaría, qué enlaces viejos quitaría y si se reconstruiría la caché de fuentes, sin hacer ningún cambio.

## Desinstalación

```bash
bash uninstall.sh
```

Quita los enlaces de `stow` y restaura el respaldo más reciente de `~/.local/share/dotfiles-backup/` (el respaldo se conserva). Pide confirmación; usa `bash uninstall.sh --si` para saltarla. No desinstala paquetes ni desactiva servicios.

## Después de instalar

El instalador ya instala **Oh My Zsh**, el tema **Powerlevel10k** y los plugins (`zsh-autosuggestions`, `zsh-syntax-highlighting`, `zsh-history-substring-search`); si ya están, los salta. Solo falta correr `p10k configure` una vez para generar tu `~/.p10k.zsh`.

## Atajos de teclado

`$mod` es la tecla Super.

| Atajo | Acción |
|---|---|
| Super+Return | Terminal (kitty) |
| Super+Shift+q | Cerrar ventana |
| Super+d | Lanzador (fuzzel) |
| Super+Shift+c | Recargar Sway |
| Super+Shift+e | Salir de Sway (pide confirmación) |
| Super+h/j/k/l o flechas | Enfocar ventana |
| Super+Shift+h/j/k/l o flechas | Mover ventana |
| Super+1…0 | Ir al espacio de trabajo 1–10 |
| Super+Shift+1…0 | Mover ventana al espacio 1–10 |
| Super+b | División horizontal |
| Super+v | División vertical |
| Super+s | Diseño apilado |
| Super+w | Diseño de pestañas |
| Super+e | Alternar división |
| Super+f | Pantalla completa |
| Super+Shift+espacio | Ventana flotante |
| Super+espacio | Alternar foco |
| Super+a | Enfocar ventana padre |
| Super+Shift+- | Enviar a scratchpad |
| Super+- | Mostrar scratchpad |
| Super+r | Modo redimensionar (h/j/k/l o flechas, Enter o Esc para salir) |
| Teclas de volumen | Volumen ±5%, silencio y silencio de micrófono |
| Teclas multimedia | Reproducir/pausar, anterior, siguiente, parar |
| Teclas de brillo | Brillo ±5% |
| Impr Pant | Captura de pantalla completa |
| Super+Shift+v | Pegar desde el historial del portapapeles |

## Notas

- Las rutas usan `$HOME`, no un usuario fijo: los dotfiles funcionan en cualquier máquina sin editar nada.
- Respaldo: tus configuraciones previas se guardan en `~/.local/share/dotfiles-backup/<fecha-hora>/`; para restaurarlas, mueve sus archivos de vuelta a tu `$HOME`.
- El clima de Waybar se detecta por IP con [wttr.in](https://wttr.in), sin clave API y sin ciudad fija.
- El fondo de pantalla del repo (`winged-girl-rice-fields`) también está en el [repo de wallpapers](https://github.com/WLDluv-stack/wallpapers).
- El `.bashrc` es la plantilla clásica de Debian: funciona en Void tal cual.

## Licencia

GPL-3.0. Ver [LICENSE](LICENSE).
