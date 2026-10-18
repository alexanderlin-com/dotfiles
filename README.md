# dotfiles

Personal configuration for a Fedora 44 desktop running Hyprland, managed with [GNU Stow](https://www.gnu.org/software/stow/).

This repository holds the real files. Stow places symlinks in `$HOME` that point back into the repo, so editing a file through either path edits the same file. There is nothing to copy and nothing to keep in sync.

> Keep this repository private until every file has been reviewed for secrets. See [Secrets and hygiene](#secrets-and-hygiene).

## Contents

- [dotfiles](#dotfiles)
  - [Contents](#contents)
  - [Layout](#layout)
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
│       ├── hyprpaper.conf
│       ├── hyprlock.conf
│       └── hypridle.conf
├── fuzzel/
│   └── .config/fuzzel/          ->  ~/.config/fuzzel
│       └── fuzzel.ini
├── kitty/
│   └── .config/kitty/           ->  ~/.config/kitty
│       └── kitty.conf
├── mako/
│   └── .config/mako/            ->  ~/.config/mako
│       └── config
├── waybar/
│   └── .config/waybar/          ->  ~/.config/waybar
│       ├── config.jsonc
│       └── style.css
├── system/                      NOT stowed, deployed by copy (see System files)
└── README.md
```

| Package  | Links to          | Contents                                          |
| -------- | ----------------- | ------------------------------------------------- |
| `hypr`   | `~/.config/hypr`  | Hyprland Lua config split into modules, plus hyprpaper, hyprlock and hypridle |
| `fuzzel` | `~/.config/fuzzel`| App launcher, themed in Noct                      |
| `kitty`  | `~/.config/kitty` | Terminal config                                   |
| `mako`   | `~/.config/mako`  | Notification daemon, themed in Noct               |
| `waybar` | `~/.config/waybar`| Status bar config and stylesheet                  |
| `system` | not linked        | Root-owned files, deployed with `sudo` and `cp`   |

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
| Link several packages         | `stow -v -t ~ hypr fuzzel kitty mako waybar`           |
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
| `hyprpaper.conf`| Wallpaper daemon config                       |
| `hyprlock.conf` | Lockscreen, themed in Noct                    |
| `hypridle.conf` | Idle timeouts: lock at 10 min, screens off at 15 |

Notes:

- Companion tools such as hypridle, hyprlock and hyprpaper keep their own config files in the same `~/.config/hypr` folder. They still use the older `.conf` format, so check each tool's documentation.
- Dispatchers called through `hyprctl dispatch` must use the Lua syntax. `hyprctl dispatch dpms off` errors out on a Lua config. Use `hyprctl dispatch 'hl.dsp.dpms({ action = "off" })'`, as `hypridle.conf` does. Many example configs online still use the old form.
- A Lua `local` variable in one file is not visible in another. Define it where it is used, or have the module return it.
- Find output names with `hyprctl monitors`. Only `monitors.lua` should differ between machines.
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

Deploy (read what you are copying first):

```
cd ~/Projects/dotfiles
sudo install -D -m 0644 -o root -g root system/sddm/theme.conf /etc/sddm.conf.d/theme.conf
sudo mkdir -p /usr/share/sddm/themes
sudo cp -r --no-preserve=mode,ownership system/sddm/themes/<theme-name> /usr/share/sddm/themes/
sudo chown -R root:root /usr/share/sddm/themes/<theme-name>
sudo chmod -R u=rwX,go=rX /usr/share/sddm/themes/<theme-name>
sudo restorecon -Rv /usr/share/sddm/themes/<theme-name>
ls -l /usr/share/sddm/themes/<theme-name>
```

The last line should show `root root` as owner and group. Plain `cp` run with `sudo` produces root-owned files. Tools that preserve ownership, such as `rsync -a`, can leave user-owned files in a system path.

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
   sudo dnf install hyprpaper hyprlock hypridle hyprpolkitagent
   sudo dnf install grim slurp wl-clipboard cliphist libnotify
   ```

   Install FiraCode Nerd Font as well. Waybar, fuzzel, mako and hyprlock are all set to use it.

5. Clone and link:

   ```
   mkdir -p ~/Projects && cd ~/Projects
   git clone git@github.com:<user>/dotfiles.git
   cd dotfiles
   # Move any existing ~/.config/<app> folders aside first.
   stow -n -v -t ~ hypr fuzzel kitty mako waybar
   stow -v -t ~ hypr fuzzel kitty mako waybar
   ```

6. Adjust `hypr/.config/hypr/monitors.lua` for the new machine.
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

## Roadmap

- [x] Hyprland on Fedora 44 with the SDDM uwsm session
- [x] Stow-managed `hypr`, `fuzzel`, `kitty`, `mako`, `waybar`
- [x] Launcher (fuzzel)
- [x] Apply the `noct` palette across kitty, waybar, the launcher, notifications and the lockscreen
- [x] Notifications (mako), clipboard history (cliphist), polkit agent
- [x] hyprlock, hypridle, hyprpaper
- [ ] Screenshot keybind check, lockscreen check
- [ ] GTK and Qt theming so Nautilus and file dialogs match
- [ ] Move the wallpaper into the repo
- [ ] Custom minimal SDDM theme, copied from `system/` and not symlinked
- [ ] GRUB theme
- [ ] Fix low volume steps on the USB audio card (PipeWire or WirePlumber)