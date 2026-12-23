# Noivos.APP

Plataforma para hospedar listas de presentes de casamento (wedding gift registries) com suporte a múltiplos casais via subdomínios.

## Stack

- Frontend: HTML estático + SPA routing via Caddy
- Infraestrutura: Docker Compose, Caddy (reverse proxy + HTTPS)
- Certificados: Let's Encrypt com DNS-01 (Route 53)
- Hospedagem: VPS Ubuntu com IP estático

## Pré-requisitos

Para desenvolvimento/teste: Docker Engine com Docker Compose v2.  
Para produção: VPS Ubuntu com Docker, AWS Route 53 (para DNS-01).

## Estrutura

```text
frontend/                 Arquivos estáticos por casal
├── index.html            (padrão global)
├── fabricioemaiara/      (Mayara & Fabrício)
│   ├── index.html
│   └── assets/
└── ...                   (próximos casais)

infrastructure/caddy/     Configuração Caddy (desenvolvimento + produção)
infrastructure/scripts/   Scripts de backup/restauração (futuros)
.github/workflows/        CI/CD (a ser configurado)
compose.yml               Stack local
compose.prod.yml          Sobrescritas para HTTPS com Route 53
.env.example              Modelo de configuração
```

## Configuração e Inicialização Local

1. Copie `.env.example` para `.env` e configure `APP_DOMAIN=localhost` para testes locais.
2. Na raiz do projeto, execute:

```sh
docker compose up -d
```

Caddy estará em `http://localhost/` servindo o index.html.

## Produção (VPS)

1. Configure `.env` com:
   - `APP_DOMAIN=noivos.app.br`
   - Credenciais AWS Route 53 (IAM user com permissão DNS)

2. Configure DNS em Route 53:
   - `noivos.app.br` A → 52.67.251.194
   - `*.noivos.app.br` A → 52.67.251.194

3. Libere portas 80/443 no firewall (SSH já configurado).

4. Deploy:
   ```sh
   docker compose -f compose.yml -f compose.prod.yml up -d --build
   ```

Certificados wildcard são emitidos e renovados automaticamente.

## Adicionar Novo Casal

1. Crie `frontend/{casal-nome}/index.html`
2. Configure DNS (se usar novo subdomínio)
3. Pronto! Caddy redireciona `{casal-nome}.noivos.app.br/*` automaticamente

Exemplo:
```bash
mkdir -p frontend/joao-maria
# Copie ou crie o index.html específico
```

## Logs e Operações

```bash
# Todos os serviços
docker compose logs -f

# Apenas Caddy
docker compose logs -f caddy

# Status
docker compose ps

# Parar
docker compose down
```

## Notas Importantes

- **Branch de trabalho**: `feature/site-fabricio-maiara` (não alterar `master`)
- **Domínio**: `noivos.app.br` com suporte a wildcard `*.noivos.app.br`
- **Certificados**: Let's Encrypt via DNS-01 (Route 53)
- **Dados**: Sem banco de dados obrigatório (apenas arquivos estáticos)

## Próximos Passos

- [ ] Testar configuração DNS em Route 53
- [ ] Validar certificado wildcard em produção
- [ ] Adicionar CI/CD (GitHub Actions)
- [ ] Implementar autenticação de casal (opcional)
- [ ] Integrar com sistema de pagamentos Pix (futuro)
