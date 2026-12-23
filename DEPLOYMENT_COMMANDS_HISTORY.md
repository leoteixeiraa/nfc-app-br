# 📋 Noivos.APP - Histórico de Comandos de Deploy

**Documento de Referência para Futuras Alterações**

Todos os comandos executados para fazer deploy do Noivos.APP com HTTPS Let's Encrypt.

---

## 🔐 Acesso ao Servidor

### Dados de Conexão
```bash
Host:     52.67.251.194
Usuário:  ubuntu
Chave:    ~/.ssh/LightsailDefaultKey-sa-east-1.pem
```

### Conectar via SSH
```bash
ssh -i ~/.ssh/LightsailDefaultKey-sa-east-1.pem ubuntu@52.67.251.194
```

### Ou via PowerShell/Windows
```powershell
$server = "ubuntu@52.67.251.194"
$sshKey = "$env:USERPROFILE\.ssh\LightsailDefaultKey-sa-east-1.pem"
ssh -i $sshKey $server
```

---

## 📦 Deploy Inicial (Já Executado)

### 1. Parar Projeto Anterior (NFC.APP)
```bash
cd ~/nfcapp-production
docker compose down -v
```

### 2. Criar Diretório Novo
```bash
cd ~
rm -rf noivos-app
mkdir -p noivos-app
cd noivos-app
```

### 3. Clonar Repositório
```bash
git clone --branch feature/site-fabricio-maiara \
  https://github.com/leoteixeiraa/nfc-app-br.git .
```

**Resultado esperado:**
```
Cloning into '.'...
Fast-forward (ou merge mencionando commits)
```

### 4. Criar Arquivo .env
```bash
cat > .env << 'EOF'
APP_DOMAIN=noivos.app.br
AWS_ACCESS_KEY_ID=PLACEHOLDER
AWS_SECRET_ACCESS_KEY=PLACEHOLDER
AWS_REGION=us-east-1
HTTP_PORT=80
HTTPS_PORT=443
COMPOSE_PROJECT_NAME=noivos-app
EOF
```

### 5. Iniciar Containers com Let's Encrypt
```bash
docker compose -f compose.letsencrypt.yml up -d --build
```

**Resultado esperado:**
```
✅ Containers iniciados
✅ Network criada
✅ Volumes criados
✅ Caddy iniciando
```

### 6. Aguardar Certificados (45-60 segundos)
```bash
sleep 45
```

---

## ✅ Validação de Deploy

### 1. Verificar Status dos Containers
```bash
docker compose -f compose.letsencrypt.yml ps
```

**Resultado esperado:**
```
NAME           IMAGE              STATUS              PORTS
noivos-caddy   caddy:2.9-alpine   Up X minutes        0.0.0.0:80->80/tcp, 0.0.0.0:443->443/tcp
```

### 2. Verificar Logs do Caddy
```bash
docker compose -f compose.letsencrypt.yml logs -f caddy
```

**Procure por:**
```
"authorization finalized","identifier":"noivos.app.br"
"authorization finalized","identifier":"www.noivos.app.br"
"authorization finalized","identifier":"fabricioemaiara.noivos.app.br"
```

### 3. Verificar Certificados Instalados
```bash
docker compose -f compose.letsencrypt.yml exec -T caddy \
  find /data/caddy/certificates -name '*.crt'
```

**Resultado esperado:**
```
/data/caddy/certificates/acme-v02.api.letsencrypt.org-directory/noivos.app.br/noivos.app.br.crt
/data/caddy/certificates/acme-v02.api.letsencrypt.org-directory/www.noivos.app.br/www.noivos.app.br.crt
/data/caddy/certificates/acme-v02.api.letsencrypt.org-directory/fabricioemaiara.noivos.app.br/fabricioemaiara.noivos.app.br.crt
```

### 4. Testar HTTPS - Domínio Principal
```bash
curl -sI https://noivos.app.br/ | head -15
```

**Resultado esperado:**
```
HTTP/2 200
accept-ranges: bytes
content-type: text/html; charset=utf-8
server: Caddy
date: Wed, 23 Dec 2026 19:27:47 GMT
```

### 5. Testar HTTPS - Domínio Alias
```bash
curl -sI https://www.noivos.app.br/ | head -15
```

### 6. Testar HTTPS - Domínio do Casal
```bash
curl -sI https://fabricioemaiara.noivos.app.br/ | head -15
```

### 7. Verificar Volumes Docker
```bash
docker volume ls | grep caddy
```

**Resultado esperado:**
```
local     noivos-app_caddy_config
local     noivos-app_caddy_data
```

### 8. Verificar Conteúdo HTML
```bash
curl -s https://noivos.app.br/ | grep -o '<title>.*</title>'
```

**Resultado esperado:**
```
<title>Lista de Presentes de Mayara &amp; Fabrício</title>
```

