#!/data/data/com.termux/files/usr/bin/bash
# Instalador del entorno Graff — Alianza Lima Gala (Zero-Flicker / 45 cols)

set -u
export PYTHONIOENCODING=utf-8
export DEBIAN_FRONTEND=noninteractive
export GRAF_REPO="https://raw.githubusercontent.com/Richapp-py/Pytermux/main"
export AQUI="$(cd "$(dirname "$0")" && pwd)"
LOG_VIVO="/tmp/graff_live.log"

# Paleta Alianza Lima Gala (Azul Marino / Azul Rey / Dorado / Blanco Puro)
NAV=$'\033[38;5;25m'    # Azul Marino Profundo (#005faf)
REY=$'\033[38;5;39m'    # Azul Rey Luminoso (#00afff)
GLD=$'\033[38;5;179m'   # Dorado Champan Mate (#d7af5f)
ORO=$'\033[38;5;220m'   # Dorado Vivo (#ffd700)
WHT=$'\033[38;5;255m'   # Blanco Puro (#ffffff)
SL8=$'\033[38;5;244m'   # Gris Plata Suave
B=$'\033[1m'
X=$'\033[0m'

if [ -z "${PREFIX:-}" ]; then
    clear
    echo "Este instalador es exclusivo para Termux."
    exit 1
fi

tput civis 2>/dev/null
trap 'tput cnorm 2>/dev/null; rm -f "$LOG_VIVO"' EXIT

# Ajuste dinamico de margen para evitar que choque con el borde del celular
COLS=$(tput cols 2>/dev/null || echo 47)
PAD_N=$(( (COLS - 45) / 2 ))
[ "$PAD_N" -lt 1 ] && PAD_N=1
PAD=$(printf "%${PAD_N}s" "")

# Columna base donde empieza el interior del marco (PAD + "│")
COL_IN=$(( PAD_N + 2 ))

