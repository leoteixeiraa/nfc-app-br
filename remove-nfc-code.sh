#!/bin/bash
# Script to remove NFC.APP code from repository
# This script should be run AFTER the SSH backup is complete
# It will remove all NFC.APP specific code, leaving infrastructure intact

set -e

echo "=== NFC.APP Code Removal Script ==="
echo "Branch: feature/site-fabricio-maiara"
echo ""

# Confirm we're on the correct branch
CURRENT_BRANCH=$(git branch --show-current)
if [ "$CURRENT_BRANCH" != "feature/site-fabricio-maiara" ]; then
  echo "ERROR: Not on feature/site-fabricio-maiara branch (current: $CURRENT_BRANCH)"
  exit 1
fi

echo "✓ Confirmed on correct branch: $CURRENT_BRANCH"
echo ""

# Step 1: Remove backend code
echo "[1/5] Removing backend/ directory..."
git rm -r backend/
echo "✓ Backend removed"

# Step 2: Remove frontend source code (keep index.html)
echo "[2/5] Removing frontend/src/ and config files..."
git rm -r frontend/src/
git rm frontend/package.json
git rm frontend/package-lock.json
git rm frontend/angular.json
git rm frontend/tsconfig.json
git rm frontend/tsconfig.app.json
git rm frontend/tsconfig.spec.json
git rm frontend/karma.conf.js
git rm frontend/Dockerfile
git rm frontend/docker-entrypoint.sh
git rm frontend/.angular/ 2>/dev/null || true
git rm -r frontend/.angular/ 2>/dev/null || true
echo "✓ Frontend source code removed (index.html preserved)"

# Step 3: Remove CI/CD workflows
echo "[3/5] Removing .github/workflows/..."
git rm -r .github/workflows/
mkdir -p .github
echo "# Workflows will be added for Noivos.APP" > .github/README.md
git add .github/README.md
echo "✓ CI/CD workflows removed"

# Step 4: Update .env.example (remove NFC.APP specific variables)
echo "[4/5] Updating .env.example..."
cat > .env.example << 'EOF'
# Noivos.APP Environment Configuration

# Domain and HTTPS
APP_DOMAIN=noivos.app.br
CADDY_DNS_API_TOKEN=your-route53-api-token-here

# Docker
COMPOSE_PROJECT_NAME=noivos-app

# Frontend
HTTP_PORT=80
HTTPS_PORT=443

# PostgreSQL (optional for future use)
POSTGRES_USER=postgres
POSTGRES_PASSWORD=change-me-to-strong-password
POSTGRES_DB=noivosapp

# Firebase (if needed for authentication)
FIREBASE_PROJECT_ID=your-firebase-project-id
FIREBASE_API_KEY=your-firebase-api-key
FIREBASE_AUTH_DOMAIN=your-firebase-auth-domain
FIREBASE_DATABASE_URL=your-firebase-database-url
FIREBASE_STORAGE_BUCKET=your-firebase-storage-bucket
FIREBASE_MESSAGING_SENDER_ID=your-messaging-sender-id
FIREBASE_APP_ID=your-firebase-app-id
EOF
git add .env.example
echo "✓ .env.example updated for Noivos.APP"

# Step 5: Update compose.yml to basic setup
echo "[5/5] Updating compose.yml for Noivos.APP..."
cat > compose.yml << 'EOF'
services:
  caddy:
    image: caddy:latest
    container_name: noivos-caddy
    ports:
      - "${HTTP_PORT:-80}:80"
      - "${HTTPS_PORT:-443}:443"
      - "443:443/udp"
    volumes:
      - ./infrastructure/caddy/Caddyfile:/etc/caddy/Caddyfile
      - caddy_data:/data
      - caddy_config:/config
      - ./frontend:/srv
    env_file: .env
    environment:
      APP_DOMAIN: ${APP_DOMAIN:-noivos.app.br}
    networks:
      - noivos-network
    restart: unless-stopped
    depends_on:
      - frontend

  frontend:
    build:
      context: ./frontend
      dockerfile: Dockerfile.static
    container_name: noivos-frontend
    volumes:
      - ./frontend:/srv
    networks:
      - noivos-network
    restart: unless-stopped

volumes:
  caddy_data:
  caddy_config:

networks:
  noivos-network:
    driver: bridge
EOF
git add compose.yml
echo "✓ compose.yml updated"

echo ""
echo "=== Removal Complete ==="
echo "Changed files ready to commit:"
git status --short

echo ""
echo "Next steps:"
echo "1. Review changes: git diff --cached"
echo "2. Commit: git commit -m 'refactor: remove NFC.APP code, prepare for Noivos.APP'"
echo "3. Push: git push origin feature/site-fabricio-maiara"
