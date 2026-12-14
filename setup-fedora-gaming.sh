#!/bin/bash

# Encerra o script se houver erro crítico
set -e

echo "==================================================="
echo "   Otimização do Fedora para Jogos - Iniciando     "
echo "==================================================="

# 1. Atualizar o sistema
echo "[1/6] Atualizando pacotes do sistema..."
sudo dnf upgrade --refresh -y

# 2. Habilitar repositórios RPM Fusion (Free e Non-Free)
echo "[2/6] Habilitando repositórios RPM Fusion..."
sudo dnf install -y \
  https://rpmfusion.org(rpm -E %fedora).noarch.rpm \
  https://rpmfusion.org(rpm -E %fedora).noarch.rpm

sudo dnf groupupdate core -y

# 3. Detectar GPU e instalar drivers apropriados
echo "[3/6] Detectando placa de vídeo e instalando drivers..."
GPU_INFO=$(lspci | grep -iE 'vga|3d|display')

if echo "$GPU_INFO" | grep -iq "nvidia"; then
    echo "-> GPU NVIDIA detectada. Instalando drivers proprietários e suporte Vulkan/CUDA..."
    sudo dnf install -y akmod-nvidia xorg-x11-drv-nvidia-cuda vulkan-loader vulkan-loader.i686
    echo "NOTA: Aguarde alguns minutos após o término para o módulo do kernel (akmod) compilar antes de reiniciar."
elif echo "$GPU_INFO" | grep -iq "amd"; then
    echo "-> GPU AMD detectada. Instalando drivers Mesa Vulkan (32 e 64 bits) e aceleração de vídeo..."
    sudo dnf install -y mesa-vulkan-drivers mesa-vulkan-drivers.i686 mesa-va-drivers mesa-vdpau-drivers
elif echo "$GPU_INFO" | grep -iq "intel"; then
    echo "-> GPU Intel detectada. Instalando drivers Mesa Vulkan e aceleração de mídia..."
    sudo dnf install -y mesa-vulkan-drivers mesa-vulkan-drivers.i686 intel-media-driver
else
    echo "-> GPU não identificada automaticamente. Instalando suporte Vulkan genérico..."
    sudo dnf install -y vulkan-loader vulkan-loader.i686
fi

# 4. Instalar Codecs Multimídia (essenciais para cutscenes em jogos via Proton)
echo "[4/6] Instalando codecs multimídia..."
sudo dnf swap -y ffmpeg-free ffmpeg --allowerasing || true
sudo dnf groupupdate -y multimedia --setopt="install_weak_deps=False" --exclude=PackageKit-gstreamer-plugin
sudo dnf groupupdate -y sound-and-video

# 5. Instalar ferramentas de desempenho e plataformas (Steam, Lutris, GameMode, MangoHud)
echo "[5/6] Instalando Steam, Lutris, GameMode e MangoHud..."
sudo dnf install -y steam lutris gamemode mangohud gamescope wine-core

# 6. Configurar Flatpak / Flathub e ProtonUp-Qt
echo "[6/6] Configurando Flathub e instalando ProtonUp-Qt..."
flatpak remote-add --if-not-exists flathub https://flathub.org
flatpak install -y flathub net.davidotek.pupgui2

echo "==================================================="
echo "   Instalação concluída com sucesso!               "
echo "   Reinicie o computador para aplicar os drivers.  "
echo "==================================================="

