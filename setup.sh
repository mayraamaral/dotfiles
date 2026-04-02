#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STARSHIP_SOURCE="${DOTFILES_DIR}/starship/starship.toml"
FONT_DIR="${DOTFILES_DIR}/font"
CURRENT_USER="${SUDO_USER:-$USER}"
HOME_DIR="$(getent passwd "$CURRENT_USER" | cut -d: -f6)"

log() {
  printf "\n[%s] %s\n" "$(date +%H:%M:%S)" "$1"
}

run_as_user() {
  sudo -u "$CURRENT_USER" -H bash -lc "$1"
}

if [[ "${EUID}" -eq 0 ]]; then
  echo "Run this script as your regular user (with sudo access), not as root."
  exit 1
fi

if ! command -v sudo >/dev/null 2>&1; then
  echo "sudo is required."
  exit 1
fi

log "Installing base packages"
sudo apt update
sudo apt install -y \
  ca-certificates curl wget gpg lsb-release software-properties-common apt-transport-https \
  unzip tar git zsh gnome-tweaks gnome-shell-extensions chrome-gnome-shell grub-customizer snapd

log "Installing Google Chrome"
wget -qO /tmp/google-chrome-stable_current_amd64.deb "https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb"
sudo apt install -y /tmp/google-chrome-stable_current_amd64.deb

log "Installing Discord"
wget -qO /tmp/discord.deb "https://discord.com/api/download?platform=linux&format=deb"
sudo apt install -y /tmp/discord.deb

log "Installing Visual Studio Code repository"
curl -fsSL "https://packages.microsoft.com/keys/microsoft.asc" | gpg --dearmor | sudo tee /usr/share/keyrings/packages.microsoft.gpg >/dev/null
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/packages.microsoft.gpg] https://packages.microsoft.com/repos/code stable main" | sudo tee /etc/apt/sources.list.d/vscode.list >/dev/null

log "Installing Spotify repository"
curl -fsSL "https://download.spotify.com/debian/pubkey_C85668DF69375001.gpg" | gpg --dearmor | sudo tee /usr/share/keyrings/spotify.gpg >/dev/null
echo "deb [signed-by=/usr/share/keyrings/spotify.gpg] https://repository.spotify.com stable non-free" | sudo tee /etc/apt/sources.list.d/spotify.list >/dev/null

