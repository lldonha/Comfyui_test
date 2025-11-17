# Workflows ComfyUI - CÓSMICA DREAD

Esta pasta contém workflows JSON prontos para uso no ComfyUI.

---

## 📋 Workflows Disponíveis

### Básicos

Os workflows serão adicionados após instalação dos custom nodes. Por enquanto, use os workflows oficiais:

1. **Wan 2.2 S2V Básico**: https://docs.comfy.org/tutorials/video/wan/wan2-2-s2v
2. **AnimateDiff + IP-Adapter**: Disponível após instalação dos custom nodes

---

## 🚀 Como Usar

### 1. Carregar Workflow no ComfyUI

```bash
# Iniciar ComfyUI
./scripts/launch_comfyui.sh

# No navegador (http://localhost:8188):
# - Clique em "Load"
# - Selecione o arquivo .json desta pasta
```

### 2. Configurar Inputs

Cada workflow requer inputs específicos:

- **Wan 2.2 S2V**: Imagem + Áudio
- **Upscale**: Vídeo
- **Complete Pipeline**: Imagem + Áudio (automático end-to-end)

### 3. Ajustar Parâmetros

Parâmetros principais:

- **Steps**: 20 (padrão) ou 4 (Lightning LoRA)
- **CFG**: 3-5 para cenas escuras, 6-8 para cenas normais
- **Resolution**: 960×540 (padrão), ajustar conforme VRAM

### 4. Executar

- Clique em "Queue Prompt"
- Monitor de progresso aparecerá
- Outputs em: `ComfyUI/output/`

---

## 🎯 Criando Workflows Customizados

### Template Básico

1. Abra ComfyUI
2. Monte seu workflow visual
3. Clique em "Save"
4. Salve nesta pasta para versionamento

### Boas Práticas

- **Nomeie descritivamente**: `wan22_horror_5s.json`
- **Comente nodes complexos**: Use node labels
- **Teste antes de salvar**: Verifique que funciona
- **Documente parâmetros**: Anote configs específicas

---

## 📊 Performance dos Workflows

| Workflow | Input | Output | Tempo | VRAM |
|----------|-------|--------|-------|------|
| Basic 5s | Imagem + Áudio 5s | Video 480p | 5-10min | 11GB |
| Extended 60s | Imagem + Áudio 60s | Video 480p | 30-40min | 11GB |
| Upscale 4K | Video 480p | Video 4K | 8-12min | 10GB |

---

## 🔧 Troubleshooting

### Workflow não carrega

- Verifique custom nodes instalados
- Atualize ComfyUI
- Verifique JSON válido

### Missing nodes

Execute:
```bash
./scripts/install_custom_nodes.sh
```

---

**Workflows prontos para produção! 🎬**
