# Instruções para Configuração do Servidor Remoto - Noivos.APP

## Pré-requisitos
- Acesso SSH ao servidor Ubuntu (52.67.251.194)
- Pastas existentes: `nfcapp-production` e `secretary-bot`
- Credenciais AWS Route 53 (IAM user com permissão DNS)

---

## 1. Parar e Remover Containers do NFC.APP

```bash
cd ~/nfcapp-production

# Ver containers rodando
docker compose ps

# Parar e remover containers
docker compose down

# Remover volumes (CUIDADO - irá deletar banco de dados)
docker compose down -v

# Listar volumes remanescentes
docker volume ls
```

---

## 2. Preparar Pastas para Noivos.APP

```bash
# Criar pasta principal
cd ~
mkdir -p noivos-app
cd noivos-app

# Clonar o repositório (branch com código atualizado)
git clone --branch feature/site-fabricio-maiara https://github.com/leoteixeiraa/nfc-app-br.git .

# Ou, se já tiver o repositório:
# git pull origin feature/site-fabricio-maiara
# git checkout feature/site-fabricio-maiara
```

---

## 3. Configurar Variáveis de Ambiente

```bash
# Criar arquivo .env baseado em .env.example
cp .env.example .env

# Editar .env com suas credenciais
nano .env

# Configurar:
APP_DOMAIN=noivos.app.br
AWS_ACCESS_KEY_ID=seu-aws-access-key-id
AWS_SECRET_ACCESS_KEY=sua-aws-secret-access-key
AWS_REGION=us-east-1
HTTP_PORT=80
HTTPS_PORT=443
```

Salvar: `Ctrl+X`, depois `Y`, depois `Enter`

---

## 4. Configurar DNS no Route 53 (AWS Console)

1. Acesse: https://console.aws.amazon.com/route53/
2. Selecione a zona `noivos.app.br` (ou crie uma nova)
3. Crie dois registros `A`:
   - **Nome**: `noivos.app.br`  
     **Tipo**: `A`  
     **Valor**: `52.67.251.194`

   - **Nome**: `*.noivos.app.br`  
     **Tipo**: `A`  
     **Valor**: `52.67.251.194`

4. **Aguarde propagação DNS** (pode levar até 24h, geralmente 5-15 min)

Teste:
```bash
# No servidor:
nslookup noivos.app.br 8.8.8.8
nslookup fabricioemaiara.noivos.app.br 8.8.8.8

# Deve retornar: 52.67.251.194
```

---

## 5. Verificar Firewall

```bash
# Ver regras de firewall
sudo ufw status

# Liberar HTTP (80) e HTTPS (443)
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw allow 443/udp
sudo ufw reload

# Verificar
sudo ufw status
```

---

## 6. Iniciar Containers

```bash
cd ~/noivos-app

# Build e start (desenvolvimento local)
docker compose up -d --build

# Verificar
docker compose ps

# Logs
docker compose logs -f caddy
```

Teste: `curl -v http://localhost/`

---

## 7. Iniciar com Produção (HTTPS + Let's Encrypt)

```bash
cd ~/noivos-app

# Parar versão anterior
docker compose down

# Build Caddy com Route 53
docker build -t noivos-caddy:latest ./infrastructure/caddy

# Start com compose.prod.yml
docker compose -f compose.yml -f compose.prod.yml up -d --build

# Verificar
docker compose ps
docker compose logs -f caddy
```

Aguarde 30-60 segundos para o Caddy:
1. Iniciar
2. Validar DNS em Route 53
3. Emitir certificado Let's Encrypt

---

## 8. Validar HTTPS

```bash
# Teste com curl
curl -v https://noivos.app.br/
curl -v https://fabricioemaiara.noivos.app.br/

# Teste com navegador
# Abra: https://noivos.app.br
# Abra: https://fabricioemaiara.noivos.app.br

# Verificar certificado
openssl s_client -connect noivos.app.br:443 -servername noivos.app.br
# Procure por: "CN = *.noivos.app.br"
```

---

## 9. Adicionar Novo Casal

```bash
# Exemplo: João & Maria

# Criar pasta
mkdir -p frontend/joao-maria

# Copiar index.html de template
cp frontend/fabricioemaiara/index.html frontend/joao-maria/

# Editar conteúdo específico
nano frontend/joao-maria/index.html

# (ou scp do local se preferir)
# scp seu-arquivo-index.html ubuntu@52.67.251.194:~/noivos-app/frontend/joao-maria/

# Reiniciar Caddy (opcional - ele já vê a pasta)
# docker compose restart caddy

# Testar
curl -v https://joao-maria.noivos.app.br/
```

---

## 10. Logs e Troubleshooting

```bash
# Ver logs do Caddy
docker compose logs -f caddy

# Ver logs de acesso
docker compose logs caddy | grep "http.handlers"

# Reiniciar Caddy
docker compose restart caddy

# Ver recursos
docker stats

# Testar DNS
dig noivos.app.br @8.8.8.8
dig *.noivos.app.br @8.8.8.8

# Testar HTTP
curl -v -H "Host: fabricioemaiara.noivos.app.br" http://localhost/

# Testar HTTPS
curl -v https://fabricioemaiara.noivos.app.br/
```

---

## 11. Certificado Não Emitido?

**Checklist:**
1. ✅ Credenciais AWS corretas em `.env`?
   ```bash
   grep AWS .env
   ```

2. ✅ DNS apontando para 52.67.251.194?
   ```bash
   nslookup noivos.app.br 8.8.8.8
   ```

3. ✅ Firewall permite 80/443?
   ```bash
   sudo ufw status
   ```

4. ✅ Caddy logando erros?
   ```bash
   docker compose logs caddy | tail -50
   ```

5. ✅ Reiniciar Caddy:
   ```bash
   docker compose down
   docker compose -f compose.yml -f compose.prod.yml up -d --build
   ```

---

## 12. Backups (Futuro)

```bash
# Se adicionar PostgreSQL depois:
bash infrastructure/scripts/backup.sh
bash infrastructure/scripts/restore.sh backups/arquivo.dump
```

---

## 13. Depois de Validar

1. Faça SSH no servidor e confirme tudo rodando
2. Teste acesso via navegador
3. Valide certificado HTTPS
4. Adicione mais casais conforme necessário
5. Configure monitoramento (opcional)

---

## Contato e Suporte

- **Repositório**: https://github.com/leoteixeiraa/nfc-app-br
- **Branch de produção**: `feature/site-fabricio-maiara` (depois fazer merge em `master`)
- **Documentação**: Ver `infrastructure/README.md` e `README.md` no repositório

**Happy wedding registries! 💍🎉**