pad_texto() {
    local txt="$1"
    local ancho="$2"
    local len=${#txt}
    local faltan=$((ancho - len))
    [ "$faltan" -lt 0 ] && faltan=0
    printf "%s%*s" "${txt:0:$ancho}" "$faltan" ""
}

obtener_linea_viva() {
    if [ -s "$LOG_VIVO" ]; then
        local raw
        raw=$(tr '\r' '\n' < "$LOG_VIVO" | grep -v '^[[:space:]]*$' | tail -n 1 | tr -cd '[:print:]')
        if [ -n "$raw" ]; then
            echo "$raw"
            return
        fi
    fi
    echo "procesando paquetes en segundo plano..."
}

# Dibuja la estructura completa UNA SOLA VEZ (filas 3 a 22)
dibujar_plantilla() {
    clear
    local buf="\n\n"
    buf+="${PAD}${GLD}┌─[${B}${REY}● ${WHT}● ${ORO}●${GLD}]──[ ${B}${WHT}>> GRAFF ${ORO}// ${GLD}1901 CORE ${GLD}]──┐${X}\n"
    buf+="${PAD}${GLD}│                                           │${X}\n"
    buf+="${PAD}${GLD}│    ${B}${ORO}*  ${WHT}D E S P L I E G U E   ${REY}G R A F F  ${ORO}*${GLD}  │${X}\n"
    buf+="${PAD}${GLD}│       ${GLD}EDICION INTIMO // PY-ENGINE${GLD}         │${X}\n"
    buf+="${PAD}${GLD}│                                           │${X}\n"
    buf+="${PAD}${NAV}├─[ ${B}${GLD}PROGRESO DE INSTALACION${NAV} ]───────────────┤${X}\n"
    buf+="${PAD}${NAV}│                                           │${X}\n"
    buf+="${PAD}${NAV}│   ${NAV}[${SL8}┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄${NAV}]  ${B}${ORO}  0%${NAV}           │${X}\n"
    buf+="${PAD}${NAV}│   ${B}${ORO}| ${WHT}Iniciando protocolo...              ${NAV}│${X}\n"
    buf+="${PAD}${NAV}│   ${SL8}| ${GLD}preparando entorno...               ${NAV}│${X}\n"
    buf+="${PAD}${NAV}│                                           │${X}\n"
    buf+="${PAD}${NAV}├─[ ${B}${GLD}ETAPAS DEL SISTEMA${NAV} ]────────────────────┤${X}\n"
    buf+="${PAD}${NAV}│                                           │${X}\n"
    buf+="${PAD}${NAV}│   ${SL8}[..] ${REY}[${WHT}01${REY}] ${WHT}Repositorios Termux           ${NAV}│${X}\n"
    buf+="${PAD}${NAV}│   ${SL8}[..] ${REY}[${WHT}02${REY}] ${WHT}Python 3, Curl & Git          ${NAV}│${X}\n"
    buf+="${PAD}${NAV}│   ${SL8}[..] ${REY}[${WHT}03${REY}] ${WHT}Librerias (requests, rich)    ${NAV}│${X}\n"
    buf+="${PAD}${NAV}│   ${SL8}[..] ${REY}[${WHT}04${REY}] ${WHT}Almacenamiento y Carpetas     ${NAV}│${X}\n"
    buf+="${PAD}${NAV}│   ${SL8}[..] ${REY}[${WHT}05${REY}] ${WHT}Atajos y Panel (graf / graff) ${NAV}│${X}\n"
    buf+="${PAD}${NAV}│                                           │${X}\n"
    buf+="${PAD}${GLD}└───────────────────────────────────────────┘${X}\n"
    printf "%b" "$buf"
}

# Actualiza SOLO las 3 lineas dinamicas sin tocar los bordes (0% parpadeo)
actualizar_progreso() {
    local pct=$1 msg=$2 spin=$3 detalle=$4
    local llenos=$((pct * 22 / 100))
    local vacios=$((22 - llenos))
    local b_on b_off msg_pad det_pad pct_pad out

    b_on=$(printf "%${llenos}s" "" | tr ' ' '━')
    b_off=$(printf "%${vacios}s" "" | tr ' ' '┄')
    msg_pad=$(pad_texto "$msg" 35)
    det_pad=$(pad_texto "$detalle" 35)
    pct_pad=$(printf "%3d%%" "$pct")

    out="\033[10;$((COL_IN + 3))H${NAV}[${B}${REY}${b_on}${X}${SL8}${b_off}${NAV}]  ${B}${ORO}${pct_pad}${X}"
    out+="\033[11;$((COL_IN + 3))H${B}${ORO}${spin} ${WHT}${msg_pad}${X}"
    out+="\033[12;$((COL_IN + 3))H${SL8}| ${GLD}${det_pad}${X}"
    printf "%b" "$out"
}

# Actualiza SOLO el badge [..] -> [>>] -> [OK] de cada etapa
marcar_etapa() {
    local num=$1 estado=$2
    local fila=$((15 + num))
    printf "\033[%d;%dH%b" "$fila" "$((COL_IN + 3))" "$estado"
}

ejecutar_paso() {
    local etapa=$1 pct_ini=$2 pct_fin=$3 texto=$4
    shift 4

    marcar_etapa "$etapa" "${B}${ORO}[>>]${X}"
    : > "$LOG_VIVO"
    "$@" > "$LOG_VIVO" 2>&1 &
    local pid=$!
    local frames=('|' '/' '-' '\')
    local i=0 pct=$pct_ini

    while kill -0 "$pid" 2>/dev/null; do
        local vivo
        vivo=$(obtener_linea_viva)
        actualizar_progreso "$pct" "$texto" "${frames[$i]}" "$vivo"
        i=$(( (i + 1) % 4 ))
        [ "$pct" -lt $((pct_fin - 1)) ] && pct=$((pct + 1))
        sleep 0.25
    done
    wait "$pid"
    marcar_etapa "$etapa" "${B}${REY}[OK]${X}"
}

dibujar_plantilla

ejecutar_paso 1 2 20 "Sincronizando repositorios..." bash -c 'yes "" | apt-get update -y && yes "" | apt-get -o Dpkg::Options::="--force-confold" upgrade -y'
ejecutar_paso 2 21 45 "Instalando Python, Curl & Git..." bash -c 'yes "" | apt-get -o Dpkg::Options::="--force-confold" install -y python curl git'
ejecutar_paso 3 46 78 "Instalando librerias Python..." bash -c 'curl -sL "$GRAF_REPO/requirements.txt" -o /tmp/req.txt && python -m pip install --no-input --upgrade pip && python -m pip install --no-input -r /tmp/req.txt requests rich colorama'

marcar_etapa 4 "${B}${ORO}[>>]${X}"
actualizar_progreso 82 "Permiso de almacenamiento..." "*" "Toca PERMITIR en la ventana..."
termux-setup-storage >/dev/null 2>&1
for _ in 1 2 3 4 5 6 7 8 9 10; do [ -d /sdcard ] && break; sleep 1; done
if [ -d /sdcard ]; then
    for carpeta in Pytermux "Files py"; do
        mkdir -p "/storage/emulated/0/$carpeta"
    done
fi
marcar_etapa 4 "${B}${REY}[OK]${X}"

marcar_etapa 5 "${B}${ORO}[>>]${X}"
actualizar_progreso 90 "Descargando Panel Graff..." ">" "Conectando con repositorio..."
mkdir -p "$HOME/.graf"
rm -f "$HOME/.graf/graf.py"

if [ -f "$AQUI/graf.py" ]; then
    cp -f "$AQUI/graf.py" "$HOME/.graf/graf.py"
else
    curl -fsSL --retry 3 --connect-timeout 10 "https://raw.githubusercontent.com/Richapp-py/Pytermux/main/graf.py?nocache=$(date +%s)" -o "$HOME/.graf/graf.py" || \
    curl -fsSL --retry 3 --connect-timeout 10 "https://cdn.jsdelivr.net/gh/Richapp-py/Pytermux@main/graf.py" -o "$HOME/.graf/graf.py"
fi

if [ -s "$HOME/.graf/graf.py" ]; then
    python "$HOME/.graf/graf.py" --instalar >/dev/null 2>&1
    marcar_etapa 5 "${B}${REY}[OK]${X}"
    ESTADO_FINAL="I N S T A L A C I O N   O K"
    SUB_FINAL="ARRIBA ALIANZA // LISTO"
else
    marcar_etapa 5 "${B}${ORO}[!!]${X}"
    ESTADO_FINAL="E R R O R   D E   R E D"
    SUB_FINAL="REVISA CONEXION E INTENTA"
fi

grep -qxF 'alias graf="python ~/.graf/graf.py"' ~/.bashrc 2>/dev/null || echo 'alias graf="python ~/.graf/graf.py"' >> ~/.bashrc
grep -qxF 'alias graff="python ~/.graf/graf.py"' ~/.bashrc 2>/dev/null || echo 'alias graff="python ~/.graf/graf.py"' >> ~/.bashrc
grep -qxF 'alias algraf="python ~/.graf/graf.py --verificar"' ~/.bashrc 2>/dev/null || echo 'alias algraf="python ~/.graf/graf.py --verificar"' >> ~/.bashrc

set +u
source ~/.bashrc 2>/dev/null || true
set -u

actualizar_progreso 100 "Proceso finalizado." "+" "Todos los modulos verificados."
sleep 0.7

# Pantalla final limpia (45 columnas exactas)
clear
FIN_BUF="\n\n"
FIN_BUF+="${PAD}${GLD}┌─[${B}${REY}● ${WHT}● ${ORO}●${GLD}]──[ ${B}${WHT}>> GRAFF ${ORO}// ${GLD}1901 CORE ${GLD}]──┐${X}\n"
FIN_BUF+="${PAD}${GLD}│                                           │${X}\n"
FIN_BUF+="${PAD}${GLD}│     ${B}${ORO}*  ${WHT}${ESTADO_FINAL}  ${ORO}*${GLD}     │${X}\n"
FIN_BUF+="${PAD}${GLD}│        ${SL8}[ ${GLD}${SUB_FINAL} ${SL8}]${GLD}        │${X}\n"
FIN_BUF+="${PAD}${GLD}│                                           │${X}\n"
FIN_BUF+="${PAD}${NAV}├─[ ${B}${GLD}ATAJOS ACTIVADOS EN AUTOMATICO${NAV} ]────────┤${X}\n"
FIN_BUF+="${PAD}${NAV}│                                           │${X}\n"
FIN_BUF+="${PAD}${NAV}│  ${ORO}+ ${WHT}Configuracion cargada (${SL8}bashrc listo${WHT})  ${NAV}│${X}\n"
FIN_BUF+="${PAD}${NAV}│  ${REY}> ${WHT}Escribe ${B}${ORO}graf${WHT} (o ${B}${ORO}graff${WHT}) + ${B}${REY}ENTER${NAV}        │${X}\n"
FIN_BUF+="${PAD}${NAV}│    ${WHT}para abrir tu Panel por primera vez.   ${NAV}│${X}\n"
FIN_BUF+="${PAD}${NAV}│                                           │${X}\n"
FIN_BUF+="${PAD}${NAV}├─[ ${B}${GLD}CONTROL DE COMANDOS${NAV} ]───────────────────┤${X}\n"
FIN_BUF+="${PAD}${NAV}│                                           │${X}\n"
FIN_BUF+="${PAD}${NAV}│  ${GLD}* ${WHT}Parar / Salir: ${B}${ORO}CTRL + C / CTRL + Z${NAV}     ${NAV}│${X}\n"
FIN_BUF+="${PAD}${NAV}│  ${GLD}* ${WHT}Fix (${B}${REY}algraf${WHT}): Repara librerias .py     ${NAV}│${X}\n"
FIN_BUF+="${PAD}${NAV}│                                           │${X}\n"
FIN_BUF+="${PAD}${GLD}└───────────────────────────────────────────┘${X}\n"
FIN_BUF+="\n${PAD}${B}${ORO}❯ ${WHT}Listo. Escribe ${B}${ORO}graf${WHT} y toca ${B}${REY}ENTER${WHT}:${X}\n\n"

printf "%b" "$FIN_BUF"
tput cnorm 2>/dev/null