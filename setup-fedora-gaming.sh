#!/usr/bin/env bash

set -Eeuo pipefail

if [[ ${EUID} -eq 0 ]]; then
    echo "Execute este script como usuario normal; ele usa sudo quando necessario." >&2
    exit 1
fi

if ! command -v dnf5 >/dev/null 2>&1 ||
   ! command -v flatpak >/dev/null 2>&1 ||
   ! command -v lspci >/dev/null 2>&1; then
    echo "Este script requer dnf5, flatpak e lspci (pacote pciutils)." >&2
    exit 1
fi

confirmar() {
    local resposta
    read -r -p "$1 [s/N] " resposta
    [[ ${resposta,,} == "s" || ${resposta,,} == "sim" ]]
}

echo "==================================================="
echo "   Otimizacao do Fedora para Jogos - Iniciando     "
echo "==================================================="

if ! confirmar "O script atualizara o sistema e instalara drivers/pacotes. Continuar?"; then
    echo "Operacao cancelada."
    exit 0
fi

sudo -v

echo "[1/6] Atualizando pacotes do sistema..."
sudo dnf5 upgrade --refresh --assumeyes

echo "[2/6] Habilitando repositorios RPM Fusion..."
fedora_version=$(rpm -E '%{fedora}')
sudo dnf5 install --assumeyes \
    "https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-${fedora_version}.noarch.rpm" \
    "https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-${fedora_version}.noarch.rpm"

sudo dnf5 group upgrade --assumeyes core

echo "[3/6] Detectando placa de video e instalando drivers..."
GPU_INFO=$(lspci | grep -iE 'vga|3d|display' || true)

if grep -iq "nvidia" <<<"$GPU_INFO"; then
    echo "-> GPU NVIDIA detectada. Instalando drivers proprietarios e suporte Vulkan/CUDA..."
    sudo dnf5 install --assumeyes \
        akmod-nvidia xorg-x11-drv-nvidia-cuda vulkan-loader vulkan-loader.i686
    echo "NOTA: O akmod pode levar alguns minutos para compilar. Com Secure Boot ativo, pode ser necessario assinar o modulo."
elif grep -iq "amd" <<<"$GPU_INFO"; then
    echo "-> GPU AMD detectada. Instalando drivers Mesa Vulkan..."
    sudo dnf5 install --assumeyes mesa-vulkan-drivers mesa-vulkan-drivers.i686
elif grep -iq "intel" <<<"$GPU_INFO"; then
    echo "-> GPU Intel detectada. Instalando drivers Mesa Vulkan e aceleracao de midia..."
    sudo dnf5 install --assumeyes \
        mesa-vulkan-drivers mesa-vulkan-drivers.i686 libva-intel-media-driver
else
    echo "-> GPU nao identificada automaticamente. Instalando suporte Vulkan generico..."
    sudo dnf5 install --assumeyes vulkan-loader vulkan-loader.i686
fi

echo "[4/6] Instalando codecs multimidia..."
if rpm -q ffmpeg-free >/dev/null 2>&1; then
    sudo dnf5 swap --assumeyes --allowerasing ffmpeg-free ffmpeg
else
    sudo dnf5 install --assumeyes --allowerasing ffmpeg
fi
sudo dnf5 group install --assumeyes \
    --setopt=install_weak_deps=False \
    --exclude=PackageKit-gstreamer-plugin multimedia

echo "[5/6] Instalando Steam, Lutris, GameMode e MangoHud..."
sudo dnf5 install --assumeyes steam lutris gamemode mangohud gamescope wine-core

echo "[6/6] Configurando Flathub e instalando ProtonUp-Qt..."
flatpak remote-add --if-not-exists flathub \
    https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install --assumeyes flathub net.davidotek.pupgui2

echo "==================================================="
echo "   Instalacao concluida com sucesso!               "
echo "   Reinicie o computador para aplicar os drivers.  "
echo "==================================================="
