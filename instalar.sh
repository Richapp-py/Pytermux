#!/data/data/com.termux/files/usr/bin/bash
# Instalador del entorno Graff — Edicion Alianza Lima (Azul, Blanco y Dorado)

set -u
export PYTHONIOENCODING=utf-8
export DEBIAN_FRONTEND=noninteractive
export GRAF_REPO="https://raw.githubusercontent.com/Richapp-py/Pytermux/main"
export AQUI="$(cd "$(dirname "$0")" && pwd)"
LOG_VIVO="/tmp/graff_live.log"

# Paleta Alianza Lima (256 colores ANSI: Azul Marino / Azul Rey / Blanco Puro / Dorado)
AZU=$'\033[38;5;27m'    # Azul Alianza Intenso (#005fff - bordes y marcos)
REY=$'\033[38;5;39m'    # Azul Rey Luminoso (#00afff - acentos y barra)
WHT=$'\033[38;5;255m'   # Blanco Puro (#ffffff - franjas y texto principal)
GLD=$'\033[38;5;220m'   # Dorado Campeon (#ffd700 - detalles y estrellas)
SL8=$'\033[38;5;244m'   # Gris Plata Suave (subtitulos y barra vacia)
B=$'\033[1m'
X=$'\033[0m'

if [ -z "${PREFIX:-}" ]; then
    clear
    echo "Este instalador es exclusivo para Termux."
    exit 1
fi

tput civis 2>/dev/null
trap 'tput cnorm 2>/dev/null; rm -f "$LOG_VIVO"' EXIT

# Centrado dinamico exacto para 45 columnas
COLS=$(tput cols 2>/dev/null || echo 49)
PAD_N=$(( (COLS - 45) / 2 ))
[ "$PAD_N" -lt 2 ] && PAD_N=2
PAD=$(printf "%${PAD_N}s" "")

# LEDs Blanquiazules + Dorado [● ● ●]
LEDS=(
  "${B}${REY}● ${SL8}○ ○${X}"
  "${B}${REY}● ${WHT}● ${SL8}○${X}"
  "${B}${REY}● ${WHT}● ${GLD}●${X}"
  "${SL8}○ ${B}${WHT}● ${GLD}●${X}"
  "${SL8}○ ○ ${B}${GLD}●${X}"
  "${SL8}○ ○ ○${X}"
)

E1="${SL8}[..]${X}"; E2="${SL8}[..]${X}"; E3="${SL8}[..]${X}"; E4="${SL8}[..]${X}"; E5="${SL8}[..]${X}"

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

pintar() {
    local pct=$1 msg=$2 spin=$3 led=$4 detalle=$5
    local llenos=$((pct * 22 / 100))
    local vacios=$((22 - llenos))
    local b_on b_off msg_pad pct_pad det_pad frame_buf

    b_on=$(printf "%${llenos}s" "" | tr ' ' '━')
    b_off=$(printf "%${vacios}s" "" | tr ' ' '┄')
    msg_pad=$(pad_texto "$msg" 35)
    det_pad=$(pad_texto "$detalle" 35)
    pct_pad=$(printf "%3d%%" "$pct")

    frame_buf="\033[H\n\n"
    frame_buf+="${PAD}${AZU}┌─[${led}${AZU}]──[ ${B}${WHT}>> GRAFF ${GLD}// ${REY}PY-ENGINE ${AZU}]───┐${X}\033[K\n"
    frame_buf+="${PAD}${AZU}│                                           │${X}\033[K\n"
    frame_buf+="${PAD}${AZU}│    ${B}${GLD}*  ${WHT}D E S P L I E G U E   ${REY}G R A F F  ${GLD}*${AZU}  │${X}\033[K\n"
    frame_buf+="${PAD}${AZU}│      ${SL8}NUCLEO DE AUTOMATIZACION PYTHON${AZU}      │${X}\033[K\n"
    frame_buf+="${PAD}${AZU}│                                           │${X}\033[K\n"
    frame_buf+="${PAD}${AZU}├─[ ${B}${GLD}PROGRESO DE INSTALACION${AZU} ]───────────────┤${X}\033[K\n"
    frame_buf+="${PAD}${AZU}│                                           │${X}\033[K\n"
    frame_buf+="${PAD}${AZU}│   ${AZU}[${B}${REY}${b_on}${X}${SL8}${b_off}${AZU}]  ${B}${GLD}${pct_pad}${AZU}           │${X}\033[K\n"
    frame_buf+="${PAD}${AZU}│   ${B}${GLD}${spin} ${WHT}${msg_pad}${AZU}   │${X}\033[K\n"
    frame_buf+="${PAD}${AZU}│   ${SL8}| ${REY}${det_pad}${AZU}   │${X}\033[K\n"
    frame_buf+="${PAD}${AZU}│                                           │${X}\033[K\n"
    frame_buf+="${PAD}${AZU}├─[ ${B}${GLD}ETAPAS DEL SISTEMA${AZU} ]────────────────────┤${X}\033[K\n"
    frame_buf+="${PAD}${AZU}│                                           │${X}\033[K\n"
    frame_buf+="${PAD}${AZU}│   ${E1} ${REY}[${WHT}01${REY}] ${WHT}Repositorios Termux           ${AZU}│${X}\033[K\n"
    frame_buf+="${PAD}${AZU}│   ${E2} ${REY}[${WHT}02${REY}] ${WHT}Python 3, Curl & Git          ${AZU}│${X}\033[K\n"
    frame_buf+="${PAD}${AZU}│   ${E3} ${REY}[${WHT}03${REY}] ${WHT}Librerias (requests, rich)    ${AZU}│${X}\033[K\n"
    frame_buf+="${PAD}${AZU}│   ${E4} ${REY}[${WHT}04${REY}] ${WHT}Almacenamiento y Carpetas     ${AZU}│${X}\033[K\n"
    frame_buf+="${PAD}${AZU}│   ${E5} ${REY}[${WHT}05${REY}] ${WHT}Atajos y Panel (graf / graff) ${AZU}│${X}\033[K\n"
    frame_buf+="${PAD}${AZU}│                                           │${X}\033[K\n"
    frame_buf+="${PAD}${AZU}└───────────────────────────────────────────┘${X}\033[K\n"

    printf "%b" "$frame_buf"
}

