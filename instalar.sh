#!/data/data/com.termux/files/usr/bin/bash
# Instalador del entorno Graff — Steel Blue Matte Edition (45 cols centradas)

set -u
export PYTHONIOENCODING=utf-8
export DEBIAN_FRONTEND=noninteractive
export GRAF_REPO="https://raw.githubusercontent.com/Richapp-py/Pytermux/main"
AQUI="$(cd "$(dirname "$0")" && pwd)"
LOG_VIVO="/tmp/graff_live.log"

# Paleta Opaca Azulada / Gris Acero (sin verdes ni rojos brillantes)
STL=$'\033[38;5;67m'   # Azul Acero Opaco (#5f87af - bordes y marcos)
ICE=$'\033[38;5;110m'  # Azul Pizarra Suave (#87afd7 - títulos y acentos)
MIST=$'\033[38;5;152m' # Celeste Humo Mate (#afd7d7 - texto principal)
SL8=$'\033[38;5;243m'  # Gris Grafito Mate (texto secundario / barras vacías)
AMB=$'\033[38;5;179m'  # Arena / Ámbar Apagado (#d7af5f - alertas suaves)
WHT=$'\033[38;5;252m'  # Blanco Humo Mate (#d0d0d0)
B=$'\033[1m'
X=$'\033[0m'

if [ -z "${PREFIX:-}" ]; then
    clear
    echo "Este instalador es exclusivo para Termux."
    exit 1
fi

tput civis 2>/dev/null
trap 'tput cnorm 2>/dev/null; rm -f "$LOG_VIVO"' EXIT

# Centrado dinámico exacto para 45 columnas
COLS=$(tput cols 2>/dev/null || echo 49)
PAD_N=$(( (COLS - 45) / 2 ))
[ "$PAD_N" -lt 2 ] && PAD_N=2
PAD=$(printf "%${PAD_N}s" "")

# Indicador de estado en tonos azulados opacos (ancho fijo de 5 chars)
LEDS=(
  "${B}${ICE}● ${SL8}○ ○${X}"
  "${B}${ICE}● ${WHT}● ${SL8}○${X}"
  "${B}${ICE}● ${WHT}● ${ICE}●${X}"
  "${SL8}○ ${B}${WHT}● ${ICE}●${X}"
  "${SL8}○ ○ ${B}${ICE}●${X}"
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
    echo "procesando modulos internos..."
}

