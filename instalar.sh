#!/data/data/com.termux/files/usr/bin/bash
# Instalador del entorno Graff — PY-ENGINE v1.2 (45 cols centradas)

set -u
export PYTHONIOENCODING=utf-8
export GRAF_REPO="https://raw.githubusercontent.com/Richapp-py/Pytermux/main"
AQUI="$(cd "$(dirname "$0")" && pwd)"

# Paleta de alto contraste exclusiva del Instalador (Cyber-Cobalto / Magenta / Cyan / Blanco)
MAG=$'\033[38;5;199m'  # Magenta Eléctrico (#ff00af)
BLU=$'\033[38;5;39m'   # Azul Cobalto Neón (#00afff)
CYN=$'\033[38;5;87m'   # Cyan Cristal (#5fffff)
WHT=$'\033[38;5;255m'  # Blanco Puro
GRY=$'\033[38;5;240m'  # Gris Grafito (bordes)
GRN=$'\033[38;5;48m'   # Verde Menta Neón (check)
RED=$'\033[38;5;196m'  # Rojo Intenso (LEDs)
B=$'\033[1m'
X=$'\033[0m'

if [ -z "${PREFIX:-}" ]; then
    clear
    echo "Este instalador es exclusivo para Termux."
    exit 1
fi

tput civis 2>/dev/null
trap 'tput cnorm 2>/dev/null' EXIT

# Centrado dinámico exacto para 45 columnas
COLS=$(tput cols 2>/dev/null || echo 49)
PAD_N=$(( (COLS - 45) / 2 ))
[ "$PAD_N" -lt 2 ] && PAD_N=2
PAD=$(printf "%${PAD_N}s" "")

LEDS=(
  "${B}${RED}● ${GRY}○ ○${X}"
  "${B}${RED}● ${WHT}● ${GRY}○${X}"
  "${B}${RED}● ${WHT}● ${RED}●${X}"
  "${GRY}○ ${B}${WHT}● ${RED}●${X}"
  "${GRY}○ ○ ${B}${RED}●${X}"
  "${GRY}○ ○ ○${X}"
)

E1="${GRY}·${X}"; E2="${GRY}·${X}"; E3="${GRY}·${X}"; E4="${GRY}·${X}"; E5="${GRY}·${X}"

