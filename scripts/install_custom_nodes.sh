#!/bin/bash

# CÓSMICA DREAD - Script de Instalação de Custom Nodes
# Instala todos os custom nodes essenciais para o workflow

set -e

# Cores para output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo "============================================="
echo "CÓSMICA DREAD - Custom Nodes Installation"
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

CUSTOM_NODES_DIR="$COMFYUI_PATH/custom_nodes"

# Verificar se custom_nodes existe
if [ ! -d "$CUSTOM_NODES_DIR" ]; then
    echo -e "${RED}ERRO: $CUSTOM_NODES_DIR não encontrado!${NC}"
    echo "Certifique-se de que você informou o caminho correto do ComfyUI."
    exit 1
fi

echo -e "${GREEN}✓ ComfyUI encontrado: $COMFYUI_PATH${NC}"
echo ""

cd "$CUSTOM_NODES_DIR"

# Array de custom nodes para instalar
declare -A NODES=(
    ["ComfyUI-VideoHelperSuite"]="https://github.com/Kosinkadink/ComfyUI-VideoHelperSuite.git"
    ["ComfyUI-WanVideoWrapper"]="https://github.com/kijai/ComfyUI-WanVideoWrapper.git"
    ["ComfyUI-Frame-Interpolation"]="https://github.com/Fannovel16/ComfyUI-Frame-Interpolation.git"
    ["ComfyUI-VideoUpscale_WithModel"]="https://github.com/ShmuelRonen/ComfyUI-VideoUpscale_WithModel.git"
    ["ComfyUI-AnimateDiff-Evolved"]="https://github.com/Kosinkadink/ComfyUI-AnimateDiff-Evolved.git"
    ["ComfyUI_IPAdapter_plus"]="https://github.com/cubiq/ComfyUI_IPAdapter_plus.git"
    ["ComfyUI-GGUF"]="https://github.com/city96/ComfyUI-GGUF.git"
)

# Contador
total=${#NODES[@]}
current=0

# Instalar cada node
for node_name in "${!NODES[@]}"; do
    current=$((current + 1))
    echo ""
    echo "=== [$current/$total] Instalando: $node_name ==="

    if [ -d "$node_name" ]; then
        echo -e "${YELLOW}⚠ $node_name já existe. Atualizando...${NC}"
        cd "$node_name"
        git pull
        cd ..
    else
        echo "Clonando repositório..."
        git clone "${NODES[$node_name]}"
    fi

    # Instalar dependências se requirements.txt existir
    if [ -f "$node_name/requirements.txt" ]; then
        echo "Instalando dependências Python..."
        cd "$node_name"
        pip install -r requirements.txt
        cd ..
    fi

    # Executar install.py se existir
    if [ -f "$node_name/install.py" ]; then
        echo "Executando install.py..."
        cd "$node_name"
        python install.py
        cd ..
    fi

    echo -e "${GREEN}✓ $node_name instalado${NC}"
done

echo ""
echo "============================================="
echo -e "${GREEN}✓ Todos os custom nodes foram instalados!${NC}"
echo "============================================="
echo ""
echo "Custom Nodes Instalados:"
echo "  1. ComfyUI-VideoHelperSuite - Combinação de vídeo/áudio"
echo "  2. ComfyUI-WanVideoWrapper - Wrapper otimizado Wan 2.2"
echo "  3. ComfyUI-Frame-Interpolation - RIFE interpolation"
echo "  4. ComfyUI-VideoUpscale_WithModel - Upscale eficiente"
echo "  5. ComfyUI-AnimateDiff-Evolved - Motion modules"
echo "  6. ComfyUI_IPAdapter_plus - Consistência de personagens"
echo "  7. ComfyUI-GGUF - Suporte para modelos GGUF"
echo ""
echo "IMPORTANTE: Reinicie o ComfyUI para carregar os novos nodes!"
echo ""
echo "Próximo passo: Configurar workflows"
echo ""