# Renderizado atómico en una sola escritura (cero parpadeo)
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
    frame_buf+="${PAD}${STL}┌─[${led}${STL}]──[ ${B}${ICE}>> GRAFF ${STL}// ${MIST}PY-ENGINE ${STL}]───┐${X}\033[K\n"
    frame_buf+="${PAD}${STL}│                                           │${X}\033[K\n"
    frame_buf+="${PAD}${STL}│    ${B}${ICE}*  ${WHT}D E S P L I E G U E   ${ICE}G R A F F  ${ICE}*${STL}  │${X}\033[K\n"
    frame_buf+="${PAD}${STL}│      ${SL8}NUCLEO DE AUTOMATIZACION PYTHON${STL}      │${X}\033[K\n"
    frame_buf+="${PAD}${STL}│                                           │${X}\033[K\n"
    frame_buf+="${PAD}${STL}├─[ ${B}${ICE}PROGRESO DE INSTALACION${STL} ]───────────────┤${X}\033[K\n"
    frame_buf+="${PAD}${STL}│                                           │${X}\033[K\n"
    frame_buf+="${PAD}${STL}│   ${STL}[${B}${ICE}${b_on}${X}${SL8}${b_off}${STL}]  ${B}${WHT}${pct_pad}${STL}           │${X}\033[K\n"
    frame_buf+="${PAD}${STL}│   ${B}${ICE}${spin} ${WHT}${msg_pad}${STL}   │${X}\033[K\n"
    frame_buf+="${PAD}${STL}│   ${SL8}| ${MIST}${det_pad}${STL}   │${X}\033[K\n"
    frame_buf+="${PAD}${STL}│                                           │${X}\033[K\n"
    frame_buf+="${PAD}${STL}├─[ ${B}${ICE}ETAPAS DEL SISTEMA${STL} ]────────────────────┤${X}\033[K\n"
    frame_buf+="${PAD}${STL}│                                           │${X}\033[K\n"
    frame_buf+="${PAD}${STL}│   ${E1} ${ICE}[${WHT}01${ICE}] ${MIST}Repositorios Termux           ${STL}│${X}\033[K\n"
    frame_buf+="${PAD}${STL}│   ${E2} ${ICE}[${WHT}02${ICE}] ${MIST}Python 3, Curl & Git          ${STL}│${X}\033[K\n"
    frame_buf+="${PAD}${STL}│   ${E3} ${ICE}[${WHT}03${ICE}] ${MIST}Librerias (requests, rich)    ${STL}│${X}\033[K\n"
    frame_buf+="${PAD}${STL}│   ${E4} ${ICE}[${WHT}04${ICE}] ${MIST}Almacenamiento y Carpetas     ${STL}│${X}\033[K\n"
    frame_buf+="${PAD}${STL}│   ${E5} ${ICE}[${WHT}05${ICE}] ${MIST}Atajos y Panel (graf / graff) ${STL}│${X}\033[K\n"
    frame_buf+="${PAD}${STL}│                                           │${X}\033[K\n"
    frame_buf+="${PAD}${STL}└───────────────────────────────────────────┘${X}\033[K\n"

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
E1="${B}${AMB}[>>]${X}"
ejecutar_paso 2 20 "Sincronizando repositorios..." bash -c 'yes "" | apt-get update -y && yes "" | apt-get -o Dpkg::Options::="--force-confold" upgrade -y'
E1="${B}${ICE}[OK]${X}"

E2="${B}${AMB}[>>]${X}"
ejecutar_paso 21 45 "Instalando Python, Curl & Git..." bash -c 'yes "" | apt-get -o Dpkg::Options::="--force-confold" install -y python curl git'
E2="${B}${ICE}[OK]${X}"

E3="${B}${AMB}[>>]${X}"
ejecutar_paso 46 78 "Instalando librerias Python..." bash -c "curl -fsSL \"$GRAF_REPO/requirements.txt\" -o /tmp/req.txt && python -m pip install --no-input --upgrade pip && python -m pip install --no-input -r /tmp/req.txt requests rich colorama"
E3="${B}${ICE}[OK]${X}"

E4="${B}${AMB}[>>]${X}"
pintar 82 "Permiso de almacenamiento..." "*" "${LEDS[2]}" "Toca PERMITIR en la ventana..."
termux-setup-storage >/dev/null 2>&1
for _ in 1 2 3 4 5 6 7 8 9 10; do [ -d /sdcard ] && break; sleep 1; done
if [ -d /sdcard ]; then
    for carpeta in Pytermux "Files py"; do
        mkdir -p "/storage/emulated/0/$carpeta"
    done
fi
E4="${B}${ICE}[OK]${X}"

E5="${B}${AMB}[>>]${X}"
ejecutar_paso 86 98 "Descargando Panel Graff..." bash -c "
mkdir -p ~/.graf
if [ -f '$AQUI/graf.py' ]; then
    cp -f '$AQUI/graf.py' ~/.graf/graf.py
else
    curl -fsSL --retry 3 \"$GRAF_REPO/graf.py?t=$(date +%s)\" -o ~/.graf/graf.py.tmp && mv ~/.graf/graf.py.tmp ~/.graf/graf.py
fi
[ -s ~/.graf/graf.py ] && python ~/.graf/graf.py --instalar
"

