# Modelos - CÓSMICA DREAD

Esta pasta contém todos os modelos necessários para o stack completo.

---

## 📁 Estrutura de Pastas

```
models/
├── diffusion_models/      # Modelo principal Wan 2.2 (15GB)
├── audio_encoders/        # Wav2Vec2 para lip sync (OBRIGATÓRIO)
├── text_encoders/         # UMT5 para text conditioning
├── vae/                   # VAE decoder
├── loras/                 # Lightning LoRA e outros
├── animatediff_models/    # Motion modules
├── controlnet/            # ControlNet Tile, OpenPose
├── ipadapter/             # IP-Adapter para consistência
├── clip_vision/           # CLIP encoder para IP-Adapter
├── upscale_models/        # RealESRGAN, 4x-UltraSharp
└── checkpoints/           # Modelos SD1.5/SDXL (opcional)
```

---

## 📥 Download dos Modelos

### Automático (Recomendado)

```bash
# Download completo (~20-25GB)
./scripts/setup_all.sh

# Ou individual:
./scripts/download_wan22_models.sh
./scripts/download_continuity_models.sh
./scripts/download_interpolation_upscale_models.sh
```

### Manual

Se precisar baixar manualmente, veja links em:
`docs/models_guide.md`

---

## 📊 Tamanhos e Requisitos

### Core Wan 2.2 (~20GB)

| Modelo | Tamanho | Obrigatório |
|--------|---------|-------------|
| wan2.2_s2v_14B_fp8_scaled.safetensors | 15.3 GB | ✅ Sim |
| wav2vec2_large_english_fp16.safetensors | ~1.2 GB | ✅ Sim (lip sync) |
| umt5_xxl_fp8_e4m3fn_scaled.safetensors | ~2.5 GB | ✅ Sim |
| wan_2.1_vae.safetensors | ~800 MB | ✅ Sim |
| Lightning LoRA | ~700 MB | ⚠️ Opcional |

### Continuidade (~2GB)

| Modelo | Tamanho | Obrigatório |
|--------|---------|-------------|
| mm-Stabilized_high.pth | ~1.7 GB | ✅ Recomendado |
| control_v11f1e_sd15_tile.pth | ~1.4 GB | ⚠️ Opcional |
| ip-adapter-plus-face_sd15.bin | ~100 MB | ⚠️ Opcional |
| CLIP-ViT-H-14.safetensors | ~2.5 GB | ✅ Se usar IP-Adapter |

### Upscale (~100MB)

| Modelo | Tamanho | Obrigatório |
|--------|---------|-------------|
| RealESRGAN_x4plus.pth | 67 MB | ✅ Recomendado |
| RealESRGAN_x2plus.pth | 67 MB | ⚠️ Opcional |

**RIFE models**: Auto-download pelo custom node

---

## 🔄 Copiar para ComfyUI

Após download, copie para sua instalação ComfyUI:

```bash
cp -r models/* /caminho/do/seu/ComfyUI/models/
```

Ou crie symlinks (mais eficiente):

```bash
ln -s $(pwd)/models/diffusion_models/* /caminho/do/ComfyUI/models/diffusion_models/
ln -s $(pwd)/models/audio_encoders/* /caminho/do/ComfyUI/models/audio_encoders/
# ... repetir para outras pastas
```

---

## ✅ Verificar Instalação

```bash
# Listar modelos instalados
ls -lh models/*/

# Verificar tamanho total
du -sh models/
```

Esperado: **~20-25GB total** (sem checkpoints SD1.5/SDXL)

---

## 🎯 Modelos Opcionais

### Para Qualidade Extra

- **4x-UltraSharp**: Melhor upscale community
  - Download: https://openmodeldb.info/
  - Pasta: `upscale_models/`

### Para Maior Velocidade

- **Wan 2.2 GGUF Q5**: Modelo quantizado
  - Download: https://huggingface.co/QuantStack/Wan2.2-T2V-A14B-GGUF
  - Pasta: `unet/` (criar se não existir)

### Para Versatilidade

- **SD1.5 Realistic Vision v5.1**: Imagens de referência realistas
- **SDXL Base**: Maior qualidade de imagens
- **FLUX Q5 GGUF**: Melhor gerador de imagens (requer GGUF node)

---

## 🔧 Troubleshooting

### Modelo não aparece no ComfyUI

1. Verificar localização correta
2. Verificar extensão do arquivo (.safetensors, .pth, .bin)
3. Reiniciar ComfyUI
4. Check console para erros de carregamento

### Download corrompido

Se um modelo não carrega:

```bash
# Re-download específico
./scripts/download_wan22_models.sh
# Script detecta arquivo existente e oferece re-download
```

### Espaço em disco insuficiente

Mínimo necessário:
- **Core Wan 2.2**: 20GB
- **Com continuidade**: 22GB
- **Completo**: 25GB
- **Recomendado**: 35GB+ (margem para outputs)

---

## 📝 Notas

- Modelos são versionados externamente (HuggingFace, GitHub)
- Esta pasta não faz commit dos modelos (muito grandes)
- Scripts de download garantem versões corretas
- `.gitignore` configurado para ignorar modelos

---

**Modelos prontos para uso! 🚀**
