#!/bin/bash

# CÓSMICA DREAD - Setup Completo Master Script
# Executa todos os scripts de setup em sequência

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Cores para output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

clear

echo -e "${BLUE}"
cat << "EOF"
╔═══════════════════════════════════════════════════════════╗
║                                                           ║
║              CÓSMICA DREAD - SETUP COMPLETO               ║
║                                                           ║
║     Configuração Plug & Play para Geração de Vídeos      ║
║          com Lip Sync - RTX 4070 12GB Otimizado          ║
║                                                           ║
╚═══════════════════════════════════════════════════════════╝
EOF
echo -e "${NC}"
echo ""

# Verificar espaço em disco
echo "Verificando espaço em disco..."
available_space=$(df -BG . | tail -1 | awk '{print $4}' | sed 's/G//')
echo "Espaço disponível: ${available_space}GB"
echo ""

if [ "$available_space" -lt 35 ]; then
    echo -e "${RED}AVISO: Espaço em disco pode ser insuficiente!${NC}"
    echo "Recomendado: 35GB+ livres (você tem ${available_space}GB)"
    read -p "Deseja continuar mesmo assim? (s/N): " continue_anyway
    if [[ ! "$continue_anyway" =~ ^[Ss]$ ]]; then
        echo "Setup cancelado."
        exit 1
    fi
fi

echo -e "${GREEN}✓ Espaço em disco OK${NC}"
echo ""

# Resumo do que será instalado
echo "Este script irá:"
echo "  1. Baixar modelos Wan 2.2 (~15-20GB)"
echo "  2. Baixar modelos de continuidade (~2-3GB)"
echo "  3. Baixar modelos de interpolação/upscale (~100MB)"
echo "  4. Instalar custom nodes do ComfyUI"
echo ""
echo "Total estimado: ~20-25GB de download"
echo "Tempo estimado: 1-3 horas (dependendo da conexão)"
echo ""

read -p "Deseja continuar com o setup completo? (s/N): " confirm
if [[ ! "$confirm" =~ ^[Ss]$ ]]; then
    echo "Setup cancelado."
    exit 0
fi

echo ""
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}ETAPA 1/4: Download Modelos Wan 2.2 (15-20GB)${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo ""

chmod +x "$SCRIPT_DIR/download_wan22_models.sh"
"$SCRIPT_DIR/download_wan22_models.sh"

echo ""
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}ETAPA 2/4: Download Modelos de Continuidade (2-3GB)${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo ""

chmod +x "$SCRIPT_DIR/download_continuity_models.sh"
"$SCRIPT_DIR/download_continuity_models.sh"

echo ""
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}ETAPA 3/4: Download Modelos Interpolação/Upscale (~100MB)${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo ""

chmod +x "$SCRIPT_DIR/download_interpolation_upscale_models.sh"
"$SCRIPT_DIR/download_interpolation_upscale_models.sh"

echo ""
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}ETAPA 4/4: Instalação Custom Nodes${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo ""

chmod +x "$SCRIPT_DIR/install_custom_nodes.sh"
"$SCRIPT_DIR/install_custom_nodes.sh"

# Resumo final
echo ""
echo -e "${GREEN}"
cat << "EOF"
╔═══════════════════════════════════════════════════════════╗
║                                                           ║
║              ✓ SETUP COMPLETO COM SUCESSO!                ║
║                                                           ║
╚═══════════════════════════════════════════════════════════╝
EOF
echo -e "${NC}"
echo ""
echo "Modelos instalados em: $(dirname "$SCRIPT_DIR")/models/"
echo ""
echo "Próximos passos:"
echo ""
echo "1. Copie os modelos para seu ComfyUI:"
echo "   cp -r $(dirname "$SCRIPT_DIR")/models/* /caminho/do/seu/ComfyUI/models/"
echo ""
echo "2. Inicie o ComfyUI com configurações otimizadas:"
echo "   ./scripts/launch_comfyui.sh"
echo ""
echo "3. Carregue um workflow de exemplo:"
echo "   Workflows disponíveis em: $(dirname "$SCRIPT_DIR")/workflows/"
echo ""
echo "4. Para integração com n8n:"
echo "   Veja: $(dirname "$SCRIPT_DIR")/docs/n8n_integration.md"
echo ""
echo -e "${YELLOW}IMPORTANTE: Leia o README.md para instruções detalhadas!${NC}"
echo ""
