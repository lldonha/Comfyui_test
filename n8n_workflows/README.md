# Workflows n8n - CÓSMICA DREAD

Workflows de automação para integração com ComfyUI.

---

## 📋 Workflows Disponíveis

Os workflows n8n completos serão adicionados em breve. Por enquanto, veja a documentação detalhada em:

**`docs/n8n_integration.md`**

---

## 🚀 Como Usar

### 1. Configurar n8n

```bash
# Se não tiver n8n instalado:
npx n8n

# Ou com Docker:
docker run -it --rm \
  --name n8n \
  -p 5678:5678 \
  -v ~/.n8n:/home/node/.n8n \
  n8nio/n8n
```

n8n estará em: **http://localhost:5678**

### 2. Importar Workflow

1. Abra n8n (http://localhost:5678)
2. Clique em "Import from File"
3. Selecione arquivo .json desta pasta
4. Ajuste configurações (caminhos de diretórios)
5. Ative o workflow

### 3. Configurar Integração

Veja documentação completa: `docs/n8n_integration.md`

---

## 🎯 Features dos Workflows

- **Watch folder** automático
- **Queue management**
- **Batch processing**
- **Auto upscale/RIFE** após geração
- **Notificações** (email, Discord, Slack)
- **Error handling** e retry
- **Logging** completo

---

## 📚 Documentação

**Guia Completo**: `docs/n8n_integration.md`

Inclui:
- Setup passo a passo
- Estrutura de workflows
- Código de exemplo
- Troubleshooting

---

**Workflows em desenvolvimento! 🚧**

Por enquanto, use a documentação em `docs/n8n_integration.md` para criar seus próprios workflows.
