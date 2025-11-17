#!/bin/bash

# CÓSMICA DREAD - Script de Launch Otimizado ComfyUI
# Configuração otimizada para RTX 4070 12GB + 64GB RAM

set -e

# Cores para output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo "============================================="
echo "CÓSMICA DREAD - ComfyUI Launch"
echo "Otimizado para RTX 4070 12GB VRAM"
echo "============================================="
echo ""

# Detectar diretório do ComfyUI
if [ -z "$COMFYUI_PATH" ]; then
    echo -e "${YELLOW}COMFYUI_PATH não definido.${NC}"
    echo "Por favor, informe o caminho completo da instalação do ComfyUI:"
    read -p "Caminho do ComfyUI: " COMFYUI_PATH
fi

# Verificar se o diretório existe
if [ ! -d "$COMFYUI_PATH" ]; then
    echo -e "${RED}ERRO: Diretório $COMFYUI_PATH não encontrado!${NC}"
    exit 1
fi

cd "$COMFYUI_PATH"

echo -e "${GREEN}✓ ComfyUI encontrado: $COMFYUI_PATH${NC}"
echo ""

# Menu de seleção de perfil
echo "Selecione o perfil de execução:"
echo ""
echo "1) VIDEO GENERATION (Wan 2.2) - RECOMENDADO para geração de vídeo"
echo "   - Low VRAM mode"
echo "   - BF16 UNet + FP16 VAE"
echo "   - Async offload"
echo "   - Reserve 2GB VRAM"
echo ""
echo "2) IMAGE GENERATION (SDXL/SD1.5) - Para gerar imagens de referência"
echo "   - Normal VRAM mode"
echo "   - FP16 VAE"
echo "   - Fast mode"
echo ""
echo "3) FLUX (Q5 GGUF) - Para usar modelos FLUX"
echo "   - Low VRAM mode"
echo "   - FP8 UNet"
echo "   - FP16 VAE"
echo ""
echo "4) CUSTOM - Digite seus próprios argumentos"
echo ""

read -p "Escolha (1-4): " profile

case $profile in
    1)
        echo ""
        echo -e "${GREEN}Iniciando ComfyUI em modo VIDEO GENERATION${NC}"
        echo "Configuração: Low VRAM, BF16 UNet, FP16 VAE, Async Offload"
        echo ""
        python main.py \
            --lowvram \
            --bf16-unet \
            --fp16-vae \
            --use-pytorch-cross-attention \
            --async-offload \
            --reserve-vram 2.0 \
            --preview-method none
        ;;
    2)
        echo ""
        echo -e "${GREEN}Iniciando ComfyUI em modo IMAGE GENERATION${NC}"
        echo "Configuração: Normal VRAM, FP16 VAE, Fast mode"
        echo ""
        python main.py \
            --normalvram \
            --fp16-vae \
            --use-pytorch-cross-attention \
            --fast \
            --reserve-vram 1.5
        ;;
    3)
        echo ""
        echo -e "${GREEN}Iniciando ComfyUI em modo FLUX${NC}"
        echo "Configuração: Low VRAM, FP8 UNet, FP16 VAE"
        echo ""
        python main.py \
            --lowvram \
            --fp8-e4m3fn-unet \
            --fp16-vae \
            --use-pytorch-cross-attention \
            --fast
        ;;
    4)
        echo ""
        echo "Digite os argumentos personalizados para python main.py:"
        read -p "Argumentos: " custom_args
        echo ""
        echo -e "${GREEN}Iniciando ComfyUI com argumentos personalizados${NC}"
        echo "python main.py $custom_args"
        echo ""
        python main.py $custom_args
        ;;
    *)
        echo -e "${RED}Opção inválida!${NC}"
        exit 1
        ;;
esac
