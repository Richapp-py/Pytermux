#!/data/data/com.termux/files/usr/bin/bash
# Instalador del entorno Graff — Hacker Matrix Edition (45 cols centradas)

set -u
export PYTHONIOENCODING=utf-8
export DEBIAN_FRONTEND=noninteractive
export GRAF_REPO="https://raw.githubusercontent.com/Richapp-py/Pytermux/main"
AQUI="$(cd "$(dirname "$0")" && pwd)"
LOG_VIVO="/tmp/graff_live.log"

# Paleta Hacker / Matrix / Kali Root (256 colores ANSI)
HGRN=$'\033[38;5;46m'   # Verde Matrix Neón (#00ff00)
MGRN=$'\033[38;5;40m'   # Verde Terminal Medio (#00d700)
DGRN=$'\033[38;5;22m'   # Verde Bosque Oscuro
WHT=$'\033[38;5;255m'   # Blanco Puro
RED=$'\033[38;5;196m'   # Rojo Alerta Root
GRY=$'\033[38;5;240m'   # Gris Apagado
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

LEDS=(
  "${B}${RED}● ${DGRN}○ ○${X}"
  "${B}${RED}● ${WHT}● ${DGRN}○${X}"
  "${B}${RED}● ${WHT}● ${RED}●${X}"
  "${DGRN}○ ${B}${WHT}● ${RED}●${X}"
  "${DGRN}○ ○ ${B}${RED}●${X}"
  "${DGRN}○ ○ ○${X}"
)

E1="${GRY}[..]${X}"; E2="${GRY}[..]${X}"; E3="${GRY}[..]${X}"; E4="${GRY}[..]${X}"; E5="${GRY}[..]${X}"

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
    echo "esperando respuesta del kernel..."
}

pintar() {
    local pct=$1 msg=$2 spin=$3 led=$4 detalle=$5
    local llenos=$((pct * 22 / 100))
    local vacios=$((22 - llenos))
    local b_on b_off msg_pad pct_pad det_pad

    b_on=$(printf "%${llenos}s" "" | tr ' ' '█')
    b_off=$(printf "%${vacios}s" "" | tr ' ' '░')
    msg_pad=$(pad_texto "$msg" 35)
    det_pad=$(pad_texto "$detalle" 35)
    pct_pad=$(printf "%3d%%" "$pct")

    printf '\033[H\n\n'
    echo -e "${PAD}${MGRN}┌─[${led}${MGRN}]──[ ${B}${HGRN}root@GRAFF ${MGRN}// ${WHT}SYS-DEPLOY ${MGRN}]─┐${X}"
    echo -e "${PAD}${MGRN}│                                           │${X}"
    echo -e "${PAD}${MGRN}│    ${B}${HGRN}#  G R A F F   P Y - E N G I N E  #${MGRN}    │${X}"
    echo -e "${PAD}${MGRN}│        ${WHT}[ PROTOCOLO DE DESPLIEGUE ]${MGRN}        │${X}"
    echo -e "${PAD}${MGRN}│                                           │${X}"
    echo -e "${PAD}${MGRN}├─[ ${B}${HGRN}TELEMETRIA DE CARGA${MGRN} ]───────────────────┤${X}"
    echo -e "${PAD}${MGRN}│                                           │${X}"
    echo -e "${PAD}${MGRN}│   ${MGRN}[${B}${HGRN}${b_on}${X}${DGRN}${b_off}${MGRN}]  ${B}${HGRN}${pct_pad}${MGRN}           │${X}"
    echo -e "${PAD}${MGRN}│   ${B}${HGRN}${spin} ${WHT}${msg_pad}${MGRN}   │${X}"
    echo -e "${PAD}${MGRN}│   ${DGRN}| ${HGRN}${det_pad}${MGRN}   │${X}"
    echo -e "${PAD}${MGRN}│                                           │${X}"
    echo -e "${PAD}${MGRN}├─[ ${B}${HGRN}MODULOS DEL SISTEMA${MGRN} ]───────────────────┤${X}"
    echo -e "${PAD}${MGRN}│                                           │${X}"
    echo -e "${PAD}${MGRN}│   ${E1} ${HGRN}[${WHT}01${HGRN}] ${WHT}Repositorios Termux           ${MGRN}│${X}"
    echo -e "${PAD}${MGRN}│   ${E2} ${HGRN}[${WHT}02${HGRN}] ${WHT}Python 3, Curl & Git          ${MGRN}│${X}"
    echo -e "${PAD}${MGRN}│   ${E3} ${HGRN}[${WHT}03${HGRN}] ${WHT}Librerias (requests, rich)    ${MGRN}│${X}"
    echo -e "${PAD}${MGRN}│   ${E4} ${HGRN}[${WHT}04${HGRN}] ${WHT}Almacenamiento y Carpetas     ${MGRN}│${X}"
    echo -e "${PAD}${MGRN}│   ${E5} ${HGRN}[${WHT}05${HGRN}] ${WHT}Atajos y Panel (graf / graff) ${MGRN}│${X}"
    echo -e "${PAD}${MGRN}│                                           │${X}"
    echo -e "${PAD}${MGRN}└───────────────────────────────────────────┘${X}"
}

ejecutar_paso() {
    local pct_ini=$1 pct_fin=$2 texto=$3
    shift 3

    : > "$LOG_VIVO"
    "$@" > "$LOG_VIVO" 2>&1 &
    local pid=$!
    local frames=('>' '=' '#' '>')
    local i=0 l=0 pct=$pct_ini

    while kill -0 "$pid" 2>/dev/null; do
        local vivo
        vivo=$(obtener_linea_viva)
        pintar "$pct" "$texto" "${frames[$i]}" "${LEDS[$l]}" "$vivo"
        i=$(( (i + 1) % 4 ))
        l=$(( (l + 1) % 6 ))
        [ "$pct" -lt $((pct_fin - 1)) ] && pct=$((pct + 1))
        sleep 0.16
    done
    wait "$pid"
}

