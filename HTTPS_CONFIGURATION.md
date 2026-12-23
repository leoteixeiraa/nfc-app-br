# Noivos.APP - HTTPS Configuration

## ✅ Status: PRODUCTION READY

HTTPS com Let's Encrypt foi configurado com sucesso e está **100% funcional** em produção.

---

## 🌐 Domínios Ativos

| Domínio | Status | Certificado | Validação |
|---------|--------|-------------|-----------|
| **https://noivos.app.br** | ✅ Live | Let's Encrypt | HTTP-01 |
| **https://www.noivos.app.br** | ✅ Live | Let's Encrypt | HTTP-01 |
| **https://fabricioemaiara.noivos.app.br** | ✅ Live | Let's Encrypt | HTTP-01 |

---

## 🔐 Certificados

### Tipo
- **Autoridade**: Let's Encrypt (gratuito)
- **Validação**: HTTP-01 (não requer AWS/DNS)
- **Estratégia**: Certificados individuais por domínio
- **Renovação**: Automática (Caddy renova 45 dias antes do vencimento)

### Localização
- **Dados**: Volume `noivos-app_caddy_data` → `/data/caddy/`
- **Config**: Volume `noivos-app_caddy_config` → `/config/caddy/`

### Verificação
```bash
# No servidor
cd ~/noivos-app
docker compose -f compose.letsencrypt.yml ps
docker volume ls | grep noivos

# Local (curl)
curl -vI https://noivos.app.br/
curl -vI https://fabricioemaiara.noivos.app.br/
```

---

## 🚀 Stack de Deploy

### Docker Compose
```bash
cd ~/noivos-app
docker compose -f compose.letsencrypt.yml up -d
```

### Arquivos
| Arquivo | Propósito |
|---------|-----------|
| `compose.letsencrypt.yml` | Produção com HTTPS |
| `infrastructure/caddy/Caddyfile.letsencrypt` | Configuração Caddy multi-domínio |
| `frontend/index.html` | Site estático Mayara & Fabrício |
| `.env` | Variáveis de ambiente (não usadas para HTTPS) |

### Volumes Persistentes
```yaml
volumes:
  caddy_data:
    driver: local
    # Armazena certificados Let's Encrypt
    # Path: /data/caddy/
  
  caddy_config:
    driver: local
    # Armazena configuração do Caddy
    # Path: /config/caddy/
```

---

## 🔄 Fluxo de Requisição

```
1. Cliente acessa https://noivos.app.br/
   ↓
2. Caddy recebe em :443 (HTTPS)
   ↓
3. Serve arquivo /srv/index.html (montado via volume)
   ↓
4. SPA routing: URLs sem extensão → /index.html
   ↓
5. Response: HTTP/2 200 OK + cache headers
```

### Redirecionamento HTTP
```
1. Cliente acessa http://noivos.app.br/
   ↓
2. Caddy detecta HTTP
   ↓
3. Redireciona para https://noivos.app.br/
   ↓
4. Cliente segue para HTTPS
```

---

## 📝 Configuração Caddy (Caddyfile.letsencrypt)

```caddy
noivos.app.br, www.noivos.app.br {
    encode zstd gzip
    root * /srv
    
    # SPA routing - redirect non-file requests to index.html
    @notfile not path *.js *.css *.svg *.png *.jpg *.jpeg *.gif *.webp *.woff2 *.ico *.json
    rewrite @notfile /index.html
    
    # Cache control
    header /index.html Cache-Control "public, max-age=0, must-revalidate"
    header /*.js Cache-Control "public, max-age=31536000, immutable"
    header /*.css Cache-Control "public, max-age=31536000, immutable"
    
    file_server
}

fabricioemaiara.noivos.app.br {
    # ... similar configuration ...
}
```

---

## 🔧 Manutenção

### Adicionar Novo Casal (Novo Domínio)

1. **Criar diretório para novo casal**:
   ```bash
   mkdir -p frontend/casais/nomedocasal.noivos.app.br
   cp frontend/index.html frontend/casais/nomedocasal.noivos.app.br/
   # Editar index.html com dados do casal
   ```

2. **Atualizar Caddyfile.letsencrypt**:
   ```caddy
   nomedocasal.noivos.app.br {
       encode zstd gzip
       root * /srv/casais/nomedocasal.noivos.app.br
       # ... resto da config ...
   }
   ```

