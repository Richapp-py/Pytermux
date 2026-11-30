#!/data/data/com.termux/files/usr/bin/bash
# Instalador del entorno Graff — Tema Tokyo Night + Fosforescente (45 cols centradas)

set -u
export PYTHONIOENCODING=utf-8
export GRAF_REPO="https://raw.githubusercontent.com/Richapp-py/Pytermux/main"
AQUI="$(cd "$(dirname "$0")" && pwd)"

# Paleta Tokyo Night + Verde Fosforescente Neón
PNK=$'\033[38;5;211m'  # Rosa Neón (#f7768e)
CYN=$'\033[38;5;117m'  # Cyan Eléctrico (#7dcfff)
PUR=$'\033[38;5;141m'  # Púrpura Neón (#bb9af7)
FOS=$'\033[38;5;118m'  # Verde Lima Fosforescente (#87ff00)
AMB=$'\033[38;5;215m'  # Ámbar Dorado (#e0af68)
SL8=$'\033[38;5;60m'   # Gris Pizarra bordes (#565f89)
WHT=$'\033[38;5;253m'  # Blanco Hielo (#c0caf5)
RED=$'\033[38;5;203m'  # Rojo Neón
B=$'\033[1m'
X=$'\033[0m'

if [ -z "${PREFIX:-}" ]; then
    clear
    echo "Este instalador es exclusivo para Termux."
    exit 1
fi

tput civis 2>/dev/null
trap 'tput cnorm 2>/dev/null' EXIT

# Calcular margen izquierdo dinámico para centrar bloque de 45 columnas
COLS=$(tput cols 2>/dev/null || echo 49)
PAD_N=$(( (COLS - 45) / 2 ))
[ "$PAD_N" -lt 2 ] && PAD_N=2
PAD=$(printf "%${PAD_N}s" "")

# Secuencia correlativa de LEDs [● ● ●]
LEDS=(
  "${B}${RED}● ${SL8}○ ○${X}"
  "${B}${RED}● ${WHT}● ${SL8}○${X}"
  "${B}${RED}● ${WHT}● ${RED}●${X}"
  "${SL8}○ ${B}${WHT}● ${RED}●${X}"
  "${SL8}○ ○ ${B}${RED}●${X}"
  "${SL8}○ ○ ○${X}"
)

E1="${SL8}·${X}"; E2="${SL8}·${X}"; E3="${SL8}·${X}"; E4="${SL8}·${X}"; E5="${SL8}·${X}"

pintar() {
    local pct=$1 msg=$2 spin=$3 led=$4
    local llenos=$((pct * 20 / 100))
    local vacios=$((20 - llenos))
    local b_on b_off msg_pad pct_pad

    b_on=$(printf "%${llenos}s" "" | tr ' ' '━')
    b_off=$(printf "%${vacios}s" "" | tr ' ' '┄')
    msg_pad=$(printf "%-31.31s" "$msg")
    pct_pad=$(printf "%3d%%" "$pct")

    printf '\033[H\n\n'
    echo -e "${PAD}${SL8}╭─[${led}${SL8}]──[ ${B}${PNK}⎚-⎚ Graff ${SL8}// ${CYN}TOKYO NEON${SL8} ]─╮${X}"
    echo -e "${PAD}${SL8}│                                           │${X}"
    echo -e "${PAD}${SL8}│    ${B}${PUR}◈  ${WHT}I N S T A L A D O R   ${FOS}G R A F F  ${PUR}◈${SL8}    │${X}"
    echo -e "${PAD}${SL8}│       ${AMB}DESPLIEGUE DE ENTORNO PYTHON${SL8}        │${X}"
    echo -e "${PAD}${SL8}│                                           │${X}"
    echo -e "${PAD}${SL8}├─[ ${B}${CYN}PROGRESO DE INSTALACIÓN${SL8} ]───────────────┤${X}"
    echo -e "${PAD}${SL8}│                                           │${X}"
    echo -e "${PAD}${SL8}│  ${PUR}[${B}${FOS}${b_on}${X}${SL8}${b_off}${PUR}] ${B}${FOS}${pct_pad}${SL8}              │${X}"
    echo -e "${PAD}${SL8}│  ${PNK}${spin} ${WHT}${msg_pad}${SL8}        │${X}"
    echo -e "${PAD}${SL8}│                                           │${X}"
    echo -e "${PAD}${SL8}├─[ ${B}${CYN}ETAPAS DEL SISTEMA${SL8} ]────────────────────┤${X}"
    echo -e "${PAD}${SL8}│                                           │${X}"
    echo -e "${PAD}${SL8}│  ${E1}  ${PUR}[${WHT}01${PUR}] ${WHT}Repositorios Termux            ${SL8}│${X}"
    echo -e "${PAD}${SL8}│  ${E2}  ${PUR}[${WHT}02${PUR}] ${WHT}Python 3, Curl & Git           ${SL8}│${X}"
    echo -e "${PAD}${SL8}│  ${E3}  ${PUR}[${WHT}03${PUR}] ${WHT}Librerías (requests, rich)     ${SL8}│${X}"
    echo -e "${PAD}${SL8}│  ${E4}  ${PUR}[${WHT}04${PUR}] ${WHT}Almacenamiento y Carpetas      ${SL8}│${X}"
    echo -e "${PAD}${SL8}│  ${E5}  ${PUR}[${WHT}05${PUR}] ${WHT}Panel de Control (graf)        ${SL8}│${X}"
    echo -e "${PAD}${SL8}│                                           │${X}"
    echo -e "${PAD}${SL8}╰───────────────────────────────────────────╯${X}"
}

