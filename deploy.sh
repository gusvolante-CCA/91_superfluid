#!/bin/bash
set -euo pipefail

RPC_URL="http://127.0.0.1:8545"
PRIVATE_KEY="0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80"

CONFIG_FILE="web/src/config/web3.ts"
BACKUP_FILE="${CONFIG_FILE}.bak"

# Volver al cwd original pase lo que pase
ROOT_DIR="$(pwd)"
cleanup() { cd "$ROOT_DIR" >/dev/null 2>&1 || true; }
trap cleanup EXIT

echo "===================================="
echo "Deploying contracts..."
echo "===================================="

cd sc

OUTPUT="$(forge script script/DeployAll.s.sol:DeployAllScript \
  --rpc-url "$RPC_URL" \
  --private-key "$PRIVATE_KEY" \
  --broadcast 2>&1)"

echo "$OUTPUT"

cd "$ROOT_DIR"

echo "===================================="
echo "Extracting addresses..."
echo "===================================="

# Normaliza CRLF -> LF y elimina ANSI (colores) para que grep matchee siempre
OUTPUT_CLEAN="$(printf "%s" "$OUTPUT" \
  | tr -d '\r' \
  | sed -r 's/\x1B\[[0-9;]*[[:alpha:]]//g')"

# Extrae el primer address 0x...40hex de la línea objetivo (más robusto que $NF)
EURO="$(printf "%s\n" "$OUTPUT_CLEAN" \
  | grep -E "Euro token deployed at:" \
  | tail -n 1 \
  | grep -Eo '0x[a-fA-F0-9]{40}' \
  | head -n 1 || true)"

EUROX="$(printf "%s\n" "$OUTPUT_CLEAN" \
  | grep -E "(EURx Super Token created at:|EuroX SuperToken created at:)" \
  | tail -n 1 \
  | grep -Eo '0x[a-fA-F0-9]{40}' \
  | head -n 1 || true)"

# Trim (por si viniera con espacios)
EURO="$(echo "${EURO:-}" | xargs || true)"
EUROX="$(echo "${EUROX:-}" | xargs || true)"

# Validación fuerte de addresses
is_addr() { [[ "$1" =~ ^0x[a-fA-F0-9]{40}$ ]]; }

if ! is_addr "$EURO" || ! is_addr "$EUROX"; then
  echo "❌ Error: Could not extract valid contract addresses."
  echo "Debug: EURO='${EURO:-}' EUROX='${EUROX:-}'"
  exit 1
fi

echo "Euro:  $EURO"
echo "EuroX: $EUROX"

echo "===================================="
echo "Updating web3.ts..."
echo "===================================="

if [[ ! -f "$CONFIG_FILE" ]]; then
  echo "❌ Error: Config file not found: $CONFIG_FILE"
  exit 1
fi

# Backup explícito
cp "$CONFIG_FILE" "$BACKUP_FILE"

# Si algo falla desde acá, restaurar backup
trap 'echo "❌ Failed. Restoring backup..."; cp "$BACKUP_FILE" "$CONFIG_FILE"; exit 1' ERR

# Reemplazo (sin espacios dentro de comillas)
sed -i.bak "s|export const euroAddress = '.*';|export const euroAddress = '$EURO';|g" "$CONFIG_FILE"
sed -i.bak "s|export const euroXAddress = '.*';|export const euroXAddress = '$EUROX';|g" "$CONFIG_FILE"
rm -f "${CONFIG_FILE}.bak"

# Validación robusta: verificar que las direcciones sean válidas (0x + 40 hex)

# Extrae valores desde web3.ts
EURO_IN_FILE=$(sed -n "s/^export const euroAddress = '\(.*\)';/\1/p" "$CONFIG_FILE" | head -n 1)
EUROX_IN_FILE=$(sed -n "s/^export const euroXAddress = '\(.*\)';/\1/p" "$CONFIG_FILE" | head -n 1)

# Limpia posibles CRLF o espacios invisibles
EEURO_IN_FILE=$(echo "${EURO_IN_FILE:-}" | tr -d '\r' | xargs)
EUROX_IN_FILE=$(echo "${EUROX_IN_FILE:-}" | tr -d '\r' | xargs)

# Validación estricta formato address
if ! [[ "$EURO_IN_FILE" =~ ^0x[0-9a-fA-F]{40}$ ]]; then
  echo "❌ Invalid euroAddress in web3.ts: '$EURO_IN_FILE'"
  cp "$BACKUP_FILE" "$CONFIG_FILE"
  exit 1
fi

if ! [[ "$EUROX_IN_FILE" =~ ^0x[0-9a-fA-F]{40}$ ]]; then
  echo "❌ Invalid euroXAddress in web3.ts: '$EUROX_IN_FILE'"
  cp "$BACKUP_FILE" "$CONFIG_FILE"
  exit 1
fi

echo "5:export const euroAddress = '$EURO_IN_FILE';"
echo "6:export const euroXAddress = '$EUROX_IN_FILE';"

# Si todo OK, limpiás backup y sacás el trap
trap - ERR
rm -f "$BACKUP_FILE"

echo "✅ web3.ts updated successfully!"
echo "Done."