3. **Atualizar compose.letsencrypt.yml**:
   ```yaml
   volumes:
     - ./frontend/casais:/srv/casais:ro
   ```

4. **Redeploy**:
   ```bash
   docker compose -f compose.letsencrypt.yml down
   docker compose -f compose.letsencrypt.yml up -d --build
   ```

### Monitorar Certificados

```bash
# Ver logs
docker compose -f compose.letsencrypt.yml logs -f caddy

# Buscar informações de certificado
docker compose -f compose.letsencrypt.yml exec -T caddy \
  find /data/caddy -name "*.crt" -exec openssl x509 -in {} -noout -subject -dates \;
```

### Renovação Manual

```bash
# Caddy renova automaticamente
# Mas se precisar forçar:
docker compose -f compose.letsencrypt.yml exec -T caddy \
  caddy reload --config /etc/caddy/Caddyfile
```

---

## ⚠️ Troubleshooting

### Certificado não está sendo emitido

**Sintomas**: HTTPS com erro de certificado auto-assinado

**Causas**:
- DNS não propagou ainda (aguarde 5-24h)
- Ports 80/443 bloqueados pelo firewall
- Caddy container sem internet

**Solução**:
```bash
# Verificar logs
docker compose -f compose.letsencrypt.yml logs caddy --tail=50

# Verificar DNS
nslookup noivos.app.br 8.8.8.8

# Verificar firewall
sudo ufw status | grep 80
sudo ufw status | grep 443

# Reiniciar container
docker compose -f compose.letsencrypt.yml restart caddy
```

### "Connection refused" na porta 443

**Causas**:
- Container não está rodando
- Port binding failed
- Outro serviço usando 443

**Solução**:
```bash
# Verificar container
docker compose -f compose.letsencrypt.yml ps

# Checar porta
netstat -tulpn | grep 443
sudo lsof -i :443

# Reiniciar
docker compose -f compose.letsencrypt.yml down
docker compose -f compose.letsencrypt.yml up -d
```

### Certificado expirado

**Nunca deve acontecer**, pois Caddy renova automaticamente. Mas se ocorrer:

```bash
# Limpar dados do Caddy e recomeçar
docker compose -f compose.letsencrypt.yml down -v
docker compose -f compose.letsencrypt.yml up -d --build
```

⚠️ Isso vai remover todos os certificados! Será necessário esperar ~60s por novo certificado.

---

## 📊 Comparação: HTTP-01 vs DNS-01 vs AWS Route53

| Aspecto | HTTP-01 | DNS-01 | AWS Route53 |
|---------|---------|--------|------------|
| **Implementação** | Via Caddy | Via Caddy+módulo | Caddy+xcaddy |
| **Requer AWS** | ❌ Não | ❌ Não | ✅ Sim |
| **Wildcard** | ❌ Não | ✅ Sim | ✅ Sim |
| **Setup** | ✅ Simples | 🟡 Médio | 🔴 Complexo |
| **Certificados** | 1 por domínio | 1 wildcard | 1 wildcard |
| **Usado aqui** | ✅ SIM | Não | Não |

**Por que HTTP-01?**
- Sem dependências externas (AWS, ACM, Route53)
- Sem credenciais para gerenciar
- Certificados são emitidos em ~60 segundos
- Renovação automática e confiável

---

## 🎯 Próximos Passos

1. ✅ **HTTPS Funcional** (CONCLUÍDO)
2. 📧 Adicionar formulário de contato (opcional)
3. 👥 Adicionar novos casais como subdomínios
4. 🔀 Merge para `master` após validação completa
5. 🚀 Produção full (mirror em outras regiões, CDN, etc.)

---

## 📚 Referências

- [Caddy HTTPS Automation](https://caddyserver.com/docs/automatic-https)
- [Let's Encrypt - HTTP-01 Challenge](https://letsencrypt.org/docs/challenge-types/#http-01)
- [Caddy on Docker](https://hub.docker.com/_/caddy)
- [SPA Routing](https://caddyserver.com/docs/caddyfile/directives/try_files)

---

**Última atualização**: 23 de dezembro de 2026
**Status**: ✅ Production Ready
**Mantido por**: Copilot + leoteixeiraa
