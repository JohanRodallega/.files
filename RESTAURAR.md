# Restaurar el escritorio desde cero

Guía para dejar el equipo como estaba si el sistema se corrompe y no se puede rescatar nada del disco del sistema. Se apoya en dos copias independientes:

| Copia | Qué tiene |
|---|---|
| **Este repo** (GitHub) | Configuración del escritorio, listas de paquetes (`paquetes/`), `install.sh`, perfil de ventiladores (`sistema/nbfc/`) |
| **Disco de respaldo** (partición ext4 del disco SATA, carpeta `Respaldo/`) | `actual/`: tu carpeta personal (`~/.config` completo, `~/.ssh`, `~/.gnupg`, KWallet, keyrings, Proyectos, Obsidian, Imágenes con los wallpapers, Documentos…). `sistema/`: paquetes, servicios y `fstab` del último respaldo. Ver [Respaldo](README.md#respaldo) |

Si el disco de respaldo también se perdió, ve al [caso B](#caso-b-sin-el-disco-de-respaldo).

## Caso A: con el disco de respaldo

### 1. Reinstalar CachyOS

- Instala **solo en el NVMe** (`nvme0n1`). **No toques el disco SATA** (`sda`): tiene el respaldo y la biblioteca de Steam. En el particionado manual, deja sus particiones sin formatear y sin punto de montaje.
- **Mismo usuario** (`sebastian`): las CSS de waybar, swayosd y wlogout llevan la ruta `/home/sebastian/...` escrita.
- **Misma contraseña** que antes: KWallet se abre con la contraseña de inicio de sesión, y ahí están las claves de Chrome y Brave. Con otra contraseña, el monedero restaurado no se abre solo.
- Al terminar, reinicia, pero **no entres todavía a la sesión gráfica**.

### 2. Restaurar tu carpeta personal

En la pantalla de inicio de sesión, pulsa `Ctrl+Alt+F3` y entra en la TTY con tu usuario. Así ni Plasma ni Hyprland reescriben su config mientras copias.

```bash
# Localizar la partición de respaldo: ext4 de ~390 GB en sda
lsblk -f
# Montarla (pide la contraseña). Queda en /run/media/sebastian/<UUID>, la misma ruta que antes
udisksctl mount -b /dev/disk/by-uuid/<UUID>

R=/run/media/sebastian/<UUID>/Respaldo
cat "$R/ultimo-respaldo"          # fecha de la copia que vas a restaurar

# Primero ver qué haría, después copiar de verdad
rsync -aHAX --dry-run --itemize-changes "$R/actual/" ~/ | less
rsync -aHAX "$R/actual/" ~/
```

Esto devuelve `~/Dotfiles` (con su `.git`), los enlaces de Stow de `~/.config`, las claves SSH, KWallet, las web apps de Brave, `~/.config/weather/location`, `~/.config/respaldo/destino` y los wallpapers.

> Si rsync avisa de que no puede reemplazar alguna carpeta de `~/.config` por un enlace (porque la instalación nueva ya la creó), no pasa nada: `install.sh` la aparta y crea el enlace en el paso 5.

### 3. Traer lo último del repo

El respaldo es diario, así que puede ir un día por detrás de GitHub:

```bash
cd ~/Dotfiles && git pull
```

### 4. Montar el disco de respaldo al arrancar

Copia a `/etc/fstab` la línea del disco que guardó el respaldo:

```bash
grep '<UUID>' "$R/sistema/fstab" | sudo tee -a /etc/fstab
sudo systemctl daemon-reload
```

Sin esto, el respaldo diario se detiene con el aviso «Destino no disponible».

### 5. Ejecutar el instalador

```bash
cd ~/Dotfiles && ./install.sh
```

Responde `s` a las dos preguntas. Esto:

1. Instala los paquetes de `paquetes/pacman.txt` y `paquetes/aur.txt` (con paru o yay).
2. Activa los servicios (docker, bluetooth, ufw, nbfc, nvidia-powerd), te añade al grupo `docker` e instala el perfil de ventiladores.
3. Crea los enlaces con Stow; lo que estorbe lo mueve a `~/.config-backup/<fecha>-install/`.
4. Activa `arch-update.timer` y `respaldo.timer`.
5. Genera la paleta de pywal (la caché no se respalda) y el esquema de color de KDE.

### 6. Ajustes a mano

- **Avatar de hyprlock**: `cp "$(xdg-user-dir PICTURES)/avatar.PNG" ~/.face` (`~/.face` no entra en el respaldo).
- **Servicios de NVIDIA**: deben estar desactivados; Hyprland suspende con `UseKernelSuspendNotifiers=1` y no los necesita.
  ```bash
  systemctl is-enabled nvidia-suspend nvidia-resume   # debe decir "disabled" dos veces
  sudo systemctl disable nvidia-suspend nvidia-resume # solo si alguno sale "enabled"
  ```
- **Paquetes que faltan en las listas del repo**: compara con lo que tenías instalado según el respaldo.
  ```bash
  comm -13 <(sort ~/Dotfiles/paquetes/pacman.txt) <(sort "$R/sistema/pacman.txt")
  comm -13 <(sort ~/Dotfiles/paquetes/aur.txt) <(sort "$R/sistema/aur.txt")
  ```
  Instala los que quieras recuperar y añádelos a la lista con `paquetes/actualizar.sh`.
- **Otros servicios**: `$R/sistema/servicios.txt` y `servicios-usuario.txt` tienen los que estaban activados; compara con `systemctl list-unit-files --state=enabled`.
- **Shell de inicio**: debe ser fish (`getent passwd "$USER"`). Si no, `chsh -s /usr/bin/fish`.

### 7. Comprobar y entrar

```bash
Hyprland --verify-config -c ~/.config/hypr/hyprland.lua   # debe decir "config ok"
```

Reinicia (también aplica el grupo `docker`), elige **Hyprland** en la pantalla de inicio de sesión y revisa:

- [ ] Monitores: laptop a la izquierda, HDMI a la derecha; escritorios 1-3 en el HDMI y 4-6 en el laptop.
- [ ] Wallpaper: al principio sale el primero de la carpeta; elige el tuyo con `Super + W` (también repinta los colores).
- [ ] Waybar, notificaciones (`Super + N`), lanzador (`Super + D`) y bloqueo (`Super + Esc`) con los colores del wallpaper.
- [ ] Brave y Chrome abren con las sesiones iniciadas (KWallet). Si Brave las cerró todas, revisa la clave `Brave Safe Storage` en KWallet.
- [ ] Steam: añade la biblioteca del disco SATA en *Ajustes → Almacenamiento*.
- [ ] Respaldo: `systemctl --user list-timers respaldo.timer` muestra la próxima ejecución.
- [ ] La sesión de KDE Plasma también entra bien (es la de respaldo).

> El primer respaldo después de reinstalar refleja el sistema nuevo: lo que falte en tu carpeta personal pasa de `actual/` a `borrados/<fecha>/`, donde se guarda 30 días. Si notas que algo no se restauró, recupéralo de ahí dentro de ese plazo.

## Caso B: sin el disco de respaldo

Solo se recupera lo que está en GitHub (la configuración del escritorio, no tus datos personales).

1. Reinstala CachyOS con el mismo usuario.
2. Clona e instala:
   ```bash
   git clone https://github.com/JohanRodallega/.files.git ~/Dotfiles
   cd ~/Dotfiles && ./install.sh
   ```
3. Pon al menos un wallpaper en `$(xdg-user-dir PICTURES)/wallpapers` **antes** de `install.sh`, o después ejecuta `wal -i <imagen> -n -e -q`. Sin la paleta, waybar, rofi y hyprlock no cargan los colores.
4. Crea los archivos locales que no están en el repo:
   - `~/.config/weather/location`: tu ciudad para el clima de waybar.
   - `~/.face`: tu avatar para hyprlock.
   - Respaldo en un disco nuevo: ver [Respaldo](README.md#respaldo).
5. Sigue con los pasos [6](#6-ajustes-a-mano) y [7](#7-comprobar-y-entrar) del caso A.

Las claves SSH, KWallet y lo que no esté en GitHub (proyectos, Obsidian, documentos) se pierden en este caso. Para evitarlo, guarda de vez en cuando una copia de `Respaldo/actual/` fuera del portátil (un disco USB, o la nube cifrada, porque incluye claves).
