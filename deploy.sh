#!/bin/bash
set -e

echo "╔════════════════════════════════════════════════════════╗"
echo "║   DEPLOY NOIVOS.APP - PASSO A PASSO                   ║"
echo "╚════════════════════════════════════════════════════════╝"
echo ""

# Step 1: Stop old containers
echo "1️⃣  Parando containers antigos do NFC.APP..."
cd ~/nfcapp-production 2>/dev/null && docker compose down -v || echo "   ✓ Nenhum container anterior"
echo ""

# Step 2: Create noivos-app folder
echo "2️⃣  Criando pasta ~/noivos-app..."
cd ~
mkdir -p noivos-app
cd noivos-app
echo "   ✓ Pasta criada"
echo ""

# Step 3: Clone repository
echo "3️⃣  Clonando repositório..."
git clone --branch feature/site-fabricio-maiara https://github.com/leoteixeiraa/nfc-app-br.git .
echo "   ✓ Repositório clonado"
echo ""

# Step 4: Check if .env exists
echo "4️⃣  Configurando .env..."
if [ -f .env ]; then
    echo "   ⚠️  .env já existe. Usando arquivo existente."
    echo "   📋 Conteúdo atual:"
    cat .env | sed 's/^/      /'
else
    echo "   ❌ .env não encontrado!"
    echo ""
    echo "   📝 Por favor, execute o comando abaixo no terminal:"
    echo ""
    echo "   cat > .env << 'ENDOFFILE'"
    echo "   APP_DOMAIN=noivos.app.br"
    echo "   AWS_ACCESS_KEY_ID=SUA_CHAVE_AWS"
    echo "   AWS_SECRET_ACCESS_KEY=SUA_CHAVE_SECRETA_AWS"
    echo "   AWS_REGION=us-east-1"
    echo "   HTTP_PORT=80"
    echo "   HTTPS_PORT=443"
    echo "   COMPOSE_PROJECT_NAME=noivos-app"
    echo "   ENDOFFILE"
    echo ""
    exit 1
fi
echo ""

# Step 5: Start Docker Compose
echo "5️⃣  Iniciando Docker Compose (HTTP - teste)..."
docker compose up -d
echo "   ✓ Containers iniciados"
echo ""

# Step 6: Check containers
echo "6️⃣  Verificando status dos containers..."
sleep 3
docker compose ps
echo ""

# Step 7: Test HTTP
echo "7️⃣  Testando acesso HTTP..."
sleep 2
if curl -sf http://localhost/ > /dev/null 2>&1; then
    echo "   ✓ HTTP funcionando!"
    curl -s http://localhost/ | head -20 | sed 's/^/      /'
else
    echo "   ❌ HTTP não respondendo"
    echo "   📋 Logs:"
    docker compose logs caddy | tail -20 | sed 's/^/      /'
fi
echo ""

# Step 8: Next steps
echo "╔════════════════════════════════════════════════════════╗"
echo "║   PRÓXIMOS PASSOS                                      ║"
echo "╚════════════════════════════════════════════════════════╝"
echo ""
echo "✅ HTTP (HTTP://localhost) testado"
echo ""
echo "⏭️  PRÓXIMAS AÇÕES:"
echo ""
echo "1️⃣  CONFIGURAR DNS (AWS Route 53) - FORA DO SERVIDOR"
echo "   • Acesse: https://console.aws.amazon.com/route53/"
echo "   • Crie registros A:"
echo "     - noivos.app.br → 52.67.251.194"
echo "     - *.noivos.app.br → 52.67.251.194"
echo "   • Aguarde propagação (5-24h)"
echo ""
echo "2️⃣  VALIDAR DNS (após propagação)"
echo "   nslookup noivos.app.br 8.8.8.8"
echo "   # Deve retornar: 52.67.251.194"
echo ""
echo "3️⃣  INICIAR COM PRODUÇÃO (HTTPS + Let's Encrypt)"
echo "   docker compose down"
echo "   docker compose -f compose.yml -f compose.prod.yml up -d --build"
echo "   docker compose logs -f caddy"
echo ""
echo "4️⃣  VALIDAR HTTPS (após certificado ser emitido)"
echo "   curl https://noivos.app.br/"
echo "   curl https://fabricioemaiara.noivos.app.br/"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "📝 Status dos containers:"
docker compose ps
echo ""
