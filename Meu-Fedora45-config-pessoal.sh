#!/usr/bin/env bash
# Este script configura um Fedora 45 de acordo com preferencias pessoais.
# Use por sua conta e risco.

set -Eeuo pipefail

if [[ ${EUID} -eq 0 ]]; then
    echo "Nao execute este script diretamente como root." >&2
    exit 1
fi

if [[ -f /etc/os-release ]]; then
    # shellcheck disable=SC1091
    source /etc/os-release
fi

if [[ ${NAME:-} != "Fedora Linux" ]] || [[ ${VERSION_ID:-} != "45" ]]; then
    echo "Este script foi feito para Fedora Linux 45." >&2
    exit 1
fi

if ! command -v dnf5 >/dev/null || ! command -v flatpak >/dev/null; then
    echo "DNF 5 e Flatpak sao obrigatorios." >&2
    exit 1
fi

confirmar() {
    local resposta
    read -r -p "$1 [s/N] " resposta
    [[ ${resposta,,} == "s" || ${resposta,,} == "sim" ]]
}

sudo -v

if ! confirmar "Deseja iniciar a configuracao do Fedora 45?"; then
    echo "Operacao cancelada."
    exit 0
fi

echo "Configurando Zram e swap..."
sudo swapoff -a
while read -r unidade; do
    if systemctl list-unit-files --no-legend --no-pager "$unidade" >/dev/null 2>&1 &&
       systemctl list-unit-files --no-legend --no-pager "$unidade" | grep -F . >/dev/null; then
        sudo systemctl disable --now "$unidade" || true
    fi
done < <(systemctl list-unit-files --no-legend --no-pager '*zram*' | awk '{print $1}')

if rpm -q zram-generator-defaults >/dev/null 2>&1; then
    sudo dnf5 remove --assumeyes zram-generator-defaults
fi

echo "Configurando Flathub..."
sudo flatpak remote-add --if-not-exists flathub \
    https://dl.flathub.org/repo/flathub.flatpakrepo

echo "Configurando Git..."
git_name=$(git config --global --get user.name || true)
git_email=$(git config --global --get user.email || true)

read -r -p "Nome para o Git global [${git_name:-}]: " novo_git_name
read -r -p "Email para o Git global [${git_email:-}]: " novo_git_email

novo_git_name=${novo_git_name:-$git_name}
novo_git_email=${novo_git_email:-$git_email}

if [[ -n ${novo_git_name} ]]; then
    git config --global user.name "$novo_git_name"
fi
if [[ -n ${novo_git_email} ]]; then
    git config --global user.email "$novo_git_email"
fi

if confirmar "Deseja instalar o Visual Studio Code?"; then
    sudo rpm --import https://packages.microsoft.com/keys/microsoft.asc
    sudo tee /etc/yum.repos.d/vscode.repo >/dev/null <<'EOF'
[code]
name=Visual Studio Code
baseurl=https://packages.microsoft.com/yumrepos/vscode
enabled=1
autorefresh=1
type=rpm-md
gpgcheck=1
gpgkey=https://packages.microsoft.com/keys/microsoft.asc
EOF
    sudo dnf5 install --assumeyes code
fi

if confirmar "Deseja instalar os aplicativos Flatpak selecionados?"; then
    flatpak upgrade --assumeyes

    flatpak_apps=(
        org.gimp.GIMP
        com.vysp3r.ProtonPlus
        org.inkscape.Inkscape
        org.cutwire.Drift
        org.onlyoffice.desktopeditors
        com.discordapp.Discord
        com.obsproject.Studio
    )

    for app in "${flatpak_apps[@]}"; do
        if flatpak remote-ls flathub --app --columns=application 2>/dev/null |
           grep -Fx "$app" >/dev/null; then
            flatpak install --assumeyes flathub "$app"
        else
            echo "Aviso: aplicativo Flatpak '$app' nao encontrado no Flathub." >&2
        fi
    done
fi

if confirmar "Deseja configurar RPM Fusion, Chrome e instalar os programas DNF selecionados?"; then
    fedora_version=$(rpm -E '%{fedora}')
    sudo dnf5 install --assumeyes \
        "https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-${fedora_version}.noarch.rpm" \
        "https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-${fedora_version}.noarch.rpm"

    if [[ ! -f /etc/yum.repos.d/google-chrome.repo ]]; then
        sudo dnf5 config-manager addrepo \
            --from-repofile=https://dl.google.com/linux/chrome/rpm/stable/x86_64/google-chrome.repo
    fi

    dnf_packages=(
        openssl3-libs
        ShellCheck
        google-chrome-stable
        steam
        shotcut
        glabels
        gnome-tweaks
        gnome-extensions-app
        gnome-shell-extension-dash-to-dock
        gnome-shell-extension-user-themes
        gnome-shell-extension-blur-my-shell
        gnome-shell-extension-gsconnect
        fastfetch
        curl
        gedit
        gparted
        fuse
        fuse-libs
        libva-utils
    )

    available_packages=()
    for package in "${dnf_packages[@]}"; do
        if dnf5 repoquery --available --queryformat='%{name}' "$package" 2>/dev/null |
           grep -Fx "$package" >/dev/null; then
            available_packages+=("$package")
        else
            echo "Aviso: pacote '$package' nao encontrado nos repositorios ativos." >&2
        fi
    done

    if ((${#available_packages[@]})); then
        sudo dnf5 install --assumeyes "${available_packages[@]}"
    fi
fi

echo "Atualizando e limpando o sistema..."
sudo dnf5 upgrade --assumeyes
sudo dnf5 autoremove --assumeyes
sudo dnf5 clean all

if gsettings list-schemas | grep -Fx \
    org.gnome.shell.extensions.dash-to-dock >/dev/null; then
    gsettings set org.gnome.shell.extensions.dash-to-dock \
        click-action 'minimize-or-previews'
fi

echo "Configuracoes concluidas."

if confirmar "Deseja reiniciar agora?"; then
    sudo systemctl reboot
else
    echo "Reinicie manualmente quando desejar."
fi