#!/data/data/com.termux/files/usr/bin/bash
# Instalador del entorno Graff (Termux).
# Uso local:  bash instalar.sh
# Uso remoto: curl -fsSL https://HOST/instalar.sh | GRAF_REPO=https://HOST bash

set -u
export PYTHONIOENCODING=utf-8

C=$'\033[96m'; Y=$'\033[93m'; W=$'\033[97m'; S=$'\033[90m'
G=$'\033[92m'; R=$'\033[91m'; B=$'\033[1m'; X=$'\033[0m'

if [ -z "${PREFIX:-}" ]; then
    clear
    echo "Esto es solo para Termux."
    exit 1
fi

E1="${S}·${X}"; E2="${S}·${X}"; E3="${S}·${X}"; E4="${S}·${X}"; E5="${S}·${X}"
ERRORES=""

tput civis 2>/dev/null
trap 'tput cnorm 2>/dev/null' EXIT

dibujar_hud() {
    local pct=$1 msg=$2 spin=$3
    local llenos=$((pct / 5)) vacios=$((20 - pct / 5))
    local barra_on barra_off
    barra_on=$(printf "%${llenos}s" | tr ' ' '█')
    barra_off=$(printf "%${vacios}s" | tr ' ' '░')
    local msg_pad pct_pad
    msg_pad=$(printf "%-33.33s" "$msg")
    pct_pad=$(printf "%3s%%" "$pct")

    clear
    printf '%s\n' "${S}┌─[${R}● ${W}● ${R}●${S}]──────[ ${B}${C}⎚-⎚ Graff ${S}// ${W}INSTALLER${S} ]─────┐${X}"
    printf '%s\n' "${S}│                                             │${X}"
    printf '%s\n' "${S}│      ${B}${C}▪  ${W}I N S T A L A D O R   ${C}G R A F F  ${C}▪${S}  │${X}"
    printf '%s\n' "${S}│         ${Y}DESPLIEGUE DE ENTORNO PYTHON${S}        │${X}"
    printf '%s\n' "${S}│                                             │${X}"
    printf '%s\n' "${S}│  ┌─ ${B}${Y}PROGRESO DE INSTALACIÓN${S} ─────────────┐  │${X}"
    printf '%s\n' "${S}│  │  ${C}[${G}${barra_on}${S}${barra_off}${C}] ${B}${W}${pct_pad}${S}         │  │${X}"
    printf '%s\n' "${S}│  │  ${C}${spin} ${W}${msg_pad}${S}  │  │${X}"
    printf '%s\n' "${S}│  └───────────────────────────────────────┘  │${X}"
    printf '%s\n' "${S}│                                             │${X}"
    printf '%s\n' "${S}│  ┌─ ${B}${Y}ETAPAS DEL SISTEMA${S} ──────────────────┐  │${X}"
    printf '%s\n' "${S}│  │  ${E1} ${C}[${W}01${C}] ${W}Repositorios Termux           ${S}│  │${X}"
    printf '%s\n' "${S}│  │  ${E2} ${C}[${W}02${C}] ${W}Python 3 & Curl               ${S}│  │${X}"
    printf '%s\n' "${S}│  │  ${E3} ${C}[${W}03${C}] ${W}Librerías (requests, rich)    ${S}│  │${X}"
    printf '%s\n' "${S}│  │  ${E4} ${C}[${W}04${C}] ${W}Almacenamiento y Carpetas     ${S}│  │${X}"
    printf '%s\n' "${S}│  │  ${E5} ${C}[${W}05${C}] ${W}Panel de Control (graf)       ${S}│  │${X}"
    printf '%s\n' "${S}│  └───────────────────────────────────────┘  │${X}"
    printf '%s\n' "${S}└─────────────────────────────────────────────┘${X}"
}

ejecutar_paso() {
    local pct_ini=$1 pct_fin=$2 texto=$3
    shift 3

    "$@" >/dev/null 2>&1 &
    local pid=$!
    local frames=(⠋ ⠙ ⠹ ⠸ ⠼ ⠴ ⠦ ⠧ ⠇ ⠏)
    local i=0 pct=$pct_ini

    while kill -0 "$pid" 2>/dev/null; do
        dibujar_hud "$pct" "$texto" "${frames[$i]}"
        i=$(( (i + 1) % 10 ))
        [ "$pct" -lt $((pct_fin - 1)) ] && pct=$((pct + 1))
        sleep 0.25
    done
    wait "$pid"
}

E1="${Y}▸${X}"
ejecutar_paso 2 18 "Actualizando repositorios..." bash -c "yes | pkg update -y && yes | pkg upgrade -y"
E1="${G}✔${X}"

E2="${Y}▸${X}"
ejecutar_paso 19 38 "Instalando Python y Curl..." bash -c "yes | pkg install -y python curl git"
command -v python >/dev/null 2>&1 || ERRORES="${ERRORES}python "
E2="${G}✔${X}"

