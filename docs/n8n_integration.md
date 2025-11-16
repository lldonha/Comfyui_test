# Integração n8n com ComfyUI - CÓSMICA DREAD

Guia completo para automatizar geração de vídeos usando n8n + ComfyUI API.

---

## 📋 Visão Geral

A integração n8n permite:
- **Watch folder** automático para novos áudios
- **Trigger** automático de workflows ComfyUI
- **Queue management** para processar múltiplos vídeos
- **Post-processing** automático (upscale, RIFE, etc)
- **Notificações** quando vídeos estão prontos

---

## 🔧 Pré-requisitos

1. **n8n instalado e rodando**
2. **ComfyUI com API habilitada** (porta padrão 8188)
3. **Este repositório configurado** com todos os modelos

---

## 🚀 Setup ComfyUI API

### 1. Habilitar API

O ComfyUI já roda com API habilitada por padrão em `http://localhost:8188`

Teste se está funcionando:

```bash
curl http://localhost:8188/system_stats
```

Deve retornar JSON com informações do sistema.

### 2. Estrutura da API

**Endpoints principais:**

- `GET /system_stats` - Status do sistema
- `GET /queue` - Fila de processamento
- `POST /prompt` - Enviar novo workflow
- `GET /history/{prompt_id}` - Status de um job
- `GET /view` - Baixar outputs

---

## 📝 Workflow n8n Básico

### Estrutura do Workflow

```
[Watch Folder] → [Prepare Payload] → [Send to ComfyUI] → [Poll Status] → [Download Result] → [Notify]
```

### Node 1: Watch Folder (Cron Trigger)

```json
{
  "nodes": [
    {
      "name": "Watch Audio Folder",
      "type": "n8n-nodes-base.cron",
      "parameters": {
        "triggerTimes": {
          "item": [
            {
              "mode": "everyMinute"
            }
          ]
        }
      }
    }
  ]
}
```

### Node 2: Read New Files

```javascript
// Code Node
const fs = require('fs');
const path = require('path');

const watchDir = '/path/to/audio/input';
const processedFile = '/path/to/processed.json';

// Ler lista de arquivos processados
let processed = {};
if (fs.existsSync(processedFile)) {
  processed = JSON.parse(fs.readFileSync(processedFile));
}

// Listar arquivos novos
const files = fs.readdirSync(watchDir)
  .filter(f => f.endsWith('.wav') || f.endsWith('.mp3'))
  .filter(f => !processed[f]);

// Retornar primeiro arquivo não processado
if (files.length > 0) {
  const audioFile = path.join(watchDir, files[0]);

  return {
    json: {
      audioPath: audioFile,
      audioName: files[0],
      timestamp: new Date().toISOString()
    }
  };
}

return { json: { skip: true } };
```

### Node 3: Prepare ComfyUI Payload

```javascript
// Code Node - Preparar workflow JSON
const workflowTemplate = {
  "3": {
    "inputs": {
      "audio": "$AUDIO_PATH",
      "steps": 20,
      "cfg": 6.0,
      "sampler_name": "euler",
      "scheduler": "normal",
      // ... resto do workflow
    },
    "class_type": "WanS2VLoader"
  }
  // ... mais nodes do workflow
};

// Substituir placeholders
const audioPath = $json.audioPath;
const workflow = JSON.stringify(workflowTemplate).replace('$AUDIO_PATH', audioPath);

return {
  json: {
    prompt: JSON.parse(workflow),
    client_id: `n8n-${Date.now()}`
  }
};
```

### Node 4: Send to ComfyUI

```json
{
  "name": "Submit to ComfyUI",
  "type": "n8n-nodes-base.httpRequest",
  "parameters": {
    "method": "POST",
    "url": "http://localhost:8188/prompt",
    "jsonParameters": true,
    "options": {},
    "bodyParametersJson": "={{ $json }}"
  }
}
```

### Node 5: Poll for Completion

```javascript
// Code Node - Polling loop
const promptId = $json.prompt_id;
const checkInterval = 5000; // 5 segundos

async function checkStatus() {
  const response = await $http.get(`http://localhost:8188/history/${promptId}`);

  if (response[promptId] && response[promptId].status.completed) {
    // Job completo!
    const outputs = response[promptId].outputs;
    return {
      json: {
        completed: true,
        outputs: outputs,
        promptId: promptId
      }
    };
  }

  // Ainda processando
  return {
    json: {
      completed: false,
      promptId: promptId
    }
  };
}

return await checkStatus();
```

### Node 6: Download Output

```javascript
// Code Node
const outputNode = Object.keys($json.outputs)[0];
const files = $json.outputs[outputNode].videos || $json.outputs[outputNode].images;