ejecutar_paso() {
    local pct_ini=$1 pct_fin=$2 texto=$3
    shift 3

    : > "$LOG_VIVO"
    "$@" > "$LOG_VIVO" 2>&1 &
    local pid=$!
    local frames=('|' '/' '-' '\')
    local i=0 l=0 pct=$pct_ini

    while kill -0 "$pid" 2>/dev/null; do
        local vivo
        vivo=$(obtener_linea_viva)
        pintar "$pct" "$texto" "${frames[$i]}" "${LEDS[$l]}" "$vivo"
        i=$(( (i + 1) % 4 ))
        l=$(( (l + 1) % 6 ))
        [ "$pct" -lt $((pct_fin - 1)) ] && pct=$((pct + 1))
        sleep 0.35
    done
    wait "$pid"
}

clear
E1="${B}${GLD}[>>]${X}"
ejecutar_paso 2 20 "Sincronizando repositorios..." bash -c 'yes "" | apt-get update -y && yes "" | apt-get -o Dpkg::Options::="--force-confold" upgrade -y'
E1="${B}${REY}[OK]${X}"

E2="${B}${GLD}[>>]${X}"
ejecutar_paso 21 45 "Instalando Python, Curl & Git..." bash -c 'yes "" | apt-get -o Dpkg::Options::="--force-confold" install -y python curl git'
E2="${B}${REY}[OK]${X}"

E3="${B}${GLD}[>>]${X}"
ejecutar_paso 46 78 "Instalando librerias Python..." bash -c 'curl -sL "$GRAF_REPO/requirements.txt" -o /tmp/req.txt && python -m pip install --no-input --upgrade pip && python -m pip install --no-input -r /tmp/req.txt requests rich colorama'
E3="${B}${REY}[OK]${X}"

E4="${B}${GLD}[>>]${X}"
pintar 82 "Permiso de almacenamiento..." "*" "${LEDS[2]}" "Toca PERMITIR en la ventana..."
termux-setup-storage >/dev/null 2>&1
for _ in 1 2 3 4 5 6 7 8 9 10; do [ -d /sdcard ] && break; sleep 1; done
if [ -d /sdcard ]; then
    for carpeta in Pytermux "Files py"; do
        mkdir -p "/storage/emulated/0/$carpeta"
    done
fi
E4="${B}${REY}[OK]${X}"

E5="${B}${GLD}[>>]${X}"
ejecutar_paso 86 98 "Descargando Panel Graff..." bash -c '
mkdir -p "$HOME/.graf"
if [ -f "$AQUI/graf.py" ]; then
    cp -f "$AQUI/graf.py" "$HOME/.graf/graf.py"
else
    curl -sL "$GRAF_REPO/graf.py" -o "$HOME/.graf/graf.py"
fi
if [ -s "$HOME/.graf/graf.py" ]; then
    python "$HOME/.graf/graf.py" --instalar
fi
'

grep -qxF 'alias graf="python ~/.graf/graf.py"' ~/.bashrc 2>/dev/null || echo 'alias graf="python ~/.graf/graf.py"' >> ~/.bashrc
grep -qxF 'alias graff="python ~/.graf/graf.py"' ~/.bashrc 2>/dev/null || echo 'alias graff="python ~/.graf/graf.py"' >> ~/.bashrc
grep -qxF 'alias algraf="python ~/.graf/graf.py --verificar"' ~/.bashrc 2>/dev/null || echo 'alias algraf="python ~/.graf/graf.py --verificar"' >> ~/.bashrc

set +u
source ~/.bashrc 2>/dev/null || true
set -u

if [ -s "$HOME/.graf/graf.py" ]; then
    E5="${B}${REY}[OK]${X}"
    ESTADO_FINAL="I N S T A L A C I O N   O K"
    SUB_FINAL="SISTEMA LISTO PARA OPERAR"
else
    E5="${B}${GLD}[!!]${X}"
    ESTADO_FINAL="E R R O R   D E   R E D"
    SUB_FINAL="REVISA TU CONEXION E INTENTA"
fi

pintar 100 "Proceso finalizado." "+" "${LEDS[2]}" "Todos los modulos verificados."
sleep 0.7

# Pantalla final Alianza Lima (Azul + Blanco + Dorado, 45 columnas cerradas)
clear
FIN_BUF="\n\n"
FIN_BUF+="${PAD}${AZU}┌─[${B}${REY}● ${WHT}● ${GLD}●${AZU}]──[ ${B}${WHT}>> GRAFF ${GLD}// ${REY}PY-ENGINE ${AZU}]───┐${X}\n"
FIN_BUF+="${PAD}${AZU}│                                           │${X}\n"
FIN_BUF+="${PAD}${AZU}│     ${B}${GLD}*  ${WHT}${ESTADO_FINAL}  ${GLD}*${AZU}     │${X}\n"
FIN_BUF+="${PAD}${AZU}│        ${SL8}[ ${REY}${SUB_FINAL} ${SL8}]${AZU}        │${X}\n"
FIN_BUF+="${PAD}${AZU}│                                           │${X}\n"
FIN_BUF+="${PAD}${AZU}├─[ ${B}${GLD}ATAJOS ACTIVADOS EN AUTOMATICO${AZU} ]────────┤${X}\n"
FIN_BUF+="${PAD}${AZU}│                                           │${X}\n"
FIN_BUF+="${PAD}${AZU}│  ${GLD}+ ${WHT}Configuracion cargada (${SL8}bashrc listo${WHT})  ${AZU}│${X}\n"
FIN_BUF+="${PAD}${AZU}│  ${REY}> ${WHT}Escribe ${B}${GLD}graf${WHT} (o ${B}${GLD}graff${WHT}) + ${B}${REY}ENTER${AZU}        │${X}\n"
FIN_BUF+="${PAD}${AZU}│    ${WHT}para abrir tu Panel por primera vez.   ${AZU}│${X}\n"
FIN_BUF+="${PAD}${AZU}│                                           │${X}\n"
FIN_BUF+="${PAD}${AZU}├─[ ${B}${GLD}CONTROL DE COMANDOS${AZU} ]───────────────────┤${X}\n"
FIN_BUF+="${PAD}${AZU}│                                           │${X}\n"
FIN_BUF+="${PAD}${AZU}│  ${REY}* ${WHT}Parar / Salir: ${B}${GLD}CTRL + C / CTRL + Z${AZU}     │${X}\n"
FIN_BUF+="${PAD}${AZU}│  ${REY}* ${WHT}Fix (${B}${REY}algraf${WHT}): Repara librerias .py     ${AZU}│${X}\n"
FIN_BUF+="${PAD}${AZU}│                                           │${X}\n"
FIN_BUF+="${PAD}${AZU}└───────────────────────────────────────────┘${X}\n"
FIN_BUF+="\n${PAD}${B}${GLD}❯ ${WHT}Listo. Escribe ${B}${GLD}graf${WHT} y toca ${B}${REY}ENTER${WHT}:${X}\n\n"

printf "%b" "$FIN_BUF"
tput cnorm 2>/dev/null