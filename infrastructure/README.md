# Infraestrutura Noivos.APP

## Topologia

O Caddy é o único serviço com portas públicas no host. Ele serve os arquivos estáticos de sites de casamento (wedding gift registries) dos casais. Suporta múltiplos subdomínios, cada um com seu próprio `index.html`.

## Produção e HTTPS

1. Configure `APP_DOMAIN=noivos.app.br` e as credenciais AWS Route 53 no `.env` da VPS:
   - `AWS_ACCESS_KEY_ID`
   - `AWS_SECRET_ACCESS_KEY`
   - `AWS_REGION` (padrão: us-east-1)

2. Configure os registros DNS no Route 53:
   - `A` record: `noivos.app.br` → 52.67.251.194
   - `A` record: `*.noivos.app.br` → 52.67.251.194

3. Libere TCP 80/443 e UDP 443 no firewall.

4. Inicie com:
   ```bash
   docker compose -f compose.yml -f compose.prod.yml up -d --build
   ```

O Caddyfile de produção usa o módulo Route 53 para DNS-01. Certificados wildcard são emitidos automaticamente via Let's Encrypt com validação DNS.

## Estrutura de Sites por Casal

Cada casal tem um subdomínio e uma pasta:

```
frontend/
├── index.html                 (global, pode ser substituído)
├── fabricioemaiara/
│   ├── index.html            (Mayara & Fabrício)
│   └── assets/
├── futurocasal/
│   ├── index.html
│   └── assets/
└── ...
```

Caddy redireciona `fabricioemaiara.noivos.app.br/*` para a pasta correspondente.

## Configuração Caddy

### Local (Caddyfile)

Servidor simples na porta 80 para desenvolvimento. Redireciona rotas não-arquivo para index.html (SPA).

### Produção (Caddyfile.prod)

- Wildcard domain: `{$APP_DOMAIN}, *.{$APP_DOMAIN}`
- HTTPS com Let's Encrypt
- DNS-01 via Route 53 (exige credenciais AWS)
- SPA routing automático

## Backup e Dados

Não há banco de dados obrigatório no Noivos.APP. Se no futuro for necessário:

- PostgreSQL pode ser adicionado ao compose.yml
- Backups: `bash infrastructure/scripts/backup.sh`
- Restauração: `bash infrastructure/scripts/restore.sh backups/arquivo.dump`

## Preparação de VPS

1. Instale Docker Engine e Docker Compose (repositórios oficiais).
2. Clone o repositório (branch main ou feature/site-fabricio-maiara).
3. Configure `.env` com domínio e credenciais AWS.
4. Libere SSH, HTTP, HTTPS no firewall.
5. Mantenha o sistema atualizado.
6. Monitore espaço em disco.

## Logs e Operações

```bash
# Todos os serviços
docker compose logs -f

# Apenas Caddy
docker compose logs -f caddy

# Status
docker compose ps

# Parar (preserva dados)
docker compose down

# Parar e remover volumes
docker compose down -v
```

## DNS e Certificados

- Let's Encrypt renova certificados automaticamente (Caddy gerencia).
- Route 53 requer credenciais IAM com permissão de edição DNS.
- Propagação DNS pode levar até 24h.
- Teste wildcard: `dig *.noivos.app.br @8.8.8.8`

## Adicionar Novo Casal

1. Crie pasta `frontend/novo-casal/`
2. Crie `frontend/novo-casal/index.html` com conteúdo específico
3. Configure DNS em Route 53 se usando novo subdomínio
4. Caddy redireciona automaticamente

Exemplo:
```bash
mkdir -p frontend/joao-maria
cp frontend/fabricioemaiara/index.html frontend/joao-maria/
# Editar conteúdo específico
```

## Segurança

- Nenhuma porta privada exposta (apenas 80/443)
- Caddy valida certificados automaticamente
- SPA routing restringe acesso a arquivos específicos
- Sem backend exposto

## Troubleshooting

**Certificado não emitido:**
- Verifique credenciais AWS em `.env`
- Confirme DNS apontando para o servidor
- Veja logs: `docker compose logs caddy`

**Site não acessível:**
- Teste DNS: `nslookup fabricioemaiara.noivos.app.br`
- Teste HTTP: `curl -v http://fabricioemaiara.noivos.app.br`
- Verifique firewall: `sudo ufw status`

**Cache antigo:**
- Limpe navegador (Ctrl+Shift+Del)
- Verifique headers Cache-Control em Caddyfile.prod
