#!/bin/bash  
set -e  
echo "=== Setting up openclaw command ==="  
WORKDIR="$(pwd)"  
mkdir -p /home/node/bin  
cat > /home/node/bin/openclaw << 'SCRIPT'  
#!/bin/sh  
exec node ${WORKDIR}/dist/index.js "$@"  
SCRIPT  
chmod +x /home/node/bin/openclaw  
ln -sf /home/node/bin/openclaw /home/node/bin/moltbot  
ln -sf /home/node/bin/openclaw /home/node/bin/clawdbot  
export PATH="/home/node/bin:$PATH"  
echo "openclaw command ready at /home/node/bin/openclaw"  
# Patch pi-ai library  
echo "=== Checking pi-ai library ==="  
PI_AI_FILE="/app/node_modules/.pnpm/@mariozechner+pi-ai@"*"/node_modules/@mariozechner/pi-ai/dist/providers/google-gemini-cli.js"  
if ls $PI_AI_FILE 1>/dev/null 2>&1; then  
  CURRENT_UA=$(grep -o 'antigravity/[0-9.]*' $PI_AI_FILE | head -1 || echo "")  
  if echo "$CURRENT_UA" | grep -q 'antigravity/1.11.5\|antigravity/1.12\|antigravity/1.13\|antigravity/1.14'; then  
    sed -i 's|antigravity/1.11.5 darwin/arm64|antigravity/1.15.8 linux/amd64|g' $PI_AI_FILE  
    sed -i 's|antigravity/1.12.[0-9]* [a-z]*/[a-z0-9]*|antigravity/1.15.8 linux/amd64|g' $PI_AI_FILE  
  fi  
fi  
# Create config with environment variables  
CONFIG_DIR="/home/node/.openclaw"  
CONFIG_FILE="$CONFIG_DIR/openclaw.json"  
mkdir -p "$CONFIG_DIR"  
chmod 700 "$CONFIG_DIR"  
rm -f "$CONFIG_FILE"  
echo "Creating config with hooks configuration..."  
cat > "$CONFIG_FILE" << EOF  
{  
  "hooks": {  
    "enabled": ${OPENCLAW_HOOKS_ENABLED:-true},  
    "token": "${OPENCLAW_HOOKS_TOKEN}",  
    "path": "/hooks"  
  },  
  "gateway": {  
    "controlUi": {  
      "allowInsecureAuth": true  
    }  
  }  
}  
EOF  
chmod 600 "$CONFIG_FILE"  
# Initialize workspace  
echo "=== Initializing workspace ==="  
WORKSPACE_DIR="${OPENCLAW_WORKSPACE_DIR:-/home/node/.openclaw/workspace}"  
mkdir -p "$WORKSPACE_DIR/memory"  
echo "Workspace ready at $WORKSPACE_DIR"  
exec node dist/index.js gateway --allow-unconfigured --bind "${OPENCLAW_GATEWAY_BIND}" --port "${OPENCLAW_GATEWAY_PORT}" --token "${OPENCLAW_GATEWAY_TOKEN}"  
