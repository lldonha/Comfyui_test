# CÓSMICA DREAD - Setup Completo Plug & Play

**Repositório completo para geração de vídeos de horror com lip sync usando Wan 2.2, AnimateDiff, RIFE e RealESRGAN**

Otimizado para **RTX 4070 12GB VRAM + 64GB RAM**

---

## 📋 Visão Geral

Este repositório contém tudo que você precisa para configurar um sistema completo de geração de vídeos com:

- ✅ **Audio-to-Video com Lip Sync** (Wan 2.2 S2V)
- ✅ **Continuidade Visual** (AnimateDiff + ControlNet + IP-Adapter)
- ✅ **Interpolação de Frames** (RIFE 4.7/4.9)
- ✅ **Upscale 4K** (RealESRGAN)
- ✅ **Integração com n8n** para automação

### Stack Completo

```
Wan 2.2 S2V FP8 (Audio → Video com lip sync nativo)
    ↓
AnimateDiff mm-Stabilized (Movimento suave, menos flickering)
    ↓
IP-Adapter + ControlNet (Consistência de personagens/cenas)
    ↓
RIFE 4.9 (Interpolação 2x-4x frames)
    ↓
RealESRGAN x4plus (Upscale para 4K)
    ↓
Vídeo final 4K com lip sync perfeito
```

---

## 🚀 Quick Start

### Pré-requisitos

- **Hardware**: RTX 4070 12GB (ou superior), 32GB+ RAM
- **Software**:
  - ComfyUI instalado
  - Python 3.10+
  - Git
  - wget (para downloads)
  - 35GB+ espaço em disco livre

### Instalação Automática (Recomendado)

```bash
# 1. Clone este repositório
git clone https://github.com/lldonha/Comfyui_test.git
cd Comfyui_test

# 2. Execute o setup completo (1-3 horas dependendo da conexão)
./scripts/setup_all.sh

# 3. Copie os modelos para seu ComfyUI
cp -r models/* /caminho/do/seu/ComfyUI/models/

# 4. Inicie o ComfyUI otimizado
./scripts/launch_comfyui.sh
```

### Instalação Manual (Passo a Passo)

Se preferir controlar cada etapa:

```bash
# 1. Download modelos Wan 2.2 (15-20GB)
./scripts/download_wan22_models.sh

# 2. Download modelos de continuidade (2-3GB)
./scripts/download_continuity_models.sh

# 3. Download modelos de interpolação/upscale (~100MB)
./scripts/download_interpolation_upscale_models.sh

# 4. Instalar custom nodes (requer COMFYUI_PATH definido)
export COMFYUI_PATH="/caminho/do/seu/ComfyUI"
./scripts/install_custom_nodes.sh
```

---

## 📁 Estrutura do Repositório

```
Comfyui_test/
├── models/                          # Modelos organizados por tipo
│   ├── diffusion_models/           # Wan 2.2 S2V 14B FP8 (~15GB)
│   ├── audio_encoders/             # wav2vec2 para lip sync
│   ├── text_encoders/              # UMT5 XXL FP8
│   ├── vae/                        # Wan 2.1 VAE
│   ├── loras/                      # Lightning LoRA (opcional)
│   ├── animatediff_models/         # Motion modules
│   ├── controlnet/                 # ControlNet Tile, OpenPose
│   ├── ipadapter/                  # IP-Adapter para consistência
│   ├── clip_vision/                # CLIP encoder
│   ├── upscale_models/             # RealESRGAN, 4x-UltraSharp
│   └── checkpoints/                # Modelos SD1.5/SDXL
│
├── workflows/                       # Workflows JSON prontos
│   ├── wan22_s2v_basic.json        # Workflow básico 5s
│   ├── wan22_s2v_60s.json          # Workflow completo 60s
│   ├── upscale_4k.json             # Workflow de upscale
│   └── complete_pipeline.json      # Pipeline end-to-end
│
├── scripts/                         # Scripts de automação
│   ├── setup_all.sh                # Setup master (executa tudo)
│   ├── download_wan22_models.sh    # Download Wan 2.2
│   ├── download_continuity_models.sh
│   ├── download_interpolation_upscale_models.sh
│   ├── install_custom_nodes.sh     # Instalação custom nodes
│   └── launch_comfyui.sh           # Launch otimizado
│
├── n8n_workflows/                   # Workflows n8n para automação
│   └── comfyui_batch_processor.json
│
├── docs/                            # Documentação detalhada
│   ├── models_guide.md             # Guia completo de modelos
│   ├── vram_optimization.md        # Otimizações VRAM
│   ├── workflows_guide.md          # Como usar workflows
│   ├── n8n_integration.md          # Integração com n8n
│   └── troubleshooting.md          # Solução de problemas
│
└── README.md                        # Este arquivo
```

