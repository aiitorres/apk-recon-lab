#!/usr/bin/env bash
#
# analyze.sh — Decompila un APK con apktool y jadx, y genera un reporte base.
#
# Uso:
#   ./scripts/analyze.sh samples/mi-app.apk
#
# Requisitos: apktool, jadx, unzip, grep (coreutils estándar)

set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Uso: $0 <ruta-al-apk>" >&2
  exit 1
fi

APK_PATH="$1"
if [[ ! -f "$APK_PATH" ]]; then
  echo "No existe el archivo: $APK_PATH" >&2
  exit 1
fi

APK_NAME="$(basename "$APK_PATH" .apk)"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APKTOOL_OUT="$ROOT_DIR/decompiled/apktool/$APK_NAME"
JADX_OUT="$ROOT_DIR/decompiled/jadx/$APK_NAME"
REPORT="$ROOT_DIR/reports/$APK_NAME.md"

echo "[*] Analizando: $APK_PATH"
mkdir -p "$ROOT_DIR/reports"

echo "[*] Corriendo apktool..."
rm -rf "$APKTOOL_OUT"
apktool d -f -o "$APKTOOL_OUT" "$APK_PATH"

echo "[*] Corriendo jadx..."
rm -rf "$JADX_OUT"
jadx -d "$JADX_OUT" "$APK_PATH" || echo "[!] jadx terminó con advertencias (revisa $JADX_OUT)"

MANIFEST="$APKTOOL_OUT/AndroidManifest.xml"

{
  echo "# Reporte: $APK_NAME"
  echo
  echo "Generado: $(date -u +"%Y-%m-%d %H:%M:%S UTC")"
  echo
  echo "## Permisos declarados"
  echo '```'
  grep -o 'android:name="android.permission[^"]*"' "$MANIFEST" 2>/dev/null | sed 's/android:name=//' || echo "(ninguno encontrado / manifest no legible)"
  echo '```'
  echo
  echo "## Flags de seguridad en <application>"
  echo '```'
  grep -E 'android:(debuggable|allowBackup|usesCleartextTraffic)="[^"]*"' "$MANIFEST" 2>/dev/null || echo "(no se encontraron flags explícitos — revisar manualmente)"
  echo '```'
  echo
  echo "## Componentes exportados (activity/service/receiver/provider)"
  echo '```'
  grep -B2 'android:exported="true"' "$MANIFEST" 2>/dev/null | grep -E '<(activity|service|receiver|provider)' || echo "(ninguno detectado por este grep simple — revisar manualmente)"
  echo '```'
  echo
  echo "## Posibles secretos / strings sospechosos (heurística simple)"
  echo '```'
  grep -rniE "(api[_-]?key|secret|password|token|aws_access|private_key)" "$JADX_OUT" 2>/dev/null | grep -v "Binary file" | head -50 || echo "(nada encontrado con esta heurística)"
  echo '```'
  echo
  echo "## Próximos pasos sugeridos"
  echo "- [ ] Revisar \`decompiled/apktool/$APK_NAME/AndroidManifest.xml\` completo"
  echo "- [ ] Leer código fuente reconstruido en \`decompiled/jadx/$APK_NAME/\`"
  echo "- [ ] Revisar \`res/xml/network_security_config.xml\` si existe"
  echo "- [ ] Confirmar manualmente cada posible secreto listado arriba (los falsos positivos son comunes)"
} > "$REPORT"

echo "[*] Reporte generado en: $REPORT"
