#!/usr/bin/env bash

set -e

echo "=== 1. Instalando drivers Mesa Vulkan (64-bit e 32-bit) e ferramentas ==="
# Essencial para jogos nativos, Proton e DXVK/VKD3D no driver ANV
sudo dnf install -y \
  mesa-vulkan-drivers \
  mesa-vulkan-drivers.i686 \
  mesa-dri-drivers \
  mesa-dri-drivers.i686 \
  vulkan-loader \
  vulkan-loader.i686 \
  vulkan-tools \
  intel-gpu-tools

echo "=== 2. Instalando aceleração de vídeo por hardware (VA-API) ==="
# intel-media-driver atende GPUs Broadwell (5ª geração) até Intel Arc / Core Ultra
sudo dnf install -y \
  intel-media-driver \
  libva-utils \
  gstreamer1-vaapi

echo "=== 3. Instalando suporte a OpenCL / Compute (Opcional para jogos/aplicativos) ==="
sudo dnf install -y \
  intel-compute-runtime \
  intel-level-zero

echo "=== 4. Configurando variáveis de ambiente para o driver Intel (ANV) ==="
# Define cache de shaders maior e força o uso do ICD Vulkan da Intel
cat << 'EOF' | sudo tee /etc/profile.d/intel-gaming.sh
export MESA_SHADER_CACHE_MAX_SIZE=10G
export VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/intel_icd.x86_64.json:/usr/share/vulkan/icd.d/intel_icd.i686.json
export ANV_DEBUG=video-decode,video-encode
EOF

echo "=== 5. Ajustando permissões para monitoramento de GPU sem root ==="
# Permite que MangoHud e intel_gpu_top leiam o consumo e frequência da GPU Intel
sudo sysctl -w dev.i915.perf_stream_paranoid=0 2>/dev/null || true
echo "dev.i915.perf_stream_paranoid = 0" | sudo tee /etc/sysctl.d/99-intel-gpu.conf
sudo sysctl --system

echo "======================================================================"
echo "Configuração da Intel Graphics concluída!"
echo "Reinicie o computador para aplicar as variáveis e parâmetros do kernel."
echo "======================================================================"
reboot
