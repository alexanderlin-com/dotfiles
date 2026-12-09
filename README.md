# dotfiles

Personal configuration for a Fedora 44 desktop running Hyprland, managed with [GNU Stow](https://www.gnu.org/software/stow/).

This repository holds the real files. Stow places symlinks in `$HOME` that point back into the repo, so editing a file through either path edits the same file. There is nothing to copy and nothing to keep in sync.

> Keep this repository private until every file has been reviewed for secrets. See [Secrets and hygiene](#secrets-and-hygiene).

## Contents

- [dotfiles](#dotfiles)
  - [Contents](#contents)
  - [Layout](#layout)
  - [The machine](#the-machine)
  - [How the symlinks work](#how-the-symlinks-work)
    - [Why `-t ~` is required](#why--t--is-required)
    - [Deleting a link safely](#deleting-a-link-safely)
  - [Symlink cheat sheet](#symlink-cheat-sheet)
  - [Adding a new app](#adding-a-new-app)
    - [Adopting a config that already exists](#adopting-a-config-that-already-exists)
    - [Renaming a package or moving the repo](#renaming-a-package-or-moving-the-repo)
    - [What not to link](#what-not-to-link)
  - [Hyprland config layout](#hyprland-config-layout)
  - [Session start and login](#session-start-and-login)
  - [System files (not symlinked)](#system-files-not-symlinked)
    - [The Noct SDDM theme](#the-noct-sddm-theme)
  - [Fresh machine setup](#fresh-machine-setup)
  - [Secrets and hygiene](#secrets-and-hygiene)
  - [Troubleshooting](#troubleshooting)
  - [Roadmap](#roadmap)

## Layout

The repository is expected at `~/Projects/dotfiles`. Adjust the paths below if it lives elsewhere.

```
dotfiles/
├── hypr/
│   └── .config/hypr/            ->  ~/.config/hypr
│       ├── hyprland.lua             entry point, loads the modules below
│       ├── animations.lua
│       ├── appearance.lua
│       ├── autostart.lua
│       ├── colors.lua
│       ├── env.lua
│       ├── input.lua
│       ├── keybinds.lua
│       ├── monitors.lua             machine specific
│       ├── programs.lua
│       ├── rules.lua
│       ├── scripts/wallpaper.sh     wallpaper picker for ~/Wallpapers
│       ├── hyprlock.conf
│       └── hypridle.conf
├── cava/
│   └── .config/cava/            ->  ~/.config/cava
│       └── config
├── fuzzel/
│   └── .config/fuzzel/          ->  ~/.config/fuzzel
│       └── fuzzel.ini
├── kitty/
│   └── .config/kitty/           ->  ~/.config/kitty
│       └── kitty.conf
├── mako/
│   └── .config/mako/            ->  ~/.config/mako
│       └── config
├── mpd/
│   └── .config/mpd/             ->  ~/.config/mpd
│       └── mpd.conf
├── rmpc/
│   └── .config/rmpc/            ->  ~/.config/rmpc
│       ├── config.ron
│       └── themes/noct.ron
├── waybar/
│   └── .config/waybar/          ->  ~/.config/waybar
│       ├── config.jsonc
│       ├── style.css
│       └── power-menu.sh            fuzzel menu behind the bar's power button
├── wireplumber/
│   └── .config/wireplumber/     ->  ~/.config/wireplumber
│       └── wireplumber.conf.d/
│           └── 51-sound-blaster-play3-volume.conf
├── system/                      NOT stowed, deployed by copy (see System files)
│   └── sddm/                        login screen theme and its config
└── README.md
```

| Package  | Links to          | Contents                                          |
| -------- | ----------------- | ------------------------------------------------- |
| `hypr`   | `~/.config/hypr`  | Hyprland Lua config split into modules, plus hyprpaper, hyprlock and hypridle |
| `cava`   | `~/.config/cava` | Audio visualizer, Noct gradient                   |
| `fuzzel` | `~/.config/fuzzel`| App launcher, themed in Noct                      |
| `kitty`  | `~/.config/kitty` | Terminal config                                   |
| `mako`   | `~/.config/mako`  | Notification daemon, themed in Noct               |
| `mpd`    | `~/.config/mpd`   | Music Player Daemon, plays `~/Music` through PipeWire |
| `rmpc`   | `~/.config/rmpc`  | Terminal MPD client, themed in Noct               |
| `waybar` | `~/.config/waybar`| Status bar config, stylesheet and power menu      |
| `wireplumber` | `~/.config/wireplumber` | Audio rule for the USB sound card volume curve |
| `system` | not linked        | Root-owned files, deployed with `sudo` and `cp`   |

## The machine

A desktop PC. Several choices in this repo only make sense with the hardware in mind, so here it is.

| Part | Details | Why it matters here |
| ---- | ------- | ------------------- |
| OS | Fedora Linux 44 Workstation | Package names and paths in this README are Fedora's |
| CPU / RAM | AMD Ryzen 9 5900X, 32 GB | |
| Board | ASUS ROG Strix B550-F Gaming WiFi II | |
| GPU | NVIDIA GeForce RTX 3070 (proprietary driver) | `env.lua` sets the NVIDIA Wayland variables |
| Monitors | HP P231 (left, 1080p), Samsung LS34H55xG ultrawide (middle, primary, 3440x1440 at 120 Hz), ViewSonic VA2259 (right, 1080p) | `monitors.lua` matches screens by name, not port, so moving a cable does not break the layout. The tops are aligned at y = 0 and the ultrawide extends below. Workspace 1 lives on the middle screen, 9 and 10 on the sides |
| Audio | Creative Sound Blaster Play! 3 (USB) | Its hardware volume only spans 44 dB, which left the bottom of the slider silent. The `wireplumber` package fixes the curve |
| Webcam | Creative Live! Cam Sync 1080p V2 | |
| Keyboard | Realforce R3S | Its firmware handles its own remapping, so nothing here configures it. Print Screen is remapped to play/pause, which is why screenshots use `SUPER+SHIFT+S` |
| Mouse | Razer DeathAdder V3 (wired), stock settings | |

On a different machine, `monitors.lua`, `env.lua` (if the GPU is not NVIDIA) and the `wireplumber` package are the files to review first.

## How the symlinks work

A symlink is a small file that points at another path. Opening the link opens the target. Deleting the link does not delete the target.

Stow automates this:

1. Every top-level folder in the repo is a **package**.
2. The contents of a package are mirrored relative to a **target directory**, which here is `$HOME`.
3. `kitty/.config/kitty/kitty.conf` therefore appears at `~/.config/kitty/kitty.conf`.
4. When the destination folder does not exist yet, Stow links the whole folder instead of each file:

   ```
   ~/.config/kitty  ->  ../Projects/dotfiles/kitty/.config/kitty
   ```

   Files created later inside that folder land in the repo automatically.

Two rules matter more than everything else:

- **The package name is only a label.** `kitty`, `kitty-config` or `term` would all work.
- **The path under the package must match where the app really looks.** `kitty/.config/kitty` works. `kitty/.config/kitty2` would link without any error, and kitty would silently ignore it. Always run the dry run (`-n`) first and read the `LINK:` line.

### Why `-t ~` is required

When run from inside the repo, Stow's default target is the **parent** of the repo directory, which would be `~/Projects`, not `$HOME`. Always pass `-t ~`.

### Deleting a link safely

```
rm ~/.config/hypr      # removes only the link (no trailing slash)
```

A trailing slash (`~/.config/hypr/`) refers to the target folder. Do not use it with `rm`.

## Symlink cheat sheet

Run all commands from the repo root (`cd ~/Projects/dotfiles`).

| Task                          | Command                                                |
| ----------------------------- | ------------------------------------------------------ |
| Preview a link (changes nothing) | `stow -n -v -t ~ <package>`                         |
| Link a package                | `stow -v -t ~ <package>`                               |
| Link several packages         | `stow -v -t ~ hypr cava fuzzel kitty mako mpd rmpc waybar wireplumber` |
| Unlink a package              | `stow -D -v -t ~ <package>`                            |
| Re-link (unlink, then link)   | `stow -R -v -t ~ <package>`                            |
| List links in `~/.config`     | `ls -l ~/.config \| grep -- '->'`                      |
| Show where a file really lives | `readlink -f ~/.config/hypr/hyprland.lua`             |

Avoid `stow --adopt` unless you want the live files to overwrite the repo copies.

## Adding a new app

Create the config in the repo first, then link it. This avoids conflicts, because the app has not yet created its own folder.

1. Find where the app reads its config. Run the app once and look at `ls ~/.config`, or read its documentation.
2. Create the package, mirroring that path:

   ```
   mkdir -p ~/Projects/dotfiles/<package>/.config/<app>
   ```

3. Put the config files there.
4. Preview, then link:

   ```
   cd ~/Projects/dotfiles
   stow -n -v -t ~ <package>
   stow -v -t ~ <package>
   ```

5. Verify:

   ```
   ls -l ~/.config | grep <app>
   ```

   The line should end with an arrow pointing into `Projects/dotfiles/...`.
6. Review with `git diff`, then commit.

### Adopting a config that already exists

Stow refuses to link over a real folder. Move the live one into the repo first, keeping a backup:

```
cp -r ~/.config/<app> ~/<app>-backup
mkdir -p ~/Projects/dotfiles/<package>/.config
mv ~/.config/<app> ~/Projects/dotfiles/<package>/.config/<app>
cd ~/Projects/dotfiles
stow -n -v -t ~ <package>
stow -v -t ~ <package>
```

Keep the backup for a few days before deleting it.

### Renaming a package or moving the repo

The links point at the old path, so unlink before moving anything:

```
cd ~/Projects/dotfiles
stow -D -v -t ~ hypr
git mv hypr hyprland
stow -v -t ~ hyprland
```

For the repo itself, unlink every package, move the folder, then link them again from the new location. Only the **package** folder name is free to change. The inner `.config/<app>` path is fixed by the app.

### What not to link

Do not link whole folders that hold caches, logins or tokens: browser profiles, `~/.ssh`, `~/.gnupg`, password-manager data, or anything with API keys. Link one app at a time and review what is inside first.

## Hyprland config layout

Hyprland 0.55 and later use Lua as the default config language. The entry point is `hyprland.lua`, which loads the other files with `require`.

| File            | Purpose (by convention)                       |
| --------------- | --------------------------------------------- |
| `env.lua`       | Environment variables, including NVIDIA ones  |
| `monitors.lua`  | Output layout, specific to this machine       |
| `programs.lua`  | Default applications (terminal, file manager, launcher, browser, notes) |
| `keybinds.lua`  | Key bindings                                  |
| `rules.lua`     | Window and workspace rules                    |
| `appearance.lua`, `colors.lua`, `animations.lua` | Look and feel   |
| `input.lua`     | Keyboard, mouse, touchpad                     |
| `autostart.lua` | Programs started with the session             |
| `scripts/wallpaper.sh` | Wallpaper picker (see below)            |
| `hyprlock.conf` | Lockscreen, themed in Noct                    |
| `hypridle.conf` | Idle timeouts: lock at 10 min, screens off at 15 |

Notes:

- Companion tools such as hypridle and hyprlock keep their own config files in the same `~/.config/hypr` folder. They still use the older `.conf` format, so check each tool's documentation.
- Wallpapers: put images and videos in `~/Wallpapers` (not in this repo) and press `SUPER+W` to pick one. Images are shown by hyprpaper and videos by mpvpaper, which needs the `mpvpaper` package. The script writes hyprpaper's config at runtime and remembers the last choice in `~/.local/state/wallpaper/current`, which `autostart.lua` re-applies at login. `greeter.*` is skipped, because that file is the copy used by the login screen. Live video wallpapers keep decoding on the GPU while they play.
- Dispatchers called through `hyprctl dispatch` must use the Lua syntax. `hyprctl dispatch dpms off` errors out on a Lua config. Use `hyprctl dispatch 'hl.dsp.dpms({ action = "off" })'`, as `hypridle.conf` does. Many example configs online still use the old form.
- A Lua `local` variable in one file is not visible in another. Define it where it is used, or have the module return it.
- Monitors are matched by name (`desc:Samsung Electric Company LS34H55xG`), not by port (`DP-2`), so moving a cable to another port does not break the layout. Find the names with `hyprctl monitors` and leave out the serial number. Only `monitors.lua` should differ between machines.
- Workspace defaults: the middle monitor (DP-1) starts on workspace 1, the left one (DP-3) on 9 and the right one (HDMI-A-2) on 10. Workspaces 2-8 are not pinned, so they open on whichever monitor is focused. Rules only apply to newly created workspaces, so a running session keeps its old ones until the next login.
- Volume keys move 2% per press, and 1% with Shift held. The USB card only has 88 hardware steps, so 1% presses sometimes land on the same step.
- After every edit, run `hyprctl configerrors`. An empty result means the config parsed. Hyprland normally reloads on save, and `hyprctl reload` forces it.
- The Hyprland wiki (wiki.hypr.land) is the authority on Lua syntax. Verify option names there before trusting generated config.

## Session start and login

Log in through a display manager (SDDM) and choose the **Hyprland (uwsm-managed)** session.

A manual launch from a TTY does not start `graphical-session.target`, which systemd uses to start desktop services. The symptoms are:

- `xdg-desktop-portal` fails to start, so URLs do not open from sandboxed apps and screen sharing breaks.
- The login keyring stays locked, so apps such as VS Code cannot sign in.

Verify a healthy session:

```
systemctl --user is-active graphical-session.target     # expect: active
busctl --user get-property org.freedesktop.secrets \
  /org/freedesktop/secrets/aliases/default \
  org.freedesktop.Secret.Collection Locked              # expect: b false
echo $XDG_CURRENT_DESKTOP                               # expect: Hyprland
```

TTY fallback: `uwsm start hyprland.desktop`, then unlock the keyring manually with Seahorse. Check `uwsm --help` if the syntax has changed.

## System files (not symlinked)

Files that root or the display manager reads are **copied**, never symlinked from this repo.

Why:

- The SDDM login screen runs as the `sddm` user, which usually cannot read `$HOME`.
- The SDDM daemon runs as root. A symlink into a user-writable folder lets anything running as your user change what root loads, including the screen where the password is typed.

Layout:

```
system/
└── sddm/
    ├── theme.conf                  ->  /etc/sddm.conf.d/theme.conf
    └── themes/<theme-name>/        ->  /usr/share/sddm/themes/<theme-name>/
```

`theme.conf`:

```
[Theme]
Current=<theme-name>
```

Deploy (read what you are copying first). Copy the theme before the `theme.conf` that selects it, so SDDM never points at a theme that is not there yet:

```
cd ~/Projects/dotfiles
sudo mkdir -p /usr/share/sddm/themes
sudo cp -r --no-preserve=mode,ownership system/sddm/themes/<theme-name> /usr/share/sddm/themes/
sudo chown -R root:root /usr/share/sddm/themes/<theme-name>
sudo chmod -R u=rwX,go=rX /usr/share/sddm/themes/<theme-name>
sudo restorecon -Rv /usr/share/sddm/themes/<theme-name>
ls -lZ /usr/share/sddm/themes/<theme-name>
sudo install -D -m 0644 -o root -g root system/sddm/theme.conf /etc/sddm.conf.d/theme.conf
```

The `ls` line should show `root root` as owner and group, world-readable files, and an `usr_t` SELinux context. Plain `cp` run with `sudo` produces root-owned files. Tools that preserve ownership, such as `rsync -a`, can leave user-owned files in a system path.

Theme rules:

- Treat theme QML as code. It runs before login and handles the typed password. Check it for network access, process spawning and `eval` before installing.
- Media files (video backgrounds, fonts) must be copied **into** the theme folder, because the login screen cannot reach `$HOME`.
- Preview in a window first. Test mode opens a full-screen window on **every** monitor, so always use a timeout:

  ```
  timeout 20 sddm-greeter-qt6 --test-mode --theme <path-to-theme>
  ```

  Test mode has no SDDM daemon behind it, so the login button cannot complete a real login. Only a real login proves a theme works.
- Revert: press Ctrl+Alt+F3, log in at the TTY, delete `/etc/sddm.conf.d/theme.conf`, and reboot.
- Btrfs snapshots of `/` do not cover `/home` or `/boot`. Take a snapshot before system changes, and rely on git for dotfiles.

  ```
  sudo snapper -c root create --description "before sddm theme"
  sudo snapper -c root list
  ```

### The Noct SDDM theme

`system/sddm/themes/noct/` is a custom QML theme (Qt 6, SDDM 0.21) in the Noct palette:

- A card offset to the left with the clock, user, password field, session picker and suspend, reboot and shutdown links.
- The card appears on one screen only. By default that is Qt's primary screen, which is also where SDDM sends keyboard focus. Set `primaryScreen=<output name>` in the theme's `theme.conf` to choose another one. An unknown name falls back to the primary screen, so there is always a login box.
- A looping video background (`assets/background.mp4`) with a still frame (`assets/poster.jpg`) underneath as a fallback.
- The font is system-wide **Fira Code**. The greeter runs as the `sddm` user and cannot see fonts in `~/.local/share/fonts`, so the Nerd Font would not load.

The video and poster are third-party media, so they are listed in `.gitignore` and are not in the repo. On a fresh clone, copy your own `background.mp4` and `poster.jpg` into `assets/` before deploying, or the theme shows a plain black background. Check the license before removing those `.gitignore` lines.

To change the login video later, copy the new one to `~/Wallpapers/greeter.mp4` (the wallpaper picker skips that name) and run:

```
src=~/Wallpapers/greeter.mp4
assets=/usr/share/sddm/themes/noct/assets
poster=$(mktemp --suffix=.jpg)

ffmpeg -y -v error -ss 4 -i "$src" -frames:v 1 -q:v 3 "$poster"
sudo install -D -m 0644 -o root -g root "$src" "$assets/background.mp4"
sudo install -D -m 0644 -o root -g root "$poster" "$assets/poster.jpg"
sudo restorecon -v "$assets/background.mp4" "$assets/poster.jpg"
rm "$poster"
```

The login screen cannot read your home folder, so the theme cannot point at `~/Wallpapers` directly. Symlinking into it would also let anything running as you change what root loads. Copying is the safe way. The `-ss 4` picks the poster frame at 4 seconds, so change it if that frame is dark. Keep the video small and h264: the login screen decodes it as the `sddm` user, and a very large or AV1 file may not play. The next login screen shows the new video, and `timeout 12 sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/noct` previews it.

Before logging out after a deploy, check that the session dropdown shows **Hyprland (uwsm-managed)**. Preview results can differ from a real login, and the preview showed GNOME Classic as the default.

## Fresh machine setup

1. Install Fedora and update: `sudo dnf upgrade --refresh`.
2. Enable third-party sources deliberately. Each is a trust decision.
   - RPM Fusion (free and nonfree), needed for the NVIDIA driver and full codecs.
   - A COPR for Hyprland (`lionheartp/Hyprland`). Check its Builds tab for recent successful builds first, and read dnf's transaction list before confirming.
3. NVIDIA with Secure Boot: generate and enroll the akmods signing key (`kmodgenca -a`, then `mokutil --import`) and reboot through the MOK screen **before** installing `akmod-nvidia`. Wait for the module build to finish before rebooting, and verify with `modinfo -F version nvidia`.
4. Install the packages:

   ```
   sudo dnf install stow git kitty waybar fuzzel mako seahorse snapper
   sudo dnf copr enable lionheartp/Hyprland
   sudo dnf install hyprland xdg-desktop-portal-hyprland
   sudo dnf install hyprpaper mpvpaper hyprlock hypridle hyprpolkitagent
   sudo dnf install grim slurp wl-clipboard cliphist libnotify
   sudo dnf install mpd mpc mpdris2 cava cargo rust
   cargo install --locked --root ~/.local rmpc
   ```

   rmpc is not in Fedora's repos, so it is built from source with Cargo (it needs Rust 1.88 or newer, and Fedora's `rust` is newer). `--root ~/.local` puts the binary in `~/.local/bin`, which is already on the PATH. There is no automatic update: run the same `cargo install` command again to rebuild the newest release. A COPR (`skoved/rmpc`) was tried first, but it only had an old Fedora 43 build from June 2025. If a shell still runs a removed rmpc from `/usr/bin`, run `hash -r`.

   Music: run `mkdir -p ~/.local/share/mpd/playlists`, then `systemctl --user enable --now mpd.service`. Enable the **service, not `mpd.socket`**: the socket unit listens on port 6600 on every network interface and ignores the localhost-only `bind_to_address` in `mpd.conf`. MPD's own volume is off (`mixer_type "none"`), so rmpc's volume keys do nothing. Use the system volume keys instead. MPD always starts paused (`restore_paused "yes"`), so a restart never suddenly plays at the current volume. Fedora's `cava` is built **without PipeWire input**, so `cava/.config/cava/config` uses `method = pulse` (PipeWire's PulseAudio layer) instead. With `method = pipewire` it fails with "built without 'pipewire' input support". Inside rmpc the visualiser is a separate setup: MPD has a second `fifo` output (`/tmp/mpd.fifo`, in `mpd.conf`), and `rmpc/config.ron` reads it through its own `cava:` section and a `Cava` pane in the Queue tab. The format must match on both sides (`44100:16:2`). The standalone `cava` config is only for running `cava` by itself. After editing the outputs in `mpd.conf`, MPD has to be restarted.

   Install FiraCode Nerd Font as well. Waybar, fuzzel, mako and hyprlock are all set to use it. The SDDM theme uses the system-wide `fira-code-fonts` package instead.

5. Clone and link:

   ```
   mkdir -p ~/Projects && cd ~/Projects
   git clone git@github.com:<user>/dotfiles.git
   cd dotfiles
   # Move any existing ~/.config/<app> folders aside first.
   stow -n -v -t ~ hypr cava fuzzel kitty mako mpd rmpc waybar wireplumber
   stow -v -t ~ hypr cava fuzzel kitty mako mpd rmpc waybar wireplumber
   ```

6. Adjust `hypr/.config/hypr/monitors.lua` for the new machine. The WirePlumber rule matches one specific sound card by its device name, which includes a serial number, so it only applies to the same card.
7. Log in through the display manager and pick the Hyprland (uwsm) session.

## Secrets and hygiene

- Keep the repo private until every file has been reviewed.
- Run `git diff` and read it before every commit. Look for tokens, API keys, email addresses, hostnames and personal paths.
- Never commit `~/.ssh`, `.env` files, browser profiles, keyrings or password-manager data.
- Use the GitHub `noreply` address as the commit email. Pushed history is permanent, and old commits keep whatever address they were made with.
- Git stores every committed version of a binary forever. Commit wallpapers and videos sparingly, and keep them small.
- Third-party assets keep their own licenses. Keep the license files and check whether you may redistribute them before making the repo public.
- Starter `.gitignore`:

  ```
  .env
  *.key
  *.pem
  *.log
  *.bak
  *.swp
  ```

- Commit and push from a terminal on the host, not from a sandboxed editor, so the SSH key stays out of the sandbox.

## Troubleshooting

| Symptom | Likely cause | Fix |
| ------- | ------------ | --- |
| App ignores its config | Inner path does not match what the app reads | `stow -n -v -t ~ <package>` and read the `LINK:` line. Check `readlink -f` on the config file |
| Stow reports a conflict or an existing target | A real file or folder is in the way | Move the live one aside (or into the repo), then link |
| Link shows as broken after a rename or move | The repo path changed | `rm ~/.config/<app>` (no trailing slash), then `stow -v -t ~ <package>` |
| Hyprland shows an error banner after an edit | Bad Lua or an unknown option | `hyprctl configerrors`, then `git restore <file>` |
| VS Code sign-in does nothing | Portal not running or keyring locked | Log in through SDDM with the uwsm session. Check the three verification commands above. Unlock the keyring in Seahorse |
| Waybar did not pick up changes | Config not reloaded | `pkill -SIGUSR2 waybar`, or restart it |
| Login screen is black after a theme change | Theme failed to load | Ctrl+Alt+F3, remove `/etc/sddm.conf.d/theme.conf`, reboot |
| "Failed unit detected: app-nvidia-settings..." notification | NVIDIA's login autostart runs `nvidia-settings -l`, which needs X11 and fails on Wayland | Hide it for your user: put `Hidden=true` in `~/.config/autostart/nvidia-settings-user.desktop`, then `systemctl --user daemon-reload && systemctl --user reset-failed` |
| The quietest part of the volume slider is silent on the USB card | PipeWire's cubic slider assumes about 60 dB, but the card only has 44 dB of hardware range, so the bottom ~18% is clamped to the quietest step | The `wireplumber` package sets `api.alsa.ignore-dB = true` for the card. Restart with `systemctl --user restart wireplumber` |

## Roadmap

- [x] Hyprland on Fedora 44 with the SDDM uwsm session
- [x] Stow-managed `hypr`, `fuzzel`, `kitty`, `mako`, `waybar`, `wireplumber`
- [x] Launcher (fuzzel)
- [x] Apply the `noct` palette across kitty, waybar, the launcher, notifications and the lockscreen
- [x] Notifications (mako), clipboard history (cliphist), polkit agent
- [x] hyprlock, hypridle, hyprpaper
- [x] Screenshot keybind and lockscreen checks
- [x] Waybar power menu
- [x] Fix the silent bottom of the volume slider on the USB audio card (WirePlumber `ignore-dB`), with 2% and 1% volume steps
- [x] Custom SDDM theme (`noct`), copied from `system/` and not symlinked
- [ ] GTK and Qt theming, plus a cursor theme, so Nautilus and file dialogs match
- [x] Wallpaper picker for `~/Wallpapers` (`SUPER+W`), images and videos
- [x] Music: MPD, rmpc and cava in Noct
- [ ] Music: a keybind for rmpc, and a Waybar now-playing widget through mpDris2
- [ ] Waybar extras: media widget, Do Not Disturb toggle, idle inhibitor, GPU readout
- [ ] GRUB theme