pad_texto() {
    local txt="$1"
    local ancho="$2"
    local len=${#txt}
    local faltan=$((ancho - len))
    [ "$faltan" -lt 0 ] && faltan=0
    printf "%s%*s" "${txt:0:$ancho}" "$faltan" ""
}

pintar() {
    local pct=$1 msg=$2 spin=$3 led=$4
    local llenos=$((pct * 22 / 100))
    local vacios=$((22 - llenos))
    local b_on b_off msg_pad pct_pad

    b_on=$(printf "%${llenos}s" "" | tr ' ' '█')
    b_off=$(printf "%${vacios}s" "" | tr ' ' '░')
    msg_pad=$(pad_texto "$msg" 35)
    pct_pad=$(printf "%3d%%" "$pct")

    printf '\033[H\n\n'
    echo -e "${PAD}${GRY}┌─[${led}${GRY}]──[ ${B}${MAG}>> GRAFF ${GRY}// ${BLU}PY-ENGINE ${GRY}]───┐${X}"
    echo -e "${PAD}${GRY}│                                           │${X}"
    echo -e "${PAD}${GRY}│    ${B}${CYN}*  ${WHT}D E S P L I E G U E   ${MAG}G R A F F  ${CYN}*${GRY}  │${X}"
    echo -e "${PAD}${GRY}│      ${BLU}NUCLEO DE AUTOMATIZACION PYTHON${GRY}      │${X}"
    echo -e "${PAD}${GRY}│                                           │${X}"
    echo -e "${PAD}${GRY}├─[ ${B}${CYN}PROGRESO DE INSTALACION${GRY} ]───────────────┤${X}"
    echo -e "${PAD}${GRY}│                                           │${X}"
    echo -e "${PAD}${GRY}│   ${GRY}[${B}${MAG}${b_on}${X}${GRY}${b_off}]  ${B}${WHT}${pct_pad}${GRY}           │${X}"
    echo -e "${PAD}${GRY}│   ${B}${CYN}${spin} ${WHT}${msg_pad}${GRY}   │${X}"
    echo -e "${PAD}${GRY}│                                           │${X}"
    echo -e "${PAD}${GRY}├─[ ${B}${CYN}ETAPAS DEL SISTEMA${GRY} ]────────────────────┤${X}"
    echo -e "${PAD}${GRY}│                                           │${X}"
    echo -e "${PAD}${GRY}│   ${E1}  ${BLU}[${WHT}01${BLU}] ${WHT}Repositorios Termux           ${GRY}│${X}"
    echo -e "${PAD}${GRY}│   ${E2}  ${BLU}[${WHT}02${BLU}] ${WHT}Python 3, Curl & Git          ${GRY}│${X}"
    echo -e "${PAD}${GRY}│   ${E3}  ${BLU}[${WHT}03${BLU}] ${WHT}Librerias (requests, rich)    ${GRY}│${X}"
    echo -e "${PAD}${GRY}│   ${E4}  ${BLU}[${WHT}04${BLU}] ${WHT}Almacenamiento y Carpetas     ${GRY}│${X}"
    echo -e "${PAD}${GRY}│   ${E5}  ${BLU}[${WHT}05${BLU}] ${WHT}Atajos y Panel (graf / graff) ${GRY}│${X}"
    echo -e "${PAD}${GRY}│                                           │${X}"
    echo -e "${PAD}${GRY}└───────────────────────────────────────────┘${X}"
}

ejecutar_paso() {
    local pct_ini=$1 pct_fin=$2 texto=$3
    shift 3

    "$@" >/dev/null 2>&1 &
    local pid=$!
    local frames=('|' '/' '-' '\')
    local i=0 l=0 pct=$pct_ini

    while kill -0 "$pid" 2>/dev/null; do
        pintar "$pct" "$texto" "${frames[$i]}" "${LEDS[$l]}"
        i=$(( (i + 1) % 4 ))
        l=$(( (l + 1) % 6 ))
        [ "$pct" -lt $((pct_fin - 1)) ] && pct=$((pct + 1))
        sleep 0.16
    done
    wait "$pid"
}

clear
E1="${MAG}▸${X}"
ejecutar_paso 2 20 "Actualizando repositorios..." bash -c "yes | pkg update -y && yes | pkg upgrade -y"
E1="${B}${GRN}✔${X}"

E2="${MAG}▸${X}"
ejecutar_paso 21 45 "Instalando Python, Curl & Git..." bash -c "yes | pkg install -y python curl git"
E2="${B}${GRN}✔${X}"

E3="${MAG}▸${X}"
ejecutar_paso 46 78 "Instalando librerias Python..." bash -c "curl -fsSL \"$GRAF_REPO/requirements.txt\" -o /tmp/req.txt && python -m pip install -q --upgrade pip && python -m pip install -q -r /tmp/req.txt requests rich colorama"
E3="${B}${GRN}✔${X}"

E4="${MAG}▸${X}"
pintar 82 "Permiso de almacenamiento..." "*" "${LEDS[2]}"
termux-setup-storage >/dev/null 2>&1
for _ in 1 2 3 4 5 6 7 8 9 10; do [ -d /sdcard ] && break; sleep 1; done
if [ -d /sdcard ]; then
    for carpeta in Pytermux "Files py"; do
        mkdir -p "/storage/emulated/0/$carpeta"
    done
fi
E4="${B}${GRN}✔${X}"

E5="${MAG}▸${X}"
ejecutar_paso 86 98 "Activando alias y Panel Graff..." bash -c "mkdir -p ~/.graf && if [ -f '$AQUI/graf.py' ]; then cp '$AQUI/graf.py' ~/.graf/graf.py; else curl -fsSL \"$GRAF_REPO/graf.py\" -o ~/.graf/graf.py; fi && python ~/.graf/graf.py --instalar"
grep -qxF 'alias graf="python ~/.graf/graf.py"' ~/.bashrc 2>/dev/null || echo 'alias graf="python ~/.graf/graf.py"' >> ~/.bashrc
grep -qxF 'alias graff="python ~/.graf/graf.py"' ~/.bashrc 2>/dev/null || echo 'alias graff="python ~/.graf/graf.py"' >> ~/.bashrc
grep -qxF 'alias algraf="python ~/.graf/graf.py --verificar"' ~/.bashrc 2>/dev/null || echo 'alias algraf="python ~/.graf/graf.py --verificar"' >> ~/.bashrc

set +u
source ~/.bashrc 2>/dev/null || true
set -u
E5="${B}${GRN}✔${X}"

pintar 100 "Todo configurado con exito." "+" "${LEDS[2]}"
sleep 0.9

# Pantalla final con bordes 100% cerrados (45 columnas exactas)
printf '\033[H\033[J\n\n'
echo -e "${PAD}${GRY}┌─[${B}${RED}● ${WHT}● ${RED}●${GRY}]──[ ${B}${MAG}>> GRAFF ${GRY}// ${BLU}PY-ENGINE ${GRY}]───┐${X}"
echo -e "${PAD}${GRY}│                                           │${X}"
echo -e "${PAD}${GRY}│     ${B}${GRN}*  I N S T A L A C I O N   O K  *${GRY}     │${X}"
echo -e "${PAD}${GRY}│      ${BLU}NUCLEO DE AUTOMATIZACION PYTHON${GRY}      │${X}"
echo -e "${PAD}${GRY}│                                           │${X}"
echo -e "${PAD}${GRY}├─[ ${B}${CYN}ATAJOS ACTIVADOS EN AUTOMATICO${GRY} ]────────┤${X}"
echo -e "${PAD}${GRY}│                                           │${X}"
echo -e "${PAD}${GRY}│  ${GRN}✔ ${WHT}Configuracion cargada (${GRY}bashrc listo${WHT})  ${GRY}│${X}"
echo -e "${PAD}${GRY}│  ${MAG}▸ ${WHT}Escribe ${B}${GRN}graf${WHT} (o ${B}${GRN}graff${WHT}) + ${B}${CYN}ENTER (↵)${X}    ${GRY}│${X}"
echo -e "${PAD}${GRY}│    ${WHT}para abrir tu Panel por primera vez.   ${GRY}│${X}"
echo -e "${PAD}${GRY}│                                           │${X}"
echo -e "${PAD}${GRY}├─[ ${B}${CYN}CONTROL DE COMANDOS${GRY} ]───────────────────┤${X}"
echo -e "${PAD}${GRY}│                                           │${X}"
echo -e "${PAD}${GRY}│  ${MAG}• ${WHT}Parar / Salir: ${B}${RED}CTRL + C / CTRL + Z${X}     ${GRY}│${X}"
echo -e "${PAD}${GRY}│  ${MAG}• ${WHT}Fix (${B}${CYN}algraf${WHT}): Repara librerias .py     ${GRY}│${X}"
echo -e "${PAD}${GRY}│                                           │${X}"
echo -e "${PAD}${GRY}└───────────────────────────────────────────┘${X}"
echo -e "\n${PAD}${B}${MAG}❯ ${WHT}Listo. Escribe ${B}${GRN}graf${WHT} y toca ${B}${CYN}ENTER (↵)${WHT}:${X}\n"

tput cnorm 2>/dev/null