const firstFile = files[0];
const filename = firstFile.filename;
const subfolder = firstFile.subfolder || '';

const downloadUrl = `http://localhost:8188/view?filename=${filename}&subfolder=${subfolder}&type=output`;

// Baixar arquivo
const response = await $http.get(downloadUrl, { responseType: 'arraybuffer' });

// Salvar
const fs = require('fs');
const outputPath = `/path/to/output/${$json.audioName.replace('.wav', '.mp4')}`;
fs.writeFileSync(outputPath, Buffer.from(response));

return {
  json: {
    outputPath: outputPath,
    audioName: $json.audioName
  }
};
```

### Node 7: Mark as Processed

```javascript
// Code Node
const fs = require('fs');
const processedFile = '/path/to/processed.json';

let processed = {};
if (fs.existsSync(processedFile)) {
  processed = JSON.parse(fs.readFileSync(processedFile));
}

processed[$json.audioName] = {
  timestamp: new Date().toISOString(),
  outputPath: $json.outputPath
};

fs.writeFileSync(processedFile, JSON.stringify(processed, null, 2));

return { json: $json };
```

---

## 🎯 Workflow Avançado: Batch Processing

### Features Avançadas

1. **Queue Management**: Processar múltiplos arquivos em paralelo (limitado por VRAM)
2. **Priority Queue**: Arquivos VIP processados primeiro
3. **Auto-Retry**: Retry automático em caso de falha
4. **Post-Processing**: Upscale e RIFE automáticos após geração

### Estrutura

```
[Watch] → [Queue Manager] → [Process Job] → [Post-Process] → [Notify]
```

### Queue Manager

```javascript
// Code Node
const maxConcurrent = 1; // RTX 4070 12GB = 1 job por vez
const queueFile = '/path/to/queue.json';

// Carregar queue
let queue = JSON.parse(fs.readFileSync(queueFile));

// Verificar jobs ativos
const active = queue.filter(j => j.status === 'processing');

if (active.length < maxConcurrent) {
  // Pegar próximo job pendente
  const next = queue.find(j => j.status === 'pending');

  if (next) {
    next.status = 'processing';
    next.startedAt = new Date().toISOString();
    fs.writeFileSync(queueFile, JSON.stringify(queue, null, 2));

    return { json: next };
  }
}

// Nenhum job disponível
return { json: { skip: true } };
```

---

## 📊 Monitoramento e Logs

### Log de Progresso

```javascript
// Code Node - Logger
const logFile = '/path/to/logs/processing.log';

const logEntry = {
  timestamp: new Date().toISOString(),
  audioName: $json.audioName,
  promptId: $json.promptId,
  status: $json.status,
  vramUsage: $json.vramUsage
};

fs.appendFileSync(logFile, JSON.stringify(logEntry) + '\n');
```

### Notificações

**Via Email:**

```json
{
  "name": "Send Email Notification",
  "type": "n8n-nodes-base.emailSend",
  "parameters": {
    "subject": "Video Gerado: {{ $json.audioName }}",
    "text": "O vídeo {{ $json.audioName }} foi gerado com sucesso!\n\nCaminho: {{ $json.outputPath }}",
    "toEmail": "seu@email.com"
  }
}
```

**Via Discord/Slack:**

```json
{
  "name": "Send Discord Notification",
  "type": "n8n-nodes-base.httpRequest",
  "parameters": {
    "method": "POST",
    "url": "YOUR_DISCORD_WEBHOOK_URL",
    "jsonParameters": true,
    "bodyParametersJson": {
      "content": "✅ Vídeo gerado: {{ $json.audioName }}\n📁 Caminho: {{ $json.outputPath }}"
    }
  }
}
```

---

## 🔧 Troubleshooting

### ComfyUI não responde

**Verificar se está rodando:**

```bash
curl http://localhost:8188/system_stats
```

**Reiniciar ComfyUI:**

```bash
pkill -f "python.*main.py"
./scripts/launch_comfyui.sh
```

### Jobs ficam travados

**Limpar queue:**

```bash
curl -X POST http://localhost:8188/queue/clear
```

### Erro de VRAM

**Reduzir concurrent jobs** no Queue Manager para 1.

---

## 📝 Workflow JSON Completo

O workflow completo está em: `n8n_workflows/comfyui_batch_processor.json`

**Para importar no n8n:**

1. Abra n8n
2. Clique em "Import from File"
3. Selecione `comfyui_batch_processor.json`
4. Ajuste os caminhos de diretórios
5. Ative o workflow

---

## 🎯 Próximos Passos

1. Configurar watch folder
2. Importar workflow n8n
3. Ajustar caminhos
4. Testar com um áudio
5. Monitorar logs

---

**Automação completa pronta! 🚀**