---

## 🔄 Operações Comuns

### Ver Logs em Tempo Real
```bash
cd ~/noivos-app
docker compose -f compose.letsencrypt.yml logs -f caddy
```

### Parar Containers
```bash
cd ~/noivos-app
docker compose -f compose.letsencrypt.yml down
```

### Iniciar Containers
```bash
cd ~/noivos-app
docker compose -f compose.letsencrypt.yml up -d
```

### Reiniciar Containers
```bash
cd ~/noivos-app
docker compose -f compose.letsencrypt.yml restart caddy
```

### Reconstruir Containers (após alterar Caddyfile)
```bash
cd ~/noivos-app
docker compose -f compose.letsencrypt.yml down
docker compose -f compose.letsencrypt.yml up -d --build
```

### Ver Configuração Caddy Carregada
```bash
docker compose -f compose.letsencrypt.yml exec -T caddy \
  cat /etc/caddy/Caddyfile
```

### Atualizar Repositório (puxar mudanças)
```bash
cd ~/noivos-app
git fetch origin
git pull origin feature/site-fabricio-maiara
```

---

## ➕ Adicionar Novo Casal (Exemplo: João e Maria)

### 1. Criar Estrutura de Diretórios
```bash
cd ~/noivos-app
mkdir -p frontend/casais/joao-e-maria
cp frontend/index.html frontend/casais/joao-e-maria/
```

### 2. Editar index.html do Novo Casal
```bash
nano frontend/casais/joao-e-maria/index.html
# Mude:
# - <title>
# - <meta name="description">
# - Fotos
# - Datas
# - Cores tema
# - Nomes
```

### 3. Atualizar Caddyfile.letsencrypt
```bash
nano infrastructure/caddy/Caddyfile.letsencrypt
```

**Adicionar após o último bloco:**
```caddy
joao-e-maria.noivos.app.br {
    encode zstd gzip
    root * /srv/casais/joao-e-maria
    
    @notfile not path *.js *.css *.svg *.png *.jpg *.jpeg *.gif *.webp *.woff2 *.ico *.json
    rewrite @notfile /index.html
    
    header /index.html Cache-Control "public, max-age=0, must-revalidate"
    header /*.js Cache-Control "public, max-age=31536000, immutable"
    header /*.css Cache-Control "public, max-age=31536000, immutable"
    
    file_server
}
```

### 4. Redeploy com Novo Domínio
```bash
cd ~/noivos-app
docker compose -f compose.letsencrypt.yml down
docker compose -f compose.letsencrypt.yml up -d --build
```

### 5. Aguardar Certificado (45-60s)
```bash
sleep 60
```

### 6. Verificar Novo Domínio
```bash
curl -sI https://joao-e-maria.noivos.app.br/ | head -5
```

**Resultado esperado:**
```
HTTP/2 200
content-type: text/html; charset=utf-8
server: Caddy
```

---

## 🔧 Manutenção de Certificados

### Ver Data de Vencimento dos Certificados
```bash
docker compose -f compose.letsencrypt.yml exec -T caddy \
  find /data/caddy/certificates -name '*.crt' -exec openssl x509 -in {} -noout -dates \;
```

**Resultado esperado:**
```
notBefore=Dec 23 19:00:00 2026 GMT
notAfter=Mar 23 19:59:59 2027 GMT
```

### Forçar Renovação (se necessário)
```bash
docker compose -f compose.letsencrypt.yml exec -T caddy \
  caddy reload --config /etc/caddy/Caddyfile
```

### Limpar e Recomeçar (remove todos os certificados)
```bash
cd ~/noivos-app
docker compose -f compose.letsencrypt.yml down -v
docker compose -f compose.letsencrypt.yml up -d --build
sleep 60
# Aguardar novos certificados serem emitidos
```

**⚠️ CUIDADO:** Isso remove todos os certificados e começa do zero!

---

## 🐛 Troubleshooting

### Problema: Container não inicia
```bash
# Ver logs de erro
docker compose -f compose.letsencrypt.yml logs caddy --tail=50

# Verificar se porta 80/443 está em uso
sudo lsof -i :80
sudo lsof -i :443

# Reiniciar Docker
sudo systemctl restart docker
docker compose -f compose.letsencrypt.yml up -d
```

### Problema: DNS não resolve
```bash
# Testar DNS
nslookup noivos.app.br 8.8.8.8
nslookup fabricioemaiara.noivos.app.br 8.8.8.8

# Se não resolver, aguarde propagação (5-24h)
# Ou verifique Route 53
```

