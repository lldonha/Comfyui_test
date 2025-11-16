# QUICKSTART - CÓSMICA DREAD

**Setup rápido em 4 passos para começar a gerar vídeos com lip sync HOJE!**

---

## ⚡ Setup Express (10 minutos + download)

### 1️⃣ Clone e Execute Setup

```bash
# Clone o repositório
git clone https://github.com/lldonha/Comfyui_test.git
cd Comfyui_test

# Execute setup automático (1-3 horas de download)
./scripts/setup_all.sh
```

> ☕ Tempo para um café (ou vários)! O script baixa ~20-25GB de modelos.

---

### 2️⃣ Copie Modelos para ComfyUI

```bash
# Substitua pelo caminho da sua instalação
export COMFYUI_PATH="/caminho/do/seu/ComfyUI"

# Copie todos os modelos
cp -r models/* $COMFYUI_PATH/models/

# OU use symlinks (mais eficiente):
ln -s $(pwd)/models/diffusion_models/* $COMFYUI_PATH/models/diffusion_models/
ln -s $(pwd)/models/audio_encoders/* $COMFYUI_PATH/models/audio_encoders/
ln -s $(pwd)/models/text_encoders/* $COMFYUI_PATH/models/text_encoders/
ln -s $(pwd)/models/vae/* $COMFYUI_PATH/models/vae/
ln -s $(pwd)/models/animatediff_models/* $COMFYUI_PATH/models/animatediff_models/
ln -s $(pwd)/models/upscale_models/* $COMFYUI_PATH/models/upscale_models/
```

---

### 3️⃣ Inicie ComfyUI Otimizado

```bash
# Inicia com configurações otimizadas para RTX 4070 12GB
./scripts/launch_comfyui.sh

# Selecione opção 1: Video Generation
```

ComfyUI abrirá em: **http://localhost:8188**

---

### 4️⃣ Primeiro Vídeo de Teste

1. **Abra o ComfyUI** no navegador
2. **Baixe workflow de exemplo** (temporário até workflows estarem prontos):
   - Acesse: https://docs.comfy.org/tutorials/video/wan/wan2-2-s2v
   - Baixe o workflow JSON
3. **Carregue no ComfyUI**: Load → Selecionar arquivo
4. **Configure inputs**:
   - **Imagem**: Upload uma foto de rosto (512x512 recomendado)
   - **Áudio**: Upload áudio curto (5-10 segundos, .wav 16kHz)
5. **Queue Prompt** e aguarde!

**Resultado**: Vídeo 480p com lip sync em 5-10 minutos!

---

## 🎯 Próximos Passos

### Geração de Vídeos Longos (60s)

```bash
# Usar workflow com extensões
# 1. Prepare áudio de 60s limpo (vocais separados)
# 2. Use workflow com 13 nós S2V Extend
# 3. Tempo estimado: 30-40 min com Lightning LoRA
```

### Upscale para 4K

```bash
# Após gerar vídeo 480p
# 1. Carregue workflow de upscale
# 2. Input: vídeo gerado
# 3. Output: 4K em ~8-12 minutos
```

### Interpolação (24fps → 48fps)

```bash
# Para movimento mais suave
# 1. Use workflow com RIFE 2x
# 2. Adiciona frames intermediários
# 3. Tempo: +2-3 minutos
```

---

## 🔧 Verificações Rápidas

### ✅ Tudo instalado corretamente?

```bash
# Verificar modelos
ls -lh models/*/

# Verificar custom nodes
ls -1 $COMFYUI_PATH/custom_nodes/

# Verificar CUDA
python -c "import torch; print('CUDA:', torch.cuda.is_available())"
```

### ❌ Problemas?

**OOM Error (falta VRAM)**:
```bash
# Reduza resolução para 720x405 no workflow
# Ou use GGUF Q5 (menor):
./scripts/download_wan22_models.sh  # Selecione opção GGUF
```

**Áudio não sincroniza**:
```bash
# Converta para 16kHz:
ffmpeg -i input.mp3 -ar 16000 output.wav

# Separe vocais:
# Use UVR5 (Ultimate Vocal Remover) ou similar
```

**Lento demais**:
```bash
# Ative Lightning LoRA (4 steps em vez de 20)
# Download:
./scripts/download_wan22_models.sh  # Responda 's' para Lightning
```

---

## 📚 Documentação Completa

- **README Principal**: `README.md`
- **Troubleshooting**: `docs/troubleshooting.md`
- **Integração n8n**: `docs/n8n_integration.md`
- **Workflows**: `workflows/README.md`

---

## 🎬 Exemplo de Prompt Horror

```
"The video is shot from a handheld phone camera perspective.
A shadowy figure stands motionless in an abandoned corridor.
The flashlight beam flickers, creating harsh shadows that dance
across cracked walls. The camera shakes slightly with nervous
breathing. Lens flare from the weak light source, grainy low-light
footage, early 2010s phone camera quality, washed out colors,
smartphone footage"
```

**CFG**: 3-5 (baixo para cenas escuras)
**Steps**: 20 (ou 4 com Lightning LoRA)
**Resolution**: 960×540 → upscale 4K depois

---

## ⏱️ Tempos Esperados (RTX 4070 12GB)

| Tarefa | Tempo |
|--------|-------|
| 5s video (480p) | 5-10 min |
| 5s video com Lightning LoRA | 2-3 min |
| 60s video (480p) | 30-40 min |
| Upscale 480p→4K (60s) | 20-30 min |
| RIFE interpolation 2x (60s) | 10-15 min |
| **Pipeline completo 60s 4K** | **~60-90 min** |

---

## 🚀 Performance Tips

1. **Feche Discord/Chrome** antes de gerar (libera VRAM)
2. **Use Lightning LoRA** para drafts rápidos
3. **Processe upscale separado** (não junto com geração)
4. **Batch processing**: Use n8n para automação
5. **Monitor GPU**: `nvidia-smi` para verificar uso

---

## 💡 Dicas de Produção

### Áudio
- ✅ 16kHz WAV limpo
- ✅ Vocais separados de música
- ✅ Sem ruído de fundo
- ❌ Evite MP3 comprimido

### Imagem de Referência
- ✅ 512×512 ou maior
- ✅ Rosto bem iluminado
- ✅ Frontal ou 3/4
- ❌ Evite ângulos extremos

### Prompts
- ✅ Descritivo e cinematográfico
- ✅ Mencione tipo de câmera
- ✅ Iluminação e atmosfera
- ✅ Movimento de câmera

---

**Pronto! Comece a criar vídeos incríveis! 🎬👻**

Dúvidas? Veja `docs/troubleshooting.md`
