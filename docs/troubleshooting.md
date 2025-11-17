# Troubleshooting - CÓSMICA DREAD

Soluções para problemas comuns durante setup e uso.

---

## 🚨 Problemas de Instalação

### Scripts não executam (Permission Denied)

**Erro:**
```bash
bash: ./scripts/setup_all.sh: Permission denied
```

**Solução:**
```bash
chmod +x scripts/*.sh
./scripts/setup_all.sh
```

---

### wget não encontrado

**Erro:**
```
wget: command not found
```

**Solução (Ubuntu/Debian):**
```bash
sudo apt-get update
sudo apt-get install wget
```

**Solução (macOS):**
```bash
brew install wget
```

---

### Download falha com erro de rede

**Erro:**
```
Failed to download after 3 attempts
```

**Soluções:**

1. **Verificar conexão:**
```bash
ping huggingface.co
```

2. **Usar mirror alternativo** (editar script de download):
```bash
# Substituir:
https://huggingface.co/...
# Por:
https://hf-mirror.com/...
```

3. **Download manual:**
- Baixe o modelo no navegador
- Coloque na pasta correta em `models/`

---

## 💾 Problemas de VRAM

### OOM Error (Out of Memory)

**Erro:**
```
RuntimeError: CUDA out of memory
```

**Soluções em ordem de prioridade:**

#### 1. Verificar perfil de launch correto

```bash
# Use perfil Video Generation:
./scripts/launch_comfyui.sh
# Selecione opção 1
```

#### 2. Fechar aplicativos que usam GPU

```bash
# Fechar Discord, Chrome, etc
pkill discord
pkill chrome

# Verificar uso de VRAM:
nvidia-smi
```

#### 3. Reduzir resolução

No workflow, mude:
- 960×540 → 720×405
- 720×405 → 640×360

#### 4. Reduzir frames por chunk

No workflow Wan 2.2:
- 121 frames → 81 frames
- 81 frames → 64 frames

#### 5. Usar modelo GGUF Q4/Q5

```bash
# Baixar modelo GGUF menor:
wget https://huggingface.co/QuantStack/Wan2.2-T2V-A14B-GGUF/resolve/main/Wan2.2-T2V-A14B-Q5_K_M.gguf
mv Wan2.2-T2V-A14B-Q5_K_M.gguf models/unet/
```

#### 6. Habilitar VAE tiling

No workflow, adicione node "VAE Decode (Tiled)" com:
- tile_size: 512
- overlap: 64

---

### Slow Generation (muito lento)

**Sintoma:** Geração demorando 3x+ mais que esperado

**Verificações:**

#### 1. GPU sendo usada?

```bash
nvidia-smi
# Deve mostrar python usando GPU
```

#### 2. xformers instalado?

```bash
pip list | grep xformers
# Se não aparecer:
pip install xformers
```

#### 3. PyTorch com CUDA?

```bash
python -c "import torch; print(torch.cuda.is_available())"
# Deve retornar: True
```

#### 4. Thermal throttling?

```bash
nvidia-smi -q -d TEMPERATURE
# Temperatura < 83°C = OK
# Temperatura > 85°C = Throttling!
```

**Solução para throttling:**
- Melhorar ventilação
- Limpar coolers
- Reduzir overclock
- Limitar power target (nvidia-smi -pl 180)

---

## 🎵 Problemas de Audio Sync

### Lip sync não funciona

**Sintoma:** Boca não se move ou não sincroniza com áudio

**Soluções:**

#### 1. Verificar encoder carregado

No ComfyUI, verificar node "Load Audio Encoder":
- Modelo: `wav2vec2_large_english_fp16.safetensors`
- Localização: `models/audio_encoders/`

#### 2. Áudio muito ruidoso

**Pré-processar áudio:**

```bash
# Separar vocais com UVR5 (Ultimate Vocal Remover)
# ou usar ffmpeg para limpar:
ffmpeg -i input.mp3 -af "highpass=f=200,lowpass=f=3000" clean_audio.wav
```

#### 3. Taxa de amostragem incorreta

**Converter para 16kHz:**

```bash
ffmpeg -i input.mp3 -ar 16000 output.wav
```

#### 4. Áudio muito longo

- Wan 2.2 funciona melhor com chunks de 5-10s
- Quebrar áudios longos em segmentos menores

---

## 🎬 Problemas de Workflow

### Custom Nodes não aparecem

**Sintoma:** Nodes faltando no ComfyUI após instalação

**Soluções:**

#### 1. Reiniciar ComfyUI

```bash
# Ctrl+C no terminal do ComfyUI
# Reiniciar:
./scripts/launch_comfyui.sh
```

#### 2. Verificar instalação

```bash
ls -la $COMFYUI_PATH/custom_nodes/
# Deve listar todos os nodes instalados
```

#### 3. Reinstalar node específico

```bash
cd $COMFYUI_PATH/custom_nodes
rm -rf ComfyUI-VideoHelperSuite
git clone https://github.com/Kosinkadink/ComfyUI-VideoHelperSuite.git
cd ComfyUI-VideoHelperSuite
pip install -r requirements.txt
```