ejecutar_paso() {
    local pct_ini=$1 pct_fin=$2 texto=$3
    shift 3

    "$@" >/dev/null 2>&1 &
    local pid=$!
    local frames=(⠋ ⠙ ⠹ ⠸ ⠼ ⠴ ⠦ ⠧ ⠇ ⠏)
    local i=0 l=0 pct=$pct_ini

    while kill -0 "$pid" 2>/dev/null; do
        pintar "$pct" "$texto" "${frames[$i]}" "${LEDS[$l]}"
        i=$(( (i + 1) % 10 ))
        l=$(( (l + 1) % 6 ))
        [ "$pct" -lt $((pct_fin - 1)) ] && pct=$((pct + 1))
        sleep 0.16
    done
    wait "$pid"
}

clear
E1="${AMB}▸${X}"
ejecutar_paso 2 20 "Actualizando repositorios..." bash -c "yes | pkg update -y && yes | pkg upgrade -y"
E1="${B}${FOS}✔${X}"

E2="${AMB}▸${X}"
ejecutar_paso 21 45 "Instalando Python, Curl & Git..." bash -c "yes | pkg install -y python curl git"
E2="${B}${FOS}✔${X}"

E3="${AMB}▸${X}"
ejecutar_paso 46 78 "Instalando librerías Python..." bash -c "curl -fsSL \"$GRAF_REPO/requirements.txt\" -o /tmp/req.txt && python -m pip install -q --upgrade pip && python -m pip install -q -r /tmp/req.txt requests rich colorama"
E3="${B}${FOS}✔${X}"

E4="${AMB}▸${X}"
pintar 82 "Permiso de almacenamiento..." "⚡" "${LEDS[2]}"
termux-setup-storage >/dev/null 2>&1
for _ in 1 2 3 4 5 6 7 8 9 10; do [ -d /sdcard ] && break; sleep 1; done
if [ -d /sdcard ]; then
    for carpeta in Pytermux "Files py"; do
        mkdir -p "/storage/emulated/0/$carpeta"
    done
fi
E4="${B}${FOS}✔${X}"

E5="${AMB}▸${X}"
ejecutar_paso 86 98 "Instalando Panel Graff..." bash -c "mkdir -p ~/.graf && if [ -f '$AQUI/graf.py' ]; then cp '$AQUI/graf.py' ~/.graf/graf.py; else curl -fsSL \"$GRAF_REPO/graf.py\" -o ~/.graf/graf.py; fi && python ~/.graf/graf.py --instalar"
grep -qxF 'alias graf="python ~/.graf/graf.py"' ~/.bashrc 2>/dev/null || echo 'alias graf="python ~/.graf/graf.py"' >> ~/.bashrc
grep -qxF 'alias graff="python ~/.graf/graf.py"' ~/.bashrc 2>/dev/null || echo 'alias graff="python ~/.graf/graf.py"' >> ~/.bashrc
grep -qxF 'alias algraf="python ~/.graf/graf.py --verificar"' ~/.bashrc 2>/dev/null || echo 'alias algraf="python ~/.graf/graf.py --verificar"' >> ~/.bashrc
E5="${B}${FOS}✔${X}"

pintar 100 "Despliegue completado." "✔" "${LEDS[2]}"
sleep 0.9

# Pantalla final centrada: espera acción manual del usuario (sin auto-arranque)
printf '\033[H\033[J\n\n'
echo -e "${PAD}${SL8}╭─[${B}${RED}● ${WHT}● ${RED}●${SL8}]──[ ${B}${PNK}⎚-⎚ Graff ${SL8}// ${CYN}SYSTEM CORE${SL8} ]─╮${X}"
echo -e "${PAD}${SL8}│                                           │${X}"
echo -e "${PAD}${SL8}│     ${B}${FOS}◈  I N S T A L A C I Ó N   O K  ◈${SL8}     │${X}"
echo -e "${PAD}${SL8}│         ${AMB}ENTORNO LISTO PARA OPERAR${SL8}         │${X}"
echo -e "${PAD}${SL8}│                                           │${X}"
echo -e "${PAD}${SL8}├─[ ${B}${CYN}PASO FINAL (OBLIGATORIO)${SL8} ]──────────────┤${X}"
echo -e "${PAD}${SL8}│                                           │${X}"
echo -e "${PAD}${SL8}│  ${PUR}1.${WHT} Copia y pega: ${B}${FOS}source ~/.bashrc${X}        ${SL8}│${X}"
echo -e "${PAD}${SL8}│     ${WHT}y toca ${B}${CYN}ENTER (↵)${X}                      ${SL8}│${X}"
echo -e "${PAD}${SL8}│  ${PUR}2.${WHT} Y luego escribe: ${B}${PNK}graf${WHT} + ${B}${CYN}ENTER (↵)${X}     ${SL8}│${X}"
echo -e "${PAD}${SL8}│                                           │${X}"
echo -e "${PAD}${SL8}├─[ ${B}${CYN}CONTROL DE COMANDOS${SL8} ]───────────────────┤${X}"
echo -e "${PAD}${SL8}│                                           │${X}"
echo -e "${PAD}${SL8}│  ${PNK}• ${WHT}Parar / Salir: ${B}${RED}CTRL + C / CTRL + Z${X}     ${SL8}│${X}"
echo -e "${PAD}${SL8}│  ${PNK}• ${WHT}Fix (${B}${FOS}algraf${WHT}): Repara librerías .py     ${SL8}│${X}"
echo -e "${PAD}${SL8}│                                           │${X}"
echo -e "${PAD}${SL8}╰───────────────────────────────────────────╯${X}"
echo -e "\n${PAD}${B}${FOS}❯ ${WHT}Pega ${B}${FOS}source ~/.bashrc${WHT} y luego escribe ${B}${PNK}graf${X}\n"

tput cnorm 2>/dev/null