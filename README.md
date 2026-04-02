# My Ubuntu Setup

This repository includes `setup.sh`, a shell script to bootstrap my Ubuntu machine after formatting.

## What `setup.sh` installs

- Google Chrome
- Discord
- Docker Engine + Docker Compose plugin
- Docker Desktop
- Visual Studio Code
- DBeaver CE
- Postman
- Git
- Zsh + Oh My Zsh
- Starship prompt (using `starship/starship.toml`)
- GNOME Tweaks + GNOME extensions support
- Dracula theme for GNOME Terminal
- Colloid icon theme
- GRUB Customizer
- Spotify
- Fonts from `font/` (`.ttf`, `.otf`, `.ttc`)

It also applies:

- GTK/Shell theme: `Yaru-blue-dark`
- Legacy app/window theme: `Yaru-blue-dark`
- Icon theme: `Colloid`

## ▶️ Usage

1. Open a terminal in this folder.
2. Make sure the script is executable:

```bash
chmod +x ./setup.sh
```

3. Run the script:

```bash
./setup.sh
```

## ⚠️ Important notes

- Run it as your normal user (not root). The script uses `sudo` when needed.
- You can also run it without execute permission using:

```bash
sh ./setup.sh
```

- Docker Desktop is installed with:
  - `sudo apt install gnome-terminal`
  - download of `docker-desktop-amd64.deb`
  - `sudo apt-get update`
  - `sudo apt install ./docker-desktop-amd64.deb`
- During Docker Desktop install, `apt` may print an unsandboxed download warning. This is expected and can be ignored.
- For the Sleek GRUB theme, download the archive from:
  - https://www.gnome-look.org/p/1414997
  - Put it in `~/Downloads` with a name starting with `Sleek` (example: `SleekTheme.zip`)
  - Then run `./setup.sh` again to let it apply the GRUB theme automatically.

## 🔁 After setup

- Log out and log in again (or reboot) to apply:
  - Docker group membership
  - Default shell change to Zsh
  - Some desktop theme updates

## 🔗 References

- [Install Docker Engine on Debian](https://docs.docker.com/engine/install/debian/)
- [Install Docker Desktop on Ubuntu](https://docs.docker.com/desktop/setup/install/linux/ubuntu/)
- [Docker Desktop release notes](https://docs.docker.com/desktop/release-notes/)
- [Docker Desktop Linux DEB download](https://desktop.docker.com/linux/main/amd64/docker-desktop-amd64.deb?utm_source=docker&utm_medium=webreferral&utm_campaign=docs-driven-download-linux-amd64)
- [Colloid icon theme](https://www.gnome-look.org/p/1661983)
- [Sleek GRUB theme](https://www.gnome-look.org/p/1414997/)
