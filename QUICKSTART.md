# 🚀 Quick Start - Noivos.APP

## ✨ Situação Atual

✅ **HTTPS está ONLINE e FUNCIONAL**

```
https://noivos.app.br/              → Lista de Mayara & Fabrício
https://www.noivos.app.br/          → Alias
https://fabricioemaiara.noivos.app.br/ → Mesmo site
```

---

## 🌐 Acesse Agora

Abra seu navegador e visite qualquer um dos links acima. Você verá:
- ✅ Cadeado 🔒 (HTTPS válido)
- ✅ Lista de presentes responsiva
- ✅ Design elegante com fontes Google

---

## 📋 Comandos Úteis

### Ver Status
```bash
ssh -i ~/.ssh/LightsailDefaultKey-sa-east-1.pem ubuntu@52.67.251.194
cd ~/noivos-app
docker compose -f compose.letsencrypt.yml ps
```

### Ver Logs
```bash
docker compose -f compose.letsencrypt.yml logs -f caddy
```

### Reiniciar
```bash
docker compose -f compose.letsencrypt.yml restart caddy
```

### Parar
```bash
docker compose -f compose.letsencrypt.yml down
```

### Iniciar
```bash
docker compose -f compose.letsencrypt.yml up -d
```

---

## 📚 Documentação

| Documento | Propósito |
|-----------|-----------|
| **HTTPS_CONFIGURATION.md** | Guia completo de HTTPS |
| **HTTPS_VALIDATION_REPORT.md** | Relatório de validação |
| **infrastructure/README.md** | Setup de infraestrutura |
| **README.md** | Visão geral do projeto |

---

## 🎯 Próximos Passos

### 1. Adicionar Novo Casal

Exemplo: `joao-e-maria.noivos.app.br`

```bash
ssh ubuntu@52.67.251.194
cd ~/noivos-app

# Criar estrutura
mkdir -p frontend/casais/joao-e-maria
cp frontend/index.html frontend/casais/joao-e-maria/

# Editar
nano frontend/casais/joao-e-maria/index.html
# Mude <title>, descrição meta, fotos, etc.

# Atualizar Caddyfile.letsencrypt
nano infrastructure/caddy/Caddyfile.letsencrypt
# Adicione:
# joao-e-maria.noivos.app.br {
#     root * /srv/casais/joao-e-maria
#     ...
# }

# Redeploy
docker compose -f compose.letsencrypt.yml down
docker compose -f compose.letsencrypt.yml up -d --build

# Aguardar 60s para certificado Let's Encrypt ser emitido
# Depois testar: curl https://joao-e-maria.noivos.app.br/
```

### 2. Merge para Master

Quando estiver pronto para produção:

```bash
git checkout master
git pull origin master
git merge feature/site-fabricio-maiara
git push origin master
```

### 3. Setup CI/CD (Opcional)

Criar `.github/workflows/deploy.yml` para auto-deploy:
- Build + test → Deploy automático no servidor

---

## 🔧 Troubleshooting Rápido

| Problema | Solução |
|----------|---------|
| **Certificado erro** | `docker compose -f compose.letsencrypt.yml logs caddy` |
| **Port 443 em uso** | `sudo lsof -i :443` e liberar |
| **DNS não resolve** | Aguardar propagação (5-24h) |
| **Container não inicia** | `docker compose -f compose.letsencrypt.yml up -d` |

---

## 📞 Contato

- **Repositório**: https://github.com/leoteixeiraa/nfc-app-br
- **Branch**: `feature/site-fabricio-maiara`
- **Server**: ubuntu@52.67.251.194
- **Docs**: HTTPS_CONFIGURATION.md

---

## ✅ Checklist de Deploy

- [x] HTTPS configurado
- [x] 3 domínios funcionando
- [x] Certificados Let's Encrypt
- [x] Volumes persistentes
- [x] Documentação completa
- [ ] Novo casal adicionado (seu turno!)
- [ ] Merge para master
- [ ] CI/CD configurado

---

**Ultima atualização**: 23/12/2026  
**Status**: 🟢 Production Ready  
**Próxima renovação de certificados**: ~02/02/2027

🎉 **Bem-vindo ao Noivos.APP!** 💍✨