clear
E1="${B}${WHT}[>>]${X}"
ejecutar_paso 2 20 "Sincronizando repositorios..." bash -c 'yes "" | apt-get update -y && yes "" | apt-get -o Dpkg::Options::="--force-confold" upgrade -y'
E1="${B}${HGRN}[OK]${X}"

E2="${B}${WHT}[>>]${X}"
ejecutar_paso 21 45 "Compilando Python, Curl & Git..." bash -c 'yes "" | apt-get -o Dpkg::Options::="--force-confold" install -y python curl git'
E2="${B}${HGRN}[OK]${X}"

E3="${B}${WHT}[>>]${X}"
ejecutar_paso 46 78 "Inyectando librerias Python..." bash -c "curl -fsSL \"$GRAF_REPO/requirements.txt\" -o /tmp/req.txt && python -m pip install --no-input --upgrade pip && python -m pip install --no-input -r /tmp/req.txt requests rich colorama"
E3="${B}${HGRN}[OK]${X}"

E4="${B}${WHT}[>>]${X}"
pintar 82 "Permiso de almacenamiento..." "!" "${LEDS[2]}" "Toca PERMITIR en la ventana..."
termux-setup-storage >/dev/null 2>&1
for _ in 1 2 3 4 5 6 7 8 9 10; do [ -d /sdcard ] && break; sleep 1; done
if [ -d /sdcard ]; then
    for carpeta in Pytermux "Files py"; do
        mkdir -p "/storage/emulated/0/$carpeta"
    done
fi
E4="${B}${HGRN}[OK]${X}"

E5="${B}${WHT}[>>]${X}"
ejecutar_paso 86 98 "Cargando alias y Panel Graff..." bash -c "rm -rf ~/.graf && mkdir -p ~/.graf && curl -fsSL \"$GRAF_REPO/graf.py?t=$(date +%s)\" -o ~/.graf/graf.py && python ~/.graf/graf.py --instalar"
grep -qxF 'alias graf="python ~/.graf/graf.py"' ~/.bashrc 2>/dev/null || echo 'alias graf="python ~/.graf/graf.py"' >> ~/.bashrc
grep -qxF 'alias graff="python ~/.graf/graf.py"' ~/.bashrc 2>/dev/null || echo 'alias graff="python ~/.graf/graf.py"' >> ~/.bashrc
grep -qxF 'alias algraf="python ~/.graf/graf.py --verificar"' ~/.bashrc 2>/dev/null || echo 'alias algraf="python ~/.graf/graf.py --verificar"' >> ~/.bashrc

set +u
source ~/.bashrc 2>/dev/null || true
set -u
E5="${B}${HGRN}[OK]${X}"

pintar 100 "Sistema listo y operativo." "#" "${LEDS[2]}" "Todos los modulos desplegados."
sleep 0.9

# Pantalla final Hacker con bordes 100% cerrados (45 columnas exactas)
printf '\033[H\033[J\n\n'
echo -e "${PAD}${MGRN}┌─[${B}${RED}● ${WHT}● ${RED}●${MGRN}]──[ ${B}${HGRN}root@GRAFF ${MGRN}// ${WHT}ACCESS OK ${MGRN}]──┐${X}"
echo -e "${PAD}${MGRN}│                                           │${X}"
echo -e "${PAD}${MGRN}│     ${B}${HGRN}#  I N S T A L A C I O N   O K  #${MGRN}     │${X}"
echo -e "${PAD}${MGRN}│        ${WHT}[ SISTEMA LISTO PARA USAR ]${MGRN}        │${X}"
echo -e "${PAD}${MGRN}│                                           │${X}"
echo -e "${PAD}${MGRN}├─[ ${B}${HGRN}ATAJOS ACTIVADOS EN AUTOMATICO${MGRN} ]────────┤${X}"
echo -e "${PAD}${MGRN}│                                           │${X}"
echo -e "${PAD}${MGRN}│  ${HGRN}✔ ${WHT}Configuracion cargada (${MGRN}bashrc listo${WHT})  ${MGRN}│${X}"
echo -e "${PAD}${MGRN}│  ${HGRN}> ${WHT}Escribe ${B}${HGRN}graf${WHT} (o ${B}${HGRN}graff${WHT}) + ${B}${WHT}ENTER (↵)${X}    ${MGRN}│${X}"
echo -e "${PAD}${MGRN}│    ${WHT}para abrir tu Panel por primera vez.   ${MGRN}│${X}"
echo -e "${PAD}${MGRN}│                                           │${X}"
echo -e "${PAD}${MGRN}├─[ ${B}${HGRN}CONTROL DE COMANDOS${MGRN} ]───────────────────┤${X}"
echo -e "${PAD}${MGRN}│                                           │${X}"
echo -e "${PAD}${MGRN}│  ${HGRN}# ${WHT}Parar / Salir: ${B}${RED}CTRL + C / CTRL + Z${X}     ${MGRN}│${X}"
echo -e "${PAD}${MGRN}│  ${HGRN}# ${WHT}Fix (${B}${HGRN}algraf${WHT}): Repara librerias .py     ${MGRN}│${X}"
echo -e "${PAD}${MGRN}│                                           │${X}"
echo -e "${PAD}${MGRN}└───────────────────────────────────────────┘${X}"
echo -e "\n${PAD}${B}${HGRN}root@graff:~# ${WHT}Escribe ${B}${HGRN}graf${WHT} y toca ${B}${WHT}ENTER (↵)${WHT}:${X}\n"

tput cnorm 2>/dev/null