---

## 🎯 Modelos Incluídos

### Core Wan 2.2 (~20GB total)

| Modelo | Tamanho | Localização | Função |
|--------|---------|-------------|--------|
| wan2.2_s2v_14B_fp8_scaled | 15.3 GB | diffusion_models/ | Audio-to-video principal |
| wav2vec2_large_english_fp16 | ~1.2 GB | audio_encoders/ | Lip sync (OBRIGATÓRIO) |
| umt5_xxl_fp8_e4m3fn_scaled | ~2.5 GB | text_encoders/ | Text conditioning |
| wan_2.1_vae | ~800 MB | vae/ | VAE decoder |
| Lightning LoRA (opcional) | ~700 MB | loras/ | Aceleração 4 steps |

### Continuidade (~2GB total)

| Modelo | Função |
|--------|--------|
| mm-Stabilized_high.pth | AnimateDiff (menos flickering) |
| mm_sd_v15_v2.ckpt | AnimateDiff v2 (Motion LoRAs) |
| control_v11f1e_sd15_tile | ControlNet Tile (consistência) |
| control_v11p_sd15_openpose | ControlNet OpenPose (pose) |
| ip-adapter-plus-face_sd15.bin | IP-Adapter facial |
| ip-adapter-plus_sd15.bin | IP-Adapter geral |
| CLIP-ViT-H-14 | CLIP Vision encoder |

### Interpolação & Upscale (~100MB)

| Modelo | Função |
|--------|--------|
| RIFE 4.7/4.9 | Frame interpolation 2x-4x |
| RealESRGAN_x4plus | Upscale 4K (preserva grain) |
| RealESRGAN_x2plus | Upscale 2K moderado |

---

## ⚙️ Configuração VRAM (RTX 4070 12GB)

### Perfil 1: Video Generation (RECOMENDADO)

```bash
python main.py \
    --lowvram \
    --bf16-unet \
    --fp16-vae \
    --use-pytorch-cross-attention \
    --async-offload \
    --reserve-vram 2.0 \
    --preview-method none
```

**Uso**: Wan 2.2, geração de vídeo
**VRAM Peak**: ~11-12GB

### Perfil 2: Image Generation

```bash
python main.py \
    --normalvram \
    --fp16-vae \
    --use-pytorch-cross-attention \
    --fast \
    --reserve-vram 1.5
```

**Uso**: SDXL, SD1.5, geração de imagens de referência

---

## 📊 Performance Esperada (RTX 4070 12GB)

| Tarefa | Resolução | Tempo | VRAM |
|--------|-----------|-------|------|
| Wan 2.2 (5s, 77 frames) | 480p | 5-10 min | 11-12GB |
| Wan 2.2 com Lightning LoRA | 480p | 2-3 min | 10-12GB |
| Wan 2.2 (60s, 960 frames) | 480p | 30-40 min | 11-12GB |
| RIFE 2x (100 frames) | 720p | 2-3 min | 3-5GB |
| RealESRGAN 4x (100 frames) | 1080p→4K | 8-12 min | 10-12GB |

---

## 🎨 Configurações Horror-Specific

### Prompts Otimizados

```
"The video is shot from a handheld phone camera perspective. A shadowy figure
stands motionless in an abandoned corridor. The flashlight beam flickers,
creating harsh shadows that dance across cracked walls. The camera shakes
slightly with nervous breathing. Lens flare from the weak light source,
grainy low-light footage, early 2010s phone camera quality, washed out colors,
smartphone footage"
```

### Elementos Atmosféricos

- **Iluminação**: "harsh shadows", "flickering light", "dramatic backlighting"
- **Câmera**: "handheld shaky cam", "slow dolly-in", "dutch angle"
- **Atmosfera**: "torrential rain", "heavy fog", "darkness", "dim lighting"

---

## 🐛 Problemas Comuns

### OOM Errors (Out of Memory)

**Solução**:
1. Use perfil Video Generation: `--lowvram --bf16-unet`
2. Reduza resolução: 960x540 → 720x405
3. Feche Discord/browser (hardware accel usa VRAM)

### Audio Sync Issues

**Solução**:
1. Áudio limpo 16kHz
2. Separe vocais de música (UVR5)
3. Verifique wav2vec2 encoder carregado

---

## 📝 Licença

Este repositório é fornecido como está, para fins educacionais e de pesquisa.

---

**CÓSMICA DREAD** - Geração de Vídeos com IA de Alta Qualidade 🎬👻
