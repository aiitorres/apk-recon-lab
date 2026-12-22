# APK Recon Lab

Proyecto personal de ingeniería inversa y análisis estático/dinámico de **APKs propias** (apps que desarrollo o controlo). Pensado como laboratorio de aprendizaje de seguridad móvil Android, en la línea de mis prácticas de CTF.

> ⚠️ **Alcance**: este repositorio es para analizar aplicaciones de las que soy autor o para las que tengo autorización explícita. No está pensado para analizar o modificar apps de terceros sin permiso.

## Estructura

```
apk-recon-lab/
├── samples/              # APKs de entrada (gitignored por defecto)
├── decompiled/
│   ├── apktool/          # Salida de apktool (recursos + smali)
│   └── jadx/             # Salida de jadx (código Java reconstruido)
├── scripts/              # Scripts de automatización
├── reports/              # Notas y hallazgos por APK analizado
└── docs/                 # Documentación y checklist de análisis
```

## Requisitos

- [apktool](https://apktool.org/) — desempaquetado de recursos y smali
- [jadx](https://github.com/skylot/jadx) — decompilación a Java legible
- Java 11+
- (Opcional) `adb` y un emulador/dispositivo rooteado para análisis dinámico

Instalación rápida (Debian/Ubuntu):

```bash
sudo apt install -y default-jdk unzip
# apktool
curl -L -o /usr/local/bin/apktool https://raw.githubusercontent.com/iBotPeaches/Apktool/master/scripts/linux/apktool
curl -L -o /usr/local/bin/apktool.jar https://bitbucket.org/iBotPeaches/apktool/downloads/apktool_2.9.3.jar
chmod +x /usr/local/bin/apktool
# jadx
curl -L -o jadx.zip https://github.com/skylot/jadx/releases/latest/download/jadx-1.5.0.zip
unzip jadx.zip -d /usr/local/jadx && ln -s /usr/local/jadx/bin/jadx /usr/local/bin/jadx
```

## Uso

```bash
# Coloca el APK a analizar en samples/
cp /ruta/a/mi-app.apk samples/

# Corre ambos decompiladores y genera un reporte base
./scripts/analyze.sh samples/mi-app.apk
```

Esto genera:
- `decompiled/apktool/<nombre>/` — recursos, AndroidManifest.xml legible, smali
- `decompiled/jadx/<nombre>/` — código Java reconstruido
- `reports/<nombre>.md` — resumen inicial (permisos, componentes exportados, strings sospechosos)

## Checklist de análisis (ver `docs/checklist.md`)

1. Manifest: permisos, actividades/servicios/receivers exportados, `debuggable`, `allowBackup`
2. Hardcoded secrets / API keys en strings y recursos
3. Configuración de red (`network_security_config.xml`, cleartext traffic)
4. Lógica de validación de licencia / ofuscación
5. Almacenamiento inseguro (SharedPreferences, SQLite sin cifrar)
6. Puntos de entrada para análisis dinámico con Frida

## Licencia

Uso personal / educativo.
