#!/bin/bash

# CÓSMICA DREAD - Script de Download Modelos de Interpolação e Upscale
# RIFE para frame interpolation e RealESRGAN para upscale 4K

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

echo "============================================="
echo "CÓSMICA DREAD - Interpolation & Upscale Models"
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

# ===== RIFE MODELS (Frame Interpolation) =====
echo "=== RIFE Frame Interpolation Models ==="
echo ""
echo "NOTA: Os modelos RIFE geralmente são auto-baixados pelo custom node"
echo "ComfyUI-Frame-Interpolation, mas podemos fazer download manual se preferir."
echo ""

read -p "Deseja fazer download manual dos modelos RIFE? (s/N): " response
if [[ "$response" =~ ^[Ss]$ ]]; then
    # RIFE models são pequenos (~21MB cada)
    echo "1/2 - RIFE 4.7"
    download_file \
        "https://github.com/hzwer/Practical-RIFE/releases/download/4.7/flownet-v4.7.pkl" \
        "$PROJECT_DIR/models/rife/flownet-v4.7.pkl" \
        "RIFE 4.7"

    echo "2/2 - RIFE 4.9"
    download_file \
        "https://github.com/hzwer/Practical-RIFE/releases/download/4.9/flownet-v4.9.pkl" \
        "$PROJECT_DIR/models/rife/flownet-v4.9.pkl" \
        "RIFE 4.9"
else
    echo "Pulando download manual - RIFE será auto-baixado pelo custom node"
fi

# ===== REALESRGAN MODELS (Upscale) =====
echo ""
echo "=== RealESRGAN Upscale Models ==="
echo ""

# 1. RealESRGAN x4plus (RECOMENDADO para realista)
echo "1/3 - RealESRGAN x4plus (RECOMENDADO)"
download_file \
    "https://github.com/xinntao/Real-ESRGAN/releases/download/v0.1.0/RealESRGAN_x4plus.pth" \
    "$PROJECT_DIR/models/upscale_models/RealESRGAN_x4plus.pth" \
    "RealESRGAN x4plus (preserva grain natural)"

# 2. RealESRGAN x2plus (Moderate upscale)
echo "2/3 - RealESRGAN x2plus"
read -p "Deseja baixar RealESRGAN x2plus para upscale moderado? (s/N): " response
if [[ "$response" =~ ^[Ss]$ ]]; then
    download_file \
        "https://github.com/xinntao/Real-ESRGAN/releases/download/v0.2.1/RealESRGAN_x2plus.pth" \
        "$PROJECT_DIR/models/upscale_models/RealESRGAN_x2plus.pth" \
        "RealESRGAN x2plus"
else
    echo "Pulando RealESRGAN x2plus"
fi

# 3. 4x-UltraSharp (Alternativa community)
echo "3/3 - 4x-UltraSharp (Community Model)"
echo "NOTA: Este modelo precisa ser baixado manualmente de:"
echo "https://openmodeldb.info/"
echo "Procure por '4x-UltraSharp' e coloque em: models/upscale_models/"
echo ""

echo ""
echo "============================================="
echo -e "${GREEN}✓ Download dos modelos de interpolação/upscale completo!${NC}"
echo "============================================="
echo ""
echo "Modelos instalados:"
echo "  - RealESRGAN x4plus (4x upscale, preserva grain)"
echo "  - RIFE será gerenciado pelo custom node"
echo ""
echo "Para 4x-UltraSharp (opcional):"
echo "  1. Acesse: https://openmodeldb.info/"
echo "  2. Busque: 4x-UltraSharp"
echo "  3. Download e coloque em: models/upscale_models/"
echo ""
echo "Próximo passo: Instalar custom nodes"
echo "  ./scripts/install_custom_nodes.sh"
echo ""
