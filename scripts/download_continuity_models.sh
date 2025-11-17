#!/bin/bash

# CÓSMICA DREAD - Script de Download Modelos de Continuidade
# AnimateDiff, ControlNet, IP-Adapter para consistência visual

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

echo "============================================="
echo "CÓSMICA DREAD - Continuity Models Setup"
echo "============================================="
echo ""

# Cores para output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Função para download com retry
download_file() {
    local url=$1
    local output=$2
    local desc=$3

    echo -e "${YELLOW}Downloading: $desc${NC}"
    echo "URL: $url"
    echo "Destino: $output"
    echo ""

    mkdir -p "$(dirname "$output")"

    for i in {1..3}; do
        if wget -c "$url" -O "$output"; then
            echo -e "${GREEN}✓ Download completo: $desc${NC}"
            echo ""
            return 0
        else
            echo "Tentativa $i falhou, tentando novamente..."
            sleep 2
        fi
    done

    echo "ERRO: Falha no download após 3 tentativas: $desc"
    return 1
}

# ===== ANIMATEDIFF MODELS =====
echo "=== AnimateDiff Motion Modules ==="
echo ""

# 1. AnimateDiff mm-Stabilized_high (RECOMENDADO para Horror)
echo "1/7 - AnimateDiff Stabilized High"
download_file \
    "https://huggingface.co/manshoety/AD_Stabilized_Motion/resolve/main/mm-Stabilized_high.pth" \
    "$PROJECT_DIR/models/animatediff_models/mm-Stabilized_high.pth" \
    "AnimateDiff Stabilized High (menos flickering)"

# 2. AnimateDiff v2
echo "2/7 - AnimateDiff v2"
download_file \
    "https://huggingface.co/guoyww/animatediff/resolve/main/mm_sd_v15_v2.ckpt" \
    "$PROJECT_DIR/models/animatediff_models/mm_sd_v15_v2.ckpt" \
    "AnimateDiff SD1.5 v2"

# ===== CONTROLNET MODELS =====
echo ""
echo "=== ControlNet Models ==="
echo ""

# 3. ControlNet Tile (Consistência espacial)
echo "3/7 - ControlNet Tile"
download_file \
    "https://huggingface.co/lllyasviel/ControlNet-v1-1/resolve/main/control_v11f1e_sd15_tile.pth" \
    "$PROJECT_DIR/models/controlnet/control_v11f1e_sd15_tile.pth" \
    "ControlNet Tile SD1.5"

# 4. ControlNet OpenPose (Opcional - controle de pose)
echo "4/7 - ControlNet OpenPose"
read -p "Deseja baixar ControlNet OpenPose para controle de pose? (s/N): " response
if [[ "$response" =~ ^[Ss]$ ]]; then
    download_file \
        "https://huggingface.co/lllyasviel/ControlNet-v1-1/resolve/main/control_v11p_sd15_openpose.pth" \
        "$PROJECT_DIR/models/controlnet/control_v11p_sd15_openpose.pth" \
        "ControlNet OpenPose SD1.5"
else
    echo "Pulando ControlNet OpenPose"
fi

# ===== IP-ADAPTER MODELS =====
echo ""
echo "=== IP-Adapter Models (Identidade de Personagens) ==="
echo ""

# 5. IP-Adapter Plus Face (ESSENCIAL)
echo "5/7 - IP-Adapter Plus Face"
download_file \
    "https://huggingface.co/h94/IP-Adapter/resolve/main/models/ip-adapter-plus-face_sd15.bin" \
    "$PROJECT_DIR/models/ipadapter/ip-adapter-plus-face_sd15.bin" \
    "IP-Adapter Plus Face SD1.5"

# 6. IP-Adapter Plus
echo "6/7 - IP-Adapter Plus"
download_file \
    "https://huggingface.co/h94/IP-Adapter/resolve/main/models/ip-adapter-plus_sd15.bin" \
    "$PROJECT_DIR/models/ipadapter/ip-adapter-plus_sd15.bin" \
    "IP-Adapter Plus SD1.5"

# 7. CLIP Vision Encoder (OBRIGATÓRIO para IP-Adapter)
echo "7/7 - CLIP Vision Encoder"
download_file \
    "https://huggingface.co/h94/IP-Adapter/resolve/main/models/image_encoder/model.safetensors" \
    "$PROJECT_DIR/models/clip_vision/CLIP-ViT-H-14-laion2B-s32B-b79K.safetensors" \
    "CLIP ViT-H-14"

echo ""
echo "============================================="
echo -e "${GREEN}✓ Download dos modelos de continuidade completo!${NC}"
echo "============================================="
echo ""
echo "Modelos instalados:"
echo "  - AnimateDiff mm-Stabilized_high (menos flickering para horror)"
echo "  - AnimateDiff v2 (Motion LoRAs support)"
echo "  - ControlNet Tile (consistência visual)"
echo "  - IP-Adapter Plus Face (identidade facial)"
echo "  - IP-Adapter Plus (patch embeddings)"
echo "  - CLIP Vision (encoder para IP-Adapter)"
echo ""
echo "Próximo passo: ./scripts/download_interpolation_upscale_models.sh"
echo ""