E3="${Y}▸${X}"
ejecutar_paso 39 58 "Instalando librerías..." bash -c "python -m pip install -q --upgrade pip"
mkdir -p "$HOME/.graf"
if [ ! -f "$HOME/.graf/graf.py" ]; then
    if [ -f ./graf.py ]; then
        cp ./graf.py "$HOME/.graf/graf.py"
    elif [ -n "${GRAF_REPO:-}" ]; then
        curl -fsSL "$GRAF_REPO/graf.py" -o "$HOME/.graf/graf.py" 2>/dev/null
    else
        ERRORES="${ERRORES}graf.py "
    fi
fi
python "$HOME/.graf/graf.py" --deps-auto 2>/dev/null || true
E3="${G}✔${X}"

E4="${Y}▸${X}"
dibujar_hud 72 "Solicitando permiso de archivos..." ⚡
termux-setup-storage >/dev/null 2>&1
for _ in 1 2 3 4 5 6 7 8 9 10; do [ -d /sdcard ] && break; sleep 1; done
if [ -d /sdcard ]; then
    for carpeta in Hits Combo Proxies "Pytermux" "Files py"; do
        mkdir -p "/storage/emulated/0/$carpeta"
    done
else
    ERRORES="${ERRORES}permiso-archivos "
fi
dibujar_hud 80 "Carpetas creadas: Hits, Combo, Proxies..." ⚡
sleep 0.6
E4="${G}✔${X}"

E5="${Y}▸${X}"
dibujar_hud 84 "Instalando panel y atajos..." ⚡
python "$HOME/.graf/graf.py" --instalar >/dev/null 2>&1 || ERRORES="${ERRORES}panel "
if [ -n "${GRAF_REPO:-}" ] && [ ! -f "/storage/emulated/0/Download/Pytermux/mantenimiento.sh" ]; then
    mkdir -p "/storage/emulated/0/Download/Pytermux"
    curl -fsSL "$GRAF_REPO/mantenimiento.sh" -o "/storage/emulated/0/Download/Pytermux/mantenimiento.sh" 2>/dev/null || true
fi
sleep 0.5
E5="${G}✔${X}"

dibujar_hud 100 "Instalación completada." ✔
sleep 0.4
tput cnorm 2>/dev/null

printf "\033[H\033[J"
printf '%s\n' "${S}┌─[${B}${R}● ${W}● ${R}●${S}]──[ ${B}${C}⎚-⎚ Graff ${S}// ${W}SYSTEM CORE${S} ]───────┐${X}"
printf '%s\n' "${S}│                                             │${X}"
if [ -z "$ERRORES" ]; then
    printf '%s\n' "${S}│      ${B}${G}▪  ${W}I N S T A L A C I Ó N   ${G}O K  ${G}▪${S}      │${X}"
    printf '%s\n' "${S}│          ${Y}ENTORNO LISTO PARA OPERAR${S}          │${X}"
else
    printf '%s\n' "${S}│      ${B}${R}▪  ${W}F A L T Ó   A L G O  ${R}▪${S}            │${X}"
    printf '%s\n' "${S}│       ${Y}Revisa: ${W}${ERRORES}${S}   │${X}"
fi
printf '%s\n' "${S}│                                             │${X}"
printf '%s\n' "${S}│  ┌─ ${B}${Y}PASO FINAL (SI NO ABRE SOLO)${S} ────────┐  │${X}"
printf '%s\n' "${S}│  │  ${C}1.${W} Copia y pega: ${B}${G}source ~/.bashrc${X}  ${S}│  │${X}"
printf '%s\n' "${S}│  │     ${W}y toca ${B}${C}ENTER (↵)${X}     ${S}│  │${X}"
printf '%s\n' "${S}│  │  ${C}2.${W} Y luego escribe: ${B}${C}graf${W} + ${B}${C}ENTER${X} ${S}│  │${X}"
printf '%s\n' "${S}│  └───────────────────────────────────────┘  │${X}"
printf '%s\n' "${S}│                                             │${X}"
printf '%s\n' "${S}│  ┌─ ${B}${Y}CONTROL DE COMANDOS${S} ─────────────────┐  │${X}"
printf '%s\n' "${S}│  │  ${C}• ${W}Parar / Salir: ${B}${R}CTRL + C${W} / ${R}CTRL + D${X} ${S}│  │${X}"
printf '%s\n' "${S}│  │  ${C}• ${W}Fix (${B}${Y}algraf${W}): Repara librerías .py${S} │  │${X}"
printf '%s\n' "${S}│  └───────────────────────────────────────┘  │${X}"
printf '%s\n' "${S}└─────────────────────────────────────────────┘${X}"
printf '%s\n' " ${Y}⚡ ${W}Abriendo Panel de Control en 3s...${X}"

sleep 3
tput cnorm 2>/dev/null
exec bash -ic "graf"