### Problema: Certificado está em vermelho/inválido
```bash
# Ver logs do Caddy
docker compose -f compose.letsencrypt.yml logs caddy --tail=100 | grep -i error

# Aguardar 60 segundos para certificado ser emitido
sleep 60
curl -vI https://noivos.app.br/

# Se ainda não funcionar, fazer rebuild
docker compose -f compose.letsencrypt.yml down
docker compose -f compose.letsencrypt.yml up -d --build
sleep 60
curl -I https://noivos.app.br/
```

### Problema: "Connection refused" na porta 443
```bash
# Verificar se container está rodando
docker compose -f compose.letsencrypt.yml ps

# Se não está rodando:
docker compose -f compose.letsencrypt.yml up -d

# Verificar logs
docker compose -f compose.letsencrypt.yml logs caddy --tail=20
```

---

## 📝 Git Workflow

### Visualizar Histórico de Commits
```bash
cd ~/noivos-app
git log --oneline -15
```

### Atualizar com Mudanças do Repositório
```bash
cd ~/noivos-app
git fetch origin
git pull origin feature/site-fabricio-maiara
```

**Depois de atualizar, fazer redeploy:**
```bash
docker compose -f compose.letsencrypt.yml down
docker compose -f compose.letsencrypt.yml up -d --build
```

### Verificar Arquivos Modificados
```bash
cd ~/noivos-app
git status
```

---

## 🔍 Monitoramento

### Ver Uso de Memória dos Containers
```bash
docker stats
```

### Ver Uso de Disco dos Volumes
```bash
docker volume inspect noivos-app_caddy_data
docker volume inspect noivos-app_caddy_config
```

### Ver Requisições em Tempo Real
```bash
docker compose -f compose.letsencrypt.yml logs -f caddy | grep -E "HTTP/2|HTTP/1"
```

---

## 📊 Checklist de Validação Pós-Deploy

- [ ] `docker compose ps` mostra container "Up"
- [ ] `curl -I https://noivos.app.br/` retorna HTTP/2 200
- [ ] `curl -I https://www.noivos.app.br/` retorna HTTP/2 200
- [ ] `curl -I https://fabricioemaiara.noivos.app.br/` retorna HTTP/2 200
- [ ] Certificados encontrados em `/data/caddy/certificates/`
- [ ] Volumes `caddy_data` e `caddy_config` existem
- [ ] Logs não mostram erros (grep error)
- [ ] Acesso via navegador mostra cadeado 🔒
- [ ] HTML carrega com `<title>Lista de Presentes...</title>`
- [ ] Cache headers corretos (zstd gzip)

---

## 🚀 Script Automático Completo

Se quiser fazer tudo de uma vez, execute:

```bash
#!/bin/bash
set -e

echo "🚀 Deploy Automático Noivos.APP"
cd ~
rm -rf noivos-app
mkdir -p noivos-app
cd noivos-app

echo "📦 Clonando repositório..."
git clone --branch feature/site-fabricio-maiara \
  https://github.com/leoteixeiraa/nfc-app-br.git .

echo "⚙️ Criando .env..."
cat > .env << 'EOF'
APP_DOMAIN=noivos.app.br
AWS_ACCESS_KEY_ID=PLACEHOLDER
AWS_SECRET_ACCESS_KEY=PLACEHOLDER
AWS_REGION=us-east-1
HTTP_PORT=80
HTTPS_PORT=443
COMPOSE_PROJECT_NAME=noivos-app
EOF

echo "🐳 Iniciando Docker Compose..."
docker compose -f compose.letsencrypt.yml up -d --build

echo "⏳ Aguardando certificados (60s)..."
sleep 60

echo "✅ Validando..."
curl -sI https://noivos.app.br/ | head -5
curl -sI https://fabricioemaiara.noivos.app.br/ | head -5

echo "✨ Deploy concluído!"
docker compose -f compose.letsencrypt.yml ps
```

Salve como `deploy.sh` e execute:
```bash
bash deploy.sh
```

---

## 📞 Referência Rápida

| Ação | Comando |
|------|---------|
| Ver status | `docker compose -f compose.letsencrypt.yml ps` |
| Ver logs | `docker compose -f compose.letsencrypt.yml logs -f caddy` |
| Parar | `docker compose -f compose.letsencrypt.yml down` |
| Iniciar | `docker compose -f compose.letsencrypt.yml up -d` |
| Reiniciar | `docker compose -f compose.letsencrypt.yml restart caddy` |
| Rebuild | `docker compose -f compose.letsencrypt.yml up -d --build` |
| Atualizar repo | `git pull origin feature/site-fabricio-maiara` |
| Testar HTTPS | `curl -I https://noivos.app.br/` |
| Ver certificados | `find /data/caddy/certificates -name '*.crt'` |
| Ver vencimento | `openssl x509 -in /data/caddy/certificates/*/noivos.app.br.crt -noout -dates` |

---

**Documento de Referência para Deploy do Noivos.APP**
Última atualização: 23/12/2026
Versão: 1.0
