# Checklist de análisis de APK propio

## 1. Manifest (`AndroidManifest.xml`)
- [ ] `android:debuggable` — debe ser `false` en release
- [ ] `android:allowBackup` — considerar `false` si hay datos sensibles
- [ ] `android:usesCleartextTraffic` — debe ser `false` salvo excepción justificada
- [ ] Activities/Services/Receivers/Providers con `android:exported="true"` sin permiso/firma que los proteja
- [ ] Permisos peligrosos (`android.permission.*`) — ¿todos se usan realmente?
- [ ] `intent-filter` que acepten deep links sin validar origen

## 2. Código (jadx)
- [ ] Credenciales, API keys o tokens embebidos en código o recursos
- [ ] Uso de `SharedPreferences` para datos sensibles sin cifrar
- [ ] Bases de datos SQLite locales sin cifrar (SQLCipher ausente)
- [ ] Validación de certificado TLS (pinning) presente/ausente
- [ ] Lógica de licenciamiento / verificación de integridad (root detection, signature check)
- [ ] WebViews con `setJavaScriptEnabled(true)` + carga de contenido no confiable
- [ ] Uso de `Runtime.exec` / `ProcessBuilder` con entradas no sanitizadas

## 3. Red
- [ ] `res/xml/network_security_config.xml` — dominios con `cleartextTrafficPermitted="true"`
- [ ] Certificate pinning configurado correctamente
- [ ] Endpoints de API expuestos en claro dentro de strings/código

## 4. Almacenamiento
- [ ] Archivos en almacenamiento externo sin control de permisos
- [ ] Backups de Android (`adb backup`) exponiendo datos si `allowBackup=true`

## 5. Dinámico (solo en emulador/dispositivo propio, rooteado)
- [ ] Instrumentar con Frida para tracear llamadas de red/crypto
- [ ] Capturar tráfico con proxy (mitmproxy) para validar cifrado real
- [ ] Probar bypass de root detection / SSL pinning como ejercicio de aprendizaje

## Notas
Marcar cada punto solo tras confirmación manual — los greps automáticos en `scripts/analyze.sh` son heurísticas con falsos positivos/negativos.