grep -qxF 'alias graf="python ~/.graf/graf.py"' ~/.bashrc 2>/dev/null || echo 'alias graf="python ~/.graf/graf.py"' >> ~/.bashrc
grep -qxF 'alias graff="python ~/.graf/graf.py"' ~/.bashrc 2>/dev/null || echo 'alias graff="python ~/.graf/graf.py"' >> ~/.bashrc
grep -qxF 'alias algraf="python ~/.graf/graf.py --verificar"' ~/.bashrc 2>/dev/null || echo 'alias algraf="python ~/.graf/graf.py --verificar"' >> ~/.bashrc

set +u
source ~/.bashrc 2>/dev/null || true
set -u

if [ -s ~/.graf/graf.py ]; then
    E5="${B}${ICE}[OK]${X}"
    ESTADO_FINAL="I N S T A L A C I O N   O K"
    SUB_FINAL="SISTEMA LISTO PARA OPERAR"
else
    E5="${B}${AMB}[!!]${X}"
    ESTADO_FINAL="E R R O R   D E   R E D"
    SUB_FINAL="NO SE PUDO DESCARGAR graf.py"
fi

pintar 100 "Proceso finalizado." "+" "${LEDS[2]}" "Verifica el estado final abajo."
sleep 0.7

# Pantalla final con caracteres de ancho 1 exacto (45 columnas cerradas)
clear
FIN_BUF="\n\n"
FIN_BUF+="${PAD}${STL}┌─[${B}${ICE}● ${WHT}● ${ICE}●${STL}]──[ ${B}${ICE}>> GRAFF ${STL}// ${MIST}PY-ENGINE ${STL}]───┐${X}\n"
FIN_BUF+="${PAD}${STL}│                                           │${X}\n"
FIN_BUF+="${PAD}${STL}│     ${B}${ICE}*  ${WHT}${ESTADO_FINAL}  ${ICE}*${STL}     │${X}\n"
FIN_BUF+="${PAD}${STL}│        ${SL8}[ ${MIST}${SUB_FINAL} ${SL8}]${STL}        │${X}\n"
FIN_BUF+="${PAD}${STL}│                                           │${X}\n"
FIN_BUF+="${PAD}${STL}├─[ ${B}${ICE}ATAJOS ACTIVADOS EN AUTOMATICO${STL} ]────────┤${X}\n"
FIN_BUF+="${PAD}${STL}│                                           │${X}\n"
FIN_BUF+="${PAD}${STL}│  ${ICE}+ ${MIST}Configuracion cargada (${SL8}bashrc listo${MIST})  ${STL}│${X}\n"
FIN_BUF+="${PAD}${STL}│  ${ICE}> ${WHT}Escribe ${B}${ICE}graf${WHT} (o ${B}${ICE}graff${WHT}) + ${B}${ICE}ENTER${STL}        │${X}\n"
FIN_BUF+="${PAD}${STL}│    ${MIST}para abrir tu Panel por primera vez.   ${STL}│${X}\n"
FIN_BUF+="${PAD}${STL}│                                           │${X}\n"
FIN_BUF+="${PAD}${STL}├─[ ${B}${ICE}CONTROL DE COMANDOS${STL} ]───────────────────┤${X}\n"
FIN_BUF+="${PAD}${STL}│                                           │${X}\n"
FIN_BUF+="${PAD}${STL}│  ${ICE}* ${MIST}Parar / Salir: ${B}${AMB}CTRL + C / CTRL + Z${STL}     │${X}\n"
FIN_BUF+="${PAD}${STL}│  ${ICE}* ${MIST}Fix (${B}${ICE}algraf${MIST}): Repara librerias .py     ${STL}│${X}\n"
FIN_BUF+="${PAD}${STL}│                                           │${X}\n"
FIN_BUF+="${PAD}${STL}└───────────────────────────────────────────┘${X}\n"
FIN_BUF+="\n${PAD}${B}${ICE}❯ ${WHT}Listo. Escribe ${B}${ICE}graf${WHT} y toca ${B}${ICE}ENTER${WHT}:${X}\n\n"

printf "%b" "$FIN_BUF"
tput cnorm 2>/dev/null