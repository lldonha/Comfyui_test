#!/bin/bash

# CÓSMICA DREAD - Script de Download Modelos Wan 2.2
# Este script faz download de todos os modelos necessários para Wan 2.2 S2V

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

echo "==================================="
echo "CÓSMICA DREAD - Wan 2.2 Model Setup"
echo "==================================="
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

    # Criar diretório se não existir
    mkdir -p "$(dirname "$output")"

    # Download com retry (3 tentativas)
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

# 1. DIFFUSION MODEL - Wan 2.2 S2V 14B FP8 (15.3 GB)
echo "=== 1/5 Diffusion Model (15.3 GB - isso vai demorar) ==="
download_file \
    "https://huggingface.co/Comfy-Org/Wan_2.2_ComfyUI_Repackaged/resolve/main/split_files/diffusion_models/wan2.2_s2v_14B_fp8_scaled.safetensors" \
    "$PROJECT_DIR/models/diffusion_models/wan2.2_s2v_14B_fp8_scaled.safetensors" \
    "Wan 2.2 S2V 14B FP8 Scaled"

# 2. AUDIO ENCODER - wav2vec2 (OBRIGATÓRIO para lip sync)
echo "=== 2/5 Audio Encoder ==="
download_file \
    "https://huggingface.co/Wan-AI/Wan2.2-S2V-14B/resolve/main/wav2vec2_large_english_fp16.safetensors" \
    "$PROJECT_DIR/models/audio_encoders/wav2vec2_large_english_fp16.safetensors" \
    "Wav2Vec2 Large English FP16"

# 3. TEXT ENCODER - UMT5 XXL FP8
echo "=== 3/5 Text Encoder ==="
download_file \
    "https://huggingface.co/Comfy-Org/Wan_2.2_ComfyUI_Repackaged/resolve/main/split_files/text_encoders/umt5_xxl_fp8_e4m3fn_scaled.safetensors" \
    "$PROJECT_DIR/models/text_encoders/umt5_xxl_fp8_e4m3fn_scaled.safetensors" \
    "UMT5 XXL FP8"

# 4. VAE - Wan 2.1 VAE
echo "=== 4/5 VAE ==="
download_file \
    "https://huggingface.co/Comfy-Org/Wan_2.2_ComfyUI_Repackaged/resolve/main/split_files/vae/wan_2.1_vae.safetensors" \
    "$PROJECT_DIR/models/vae/wan_2.1_vae.safetensors" \
    "Wan 2.1 VAE"

# 5. LIGHTNING LORA (OPCIONAL - Aceleração 4x)
echo "=== 5/5 Lightning LoRA (Opcional - 4 steps rápidos) ==="
read -p "Deseja baixar o Lightning LoRA para geração 5x mais rápida? (s/N): " response
if [[ "$response" =~ ^[Ss]$ ]]; then
    download_file \
        "https://huggingface.co/Kijai/WanVideo_comfy/resolve/main/wan2.2_t2v_lightx2v_4steps_lora_v1.1_high_noise.safetensors" \
        "$PROJECT_DIR/models/loras/wan2.2_t2v_lightx2v_4steps_lora_v1.1_high_noise.safetensors" \
        "Wan 2.2 Lightning LoRA 4 Steps"
else
    echo "Pulando Lightning LoRA"
fi

echo ""
echo "==================================="
echo -e "${GREEN}✓ Download dos modelos Wan 2.2 completo!${NC}"
echo "==================================="
echo ""
echo "Próximos passos:"
echo "1. Execute: ./scripts/download_continuity_models.sh"
echo "2. Execute: ./scripts/download_interpolation_upscale_models.sh"
echo "3. Configure os custom nodes"
echo ""