log "Installing Docker repository"
mapfile -t DOCKER_CONFLICTS < <(dpkg-query -W -f='${binary:Package}\n' docker.io docker-compose docker-doc podman-docker containerd runc 2>/dev/null || true)
if ((${#DOCKER_CONFLICTS[@]} > 0)); then
  sudo apt remove -y "${DOCKER_CONFLICTS[@]}"
fi
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL "https://download.docker.com/linux/ubuntu/gpg" -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc
sudo tee /etc/apt/sources.list.d/docker.sources >/dev/null <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "$VERSION_CODENAME")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF

log "Installing apt packages"
sudo apt update
sudo apt install -y \
  code spotify-client \
  docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

log "Installing Docker Desktop"
sudo apt install -y gnome-terminal
wget -qO /tmp/docker-desktop-amd64.deb "https://desktop.docker.com/linux/main/amd64/docker-desktop-amd64.deb?utm_source=docker&utm_medium=webreferral&utm_campaign=docs-driven-download-linux-amd64"
sudo apt-get update
sudo apt install -y /tmp/docker-desktop-amd64.deb

log "Installing DBeaver CE and Postman"
sudo snap install dbeaver-ce
sudo snap install postman

log "Adding user to docker group"
sudo usermod -aG docker "$CURRENT_USER"

log "Installing Oh My Zsh"
if [[ ! -d "${HOME_DIR}/.oh-my-zsh" ]]; then
  run_as_user 'RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended'
fi

log "Setting default shell to zsh"
if [[ "$(getent passwd "$CURRENT_USER" | cut -d: -f7)" != "$(command -v zsh)" ]]; then
  chsh -s "$(command -v zsh)" "$CURRENT_USER"
fi

log "Installing Starship prompt"
run_as_user 'curl -fsSL https://starship.rs/install.sh | sh -s -- -y'
if [[ -f "$STARSHIP_SOURCE" ]]; then
  run_as_user "mkdir -p '${HOME_DIR}/.config' && cp '$STARSHIP_SOURCE' '${HOME_DIR}/.config/starship.toml'"
fi
if ! run_as_user "rg -q 'starship init zsh' '${HOME_DIR}/.zshrc'"; then
  run_as_user "printf '\neval \"\$(starship init zsh)\"\n' >> '${HOME_DIR}/.zshrc'"
fi

log "Installing fonts from local font folder"
run_as_user "mkdir -p '${HOME_DIR}/.local/share/fonts'"
if compgen -G "${FONT_DIR}/*.ttf" >/dev/null || compgen -G "${FONT_DIR}/*.otf" >/dev/null || compgen -G "${FONT_DIR}/*.ttc" >/dev/null; then
  run_as_user "cp '${FONT_DIR}'/*.{ttf,otf,ttc} '${HOME_DIR}/.local/share/fonts/' 2>/dev/null || true"
else
  log "No font files found in ${FONT_DIR} (*.ttf/*.otf/*.ttc)"
fi
run_as_user "fc-cache -fv"

log "Installing Colloid icon theme"
rm -rf /tmp/Colloid-icon-theme
git clone --depth 1 "https://github.com/vinceliuice/Colloid-icon-theme.git" /tmp/Colloid-icon-theme
sudo /tmp/Colloid-icon-theme/install.sh

log "Installing Dracula GNOME Terminal theme"
rm -rf /tmp/gnome-terminal-dracula
git clone --depth 1 "https://github.com/dracula/gnome-terminal.git" /tmp/gnome-terminal-dracula
run_as_user "/tmp/gnome-terminal-dracula/install.sh || true"

log "Applying GNOME themes"
run_as_user "gsettings set org.gnome.desktop.interface gtk-theme 'Yaru-blue-dark' || true"
run_as_user "gsettings set org.gnome.desktop.wm.preferences theme 'Yaru-blue-dark' || true"
run_as_user "gsettings set org.gnome.shell.extensions.user-theme name 'Yaru-blue-dark' || true"
run_as_user "gsettings set org.gnome.desktop.interface icon-theme 'Colloid' || true"
run_as_user "gnome-extensions enable user-theme@gnome-shell-extensions.gcampax.github.com || true"

log "Installing GRUB Sleek theme helper"
mkdir -p /tmp/grub-themes
if ls "${HOME_DIR}/Downloads"/Sleek*.{zip,tar.gz,tar.xz} >/dev/null 2>&1; then
  ARCHIVE="$(ls "${HOME_DIR}/Downloads"/Sleek*.{zip,tar.gz,tar.xz} 2>/dev/null | head -n 1)"
  rm -rf /tmp/grub-themes/sleek
  mkdir -p /tmp/grub-themes/sleek
  if [[ "$ARCHIVE" == *.zip ]]; then
    unzip -o "$ARCHIVE" -d /tmp/grub-themes/sleek >/dev/null
  else
    tar -xf "$ARCHIVE" -C /tmp/grub-themes/sleek
  fi
  THEME_DIR="$(find /tmp/grub-themes/sleek -type d | rg -i 'sleek' | head -n 1 || true)"
  if [[ -n "${THEME_DIR}" ]]; then
    sudo mkdir -p /boot/grub/themes
    sudo cp -r "$THEME_DIR" /boot/grub/themes/
    sudo sed -i '/^GRUB_THEME=/d' /etc/default/grub
    echo "GRUB_THEME=\"/boot/grub/themes/$(basename "$THEME_DIR")/theme.txt\"" | sudo tee -a /etc/default/grub >/dev/null
    sudo update-grub
  else
    log "Could not detect extracted Sleek theme directory."
  fi
else
  log "Download Sleek GRUB theme archive from https://www.gnome-look.org/p/1414997 and place it in ~/Downloads to auto-install."
fi

log "Setup completed"
echo "Reboot recommended."
echo "Log out and log in again so docker group and shell changes take effect."