---

### Workflow JSON não carrega

**Erro:**
```
Failed to load workflow
```

**Soluções:**

#### 1. Verificar custom nodes instalados

- Workflow requer nodes específicos
- Instalar com: `./scripts/install_custom_nodes.sh`

#### 2. Atualizar ComfyUI

```bash
cd $COMFYUI_PATH
git pull
```

#### 3. Verificar JSON válido

```bash
python -m json.tool workflow.json
# Se houver erro de sintaxe, corrigir
```

---

## 📤 Problemas de Upscale

### Flickering em vídeos upscaled

**Sintoma:** Frames piscando após upscale

**Soluções:**

#### 1. Usar SeedVR2 em vez de RealESRGAN

```bash
# Instalar custom node:
cd $COMFYUI_PATH/custom_nodes
git clone https://github.com/numz/ComfyUI-SeedVR2_VideoUpscaler.git
```

#### 2. Reduzir batch range

No workflow Video2Image:
- Batch Range: 24 → 5-10 frames

#### 3. Post-processing deflicker

```bash
# Usar ffmpeg com deflicker:
ffmpeg -i input.mp4 -vf "deflicker" output.mp4
```

---

### Perda de grain/textura

**Sintoma:** Vídeo muito "smooth" após upscale

**Soluções:**

#### 1. Usar RealESRGAN_x4plus (não anime)

```bash
# Verificar modelo correto carregado:
ls models/upscale_models/
# Deve ter: RealESRGAN_x4plus.pth
```

#### 2. Adicionar grain pós-upscale

```bash
# Adicionar grain com ffmpeg:
ffmpeg -i input.mp4 -vf "noise=alls=10:allf=t" output.mp4
```

#### 3. Usar 4x-UltraSharp

- Download de: https://openmodeldb.info/
- Preserva melhor grain que RealESRGAN

---

## 🔄 Problemas de Interpolação (RIFE)

### Artifacts "liquid" no movimento

**Sintoma:** Motion blur estranho, objetos derretendo

**Soluções:**

#### 1. Reduzir multiplier

- 4x → 2x
- 2x → manter 24fps nativo

#### 2. Habilitar ensemble mode

No node RIFE VFI:
- ensemble: False → True

#### 3. Ajustar clear_cache

```
clear_cache_after_n_frames: 32 → 16
```

---

## 🖥️ Problemas com n8n

### ComfyUI API não responde

**Erro no n8n:**
```
Connection refused to localhost:8188
```

**Soluções:**

#### 1. Verificar se ComfyUI está rodando

```bash
curl http://localhost:8188/system_stats
```

#### 2. Verificar porta correta

```bash
# ComfyUI deve estar em 8188
# n8n em 5678
netstat -tulpn | grep 8188
```

#### 3. Firewall bloqueando

```bash
sudo ufw allow 8188
```

---

### Jobs ficam travados na queue

**Sintoma:** Jobs não processam, ficam "pending"

**Soluções:**

#### 1. Limpar queue do ComfyUI

```bash
curl -X POST http://localhost:8188/queue/clear
```

#### 2. Reiniciar ComfyUI

```bash
pkill -f "python.*main.py"
./scripts/launch_comfyui.sh
```

---

## 🔍 Diagnóstico Geral

### Script de diagnóstico

```bash
#!/bin/bash
echo "=== CÓSMICA DREAD Diagnostics ==="
echo ""

echo "1. GPU Status:"
nvidia-smi --query-gpu=name,driver_version,memory.total,memory.free --format=csv

echo ""
echo "2. CUDA Available:"
python -c "import torch; print('CUDA:', torch.cuda.is_available()); print('Device:', torch.cuda.get_device_name(0) if torch.cuda.is_available() else 'N/A')"

echo ""
echo "3. Disk Space:"
df -h . | tail -1

echo ""
echo "4. Models Installed:"
ls -lh models/*/

echo ""
echo "5. ComfyUI Running:"
curl -s http://localhost:8188/system_stats | python -m json.tool 2>/dev/null || echo "ComfyUI not responding"

echo ""
echo "6. Custom Nodes:"
ls -1 $COMFYUI_PATH/custom_nodes/ 2>/dev/null || echo "COMFYUI_PATH not set"
```

Salve como `scripts/diagnostics.sh` e execute:

```bash
chmod +x scripts/diagnostics.sh
./scripts/diagnostics.sh
```

---

## 📞 Suporte Adicional

Se o problema persistir:

1. **Executar diagnóstico:**
```bash
./scripts/diagnostics.sh > diagnostics.txt
```

2. **Coletar logs:**
```bash
# Logs do ComfyUI (últimas 100 linhas)
tail -100 $COMFYUI_PATH/comfyui.log > comfyui_error.log
```

3. **Abrir issue no GitHub** com:
   - Output do diagnóstico
   - Logs relevantes
   - Descrição do problema
   - Steps to reproduce

---

**Problemas resolvidos! 🎉**
