#!/usr/bin/env bash
# filepath: Meu-Fedora45-config-pessoal.sh
# Este script é destinado a configurar o Fedora 45 de acordo com as preferências pessoais do usuário.
# Ele remove o snapd (se existir) e instala uma série de programas essenciais e adicionais, além de realizar
# algumas configurações específicas do sistema.
# Certifique-se de que você tem permissões de administrador para executar este script.
# Use-o por sua conta e risco.

echo "Iniciando o script para Fedora 45..."
sleep 5
clear
echo Desabilitar Zram e swap.
sleep 5
sudo swapoff -a
sudo systemctl disable zram-swap.service
sudo dnf5 remove zram-generator-defaults --assumeyes
clear
echo "Zram e swap desabilitados."
sleep 5
# Adiciona repositório flathub!
echo "Adicionando repositório Flathub..."
sleep 5
sudo flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
clear
echo "Repositório Flathub adicionado."
sleep 5
clear
# Configura o GitHub!
echo "Configurando o GitHub..."
sleep 5
git config --global user.name "Seu Nome" 
git config --global user.email "seu.email@exemplo.com"
clear
# Instalar Visual Studio Code!
echo "Instalando Visual Studio Code..."
sleep 5
sudo rpm --import https://packages.microsoft.com/keys/microsoft.asc &&
echo -e "[code]\nname=Visual Studio Code\nbaseurl=https://packages.microsoft.com/yumrepos/vscode\nenabled=1\nautorefresh=1\ntype=rpm-md\ngpgcheck=1\ngpgkey=https://packages.microsoft.com/keys/microsoft.asc" | sudo tee /etc/yum.repos.d/vscode.repo > /dev/null
sudo dnf5 install -y code
clear
# Instala programas via Flatpak!
echo "Instalando apps via Flatpak..."
sleep 5
flatpak upgrade -y
flatpak install -y flathub org.gimp.GIMP
flatpak install -y flathub com.vysp3r.ProtonPlus
flatpak install -y flathub org.inkscape.Inkscape
flatpak install -y flathub org.cutwire.Drift
flatpak install -y flathub org.onlyoffice.desktopeditors
flatpak install -y flathub com.discordapp.Discord
flatpak install -y flathub com.obsproject.Studio

clear
# Instala programas via dnf5
echo "Instalando programas via DNF 5..."
sleep 5
sudo dnf update -y
sudo dnf install -y openssl3-libs
sudo dnf install -y ShellCheck
sudo dnf install -y google-chrome-stable
sudo dnf install -y steam
sudo dnf install -y shotcut
sudo dnf install -y glabels
sudo dnf install -y gnome-tweaks
sudo dnf install -y gnome-extensions-app
sudo dnf install -y gnome-shell-extension-dash-to-dock
sudo dnf install -y gnome-shell-extension-user-themes
sudo dnf install -y gnome-shell-extension-compact-top-bar
sudo dnf install -y gnome-shell-extension-blur-my-shell
sudo dnf install -y gnome-shell-extension-gsconnect
sudo dnf install -y fastfetch
sudo dnf install -y curl
sudo dnf install -y gedit
sudo dnf install -y gparted
sudo dnf install -y fuse fuse-libs
sudo dnf install -y libva-utils
sudo dnf install -y openssl3-libs
clear
echo "Atualização e limpeza geral do sistema..."
sleep 5
sudo dnf upgrade -y
sudo dnf autoremove -y
sudo dnf clean all
gsettings set org.gnome.shell.extensions.dash-to-dock click-action 'minimize-or-previews'
clear
echo "Configurações concluídas com sucesso!"
sleep 5
clear
echo "Reinicie o sistema para aplicar as mudanças..."
sleep 5
clear
echo "Reiniciando o sistema para aplicar as mudanças..."
sleep 5
sudo systemctl reboot
# Fim do script