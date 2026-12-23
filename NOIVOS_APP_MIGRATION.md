# Migração: NFC.APP → Noivos.APP

## Status da Migração

**Data de Início:** 2026-12-23  
**Status:** Em Progresso  
**Branch de Trabalho:** `feature/site-fabricio-maiara`  
**Servidor:** 52.67.251.194 (IP estático, Ubuntu)

## Objetos da Migração

### 🟢 Preservados (Infraestrutura Essencial)

| Componente | Localização | Ação |
|-----------|------------|------|
| Ubuntu OS | 52.67.251.194 | Manter |
| SSH Access | 52.67.251.194:22 | Manter |
| Static IP | 52.67.251.194 | Manter |
| Firewall | Regras TCP 80/443 | Manter/revisar |
| Caddy | Infrastructure config | Adaptar para novo domínio |
| Docker Compose | Infrastructure config | Adaptar para novo projeto |
| Let's Encrypt | Certificados | Reemitir para novo domínio |
| PostgreSQL (serviço) | Base de dados | Manter infraestrutura |

### 🔴 Descontinuados (Código NFC.APP)

| Componente | Localização | Ação |
|-----------|------------|------|
| Frontend NFC.APP | `frontend/src/` | Remover |
| Backend NFC.APP | `backend/src/` | Remover |
| Migrations NFC.APP | `backend/src/main/resources/db/` | Remover |
| Docker Compose (old) | `compose.yml` | Substituir |
| GitHub Workflows | `.github/workflows/` | Remover/atualizar |

### 🟡 Recém-Adicionados (Noivos.APP)

| Componente | Localização | Status |
|-----------|------------|--------|
| Frontend index.html | `frontend/index.html` | ✅ Pronto |
| Backend placeholder | TBD | Planejado |
| New database schema | TBD | Planejado |

## Plano de Execução

### Fase 1: Inventário e Backup (Em Progresso)

- [x] Backup Git (tag: `nfc-app-discontinuation-backup`)
- [ ] SSH: Inventariar containers/volumes
- [ ] SSH: Backup completo de configs e dados
- [ ] SSH: Relatório de estado

### Fase 2: Remover Código Legado (Próxima)

- [ ] Remover `frontend/src/` e Angular config
- [ ] Remover `backend/` completo
- [ ] Remover migrations Flyway
- [ ] Remover workflows CI/CD antigos
- [ ] Limpar `.gitignore`, `.env.example`

### Fase 3: Configurar Infraestrutura (Em Seguida)

- [ ] SSH: Parar containers NFC.APP
- [ ] SSH: Backup PostgreSQL volume
- [ ] SSH: Remover containers antigos
- [ ] SSH: Resetar banco de dados
- [ ] SSH: Configurar Caddy para `noivos.app.br`
- [ ] Route 53: Criar registros DNS
  - `noivos.app.br` A → 52.67.251.194
  - `*.noivos.app.br` A → 52.67.251.194
- [ ] Caddy: Validação DNS-01 para certificado wildcard

### Fase 4: Novo Frontend (Em Seguida)

- [ ] Criar estrutura Angular minimal
- [ ] Hospedar `index.html` em `/srv/frontend/`
- [ ] Configurar Caddy para servir static files
- [ ] Testar acesso via `fabricioemaiara.noivos.app.br`

### Fase 5: Validação (Final)

- [ ] Validar DNS propagação
- [ ] Validar HTTPS/certificado wildcard
- [ ] Testar todos os subdomínios
- [ ] Atualizar documentação

## Domínios e Subdomínios

**Domínio Principal:** `noivos.app.br`  
**Wildcard:** `*.noivos.app.br`  
**Primeira Instância:** `fabricioemaiara.noivos.app.br`

## Certificados SSL/TLS

- **Provider:** Let's Encrypt
- **Tipo:** Wildcard certificate
- **Validação:** DNS-01 via Route 53
- **Auto-renew:** Configurar no Caddy

## Dados Preservados

Backup completo dos dados de produção será armazenado:
- Configurações Caddy/Nginx
- Certificados SSL
- PostgreSQL dump (se aplicável)
- Histórico do git (branch master intacto)

## Notas Importantes

1. **Branch Principal Protegida:** Nenhuma mudança em `master` durante esta migração
2. **Ponto de Reversão:** Tag Git `nfc-app-discontinuation-backup`
3. **DNS Propagation:** Levar até 24h após configuração Route 53
4. **Certificado Wildcard:** Exige validação DNS-01, não apenas apontamento A

## Checklist Final

- [ ] Todos os backups confirmados
- [ ] DNS validado em Route 53
- [ ] HTTPS funcionando com certificado wildcard
- [ ] Frontend acessível via `fabricioemaiara.noivos.app.br`
- [ ] Documentação atualizada
- [ ] PR criado para revisar mudanças
- [ ] Merge em master após validação
