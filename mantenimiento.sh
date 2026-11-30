#!/data/data/com.termux/files/usr/bin/bash
# Detecta, abre en F-Droid, actualiza o borra Termux.
# Uso: mant [a|i|b|estado]

set -u
PAQUETE=com.termux
rojo=$'\033[91m'; blanco=$'\033[97m'; fin=$'\033[0m'

fila() { printf '%s│%s %-50s %s│%s\n' "$rojo" "$fin" "$1" "$rojo" "$fin"; }
titulo() { clear; printf '%s┌─[ mantenimiento ]───────────────────────────────────────┐%s\n' "$rojo" "$fin"; fila ""; fila "  $1"; fila ""; }

ESTABLE=$(curl -fsSL "https://f-droid.org/api/v1/packages/$PAQUETE" 2>/dev/null | python -c "import json,sys;print(json.load(sys.stdin)['suggestedVersionCode'])" 2>/dev/null || echo 1002)
ACTUAL=$(dumpsys package $PAQUETE 2>/dev/null | grep -m1 versionCode | tr -dc '0-9')
opcion=$(printf '%s' "${1:-}" | cut -c1 | tr 'A-Z' 'a-z')

abrir() {
    am start -a android.intent.action.VIEW -d "$1" >/dev/null 2>&1 \
    || am start -n com.android.vending/com.google.android.finsky.activities.MainActivity >/dev/null 2>&1 \
    || echo "Abre F-Droid manualmente."
}

normalizar() {
    command -v termux-fix-shebang >/dev/null 2>&1 && find "$PREFIX/bin" -maxdepth 1 -type f -exec termux-fix-shebang {} + >/dev/null 2>&1
    termux-reload-settings 2>/dev/null
    echo "✔ Shebangs corregidos y settings recargados"
}

while [ -z "$opcion" ] || [ "$opcion" = "x" ]; do
    titulo "MANTENIMIENTO DE TERMUX"
    fila "  Instalado: ${ACTUAL:-no detectado}"
    fila "  Último en F-Droid: $ESTABLE"
    fila ""
    if [ "${ACTUAL:-0}" -lt "$ESTABLE" ] 2>/dev/null; then
        fila "  ${blanco}Se puede actualizar ($ACTUAL → $ESTABLE)${fin}"
        fila ""
    fi
    fila "  [A] Actualizar por F-Droid"
    fila "  [I] Descargar e instalar la estable ($ESTABLE)"
    fila "  [B] Borrar Termux (conserva /sdcard)"
    fila "  [0] Salir"
    fila ""
    printf ' %s❯%s Opción: ' "$rojo" "$fin"
    read -r opcion
    opcion=$(printf '%s' "$opcion" | cut -c1 | tr 'A-Z' 'a-z')
    [ "$opcion" = "0" ] && exit 0

    case "$opcion" in
        a)
            echo "Abriendo F-Droid en Termux…"
            abrir "fdroid.app:$PAQUETE"
            echo "Pulsa Instalar/Actualizar, vuelve y elige [I] no hace falta; basta [N] para arreglar."
            ;;
        i)
            ruta="/sdcard/Download/termux-$ESTABLE.apk"
            echo "Descargando APK $ESTABLE…"
            curl -fL --progress-bar "https://f-droid.org/repo/${PAQUETE}_${ESTABLE}.apk" -o "$ruta" || { echo "Descarga fallida."; opcion=""; continue; }
            abrir "$ruta"
            echo "Pulsa Instalar en el instalador y vuelve."
            ;;
        b)
            echo "Se borrará Termux y sus paquetes. /sdcard se conserva."
            printf ' Escribe BORRAR: '; read -r confirmar
            [ "$confirmar" = "BORRAR" ] || { opcion=""; continue; }
            abrir "package:$PAQUETE"
            echo "Pulsa Desinstalar."
            ;;
        n)
            normalizar
            ;;
        *)
            echo "Opción inválida."
            ;;
    esac

    if [ "$opcion" != "n" ]; then
        printf ' ¿Corregir enlaces rotos tras volver? (s/N): '
        read -r fijar
        [ "$fijar" = "s" ] && normalizar
    fi
    opcion="x"
done

exec "$0"
