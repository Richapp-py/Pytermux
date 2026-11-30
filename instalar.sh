#!/data/data/com.termux/files/usr/bin/bash
# Instalador del entorno Graff (Termux).
# Uso local:  bash instalar.sh
# Uso remoto: curl -fsSL https://HOST/instalar.sh | GRAF_REPO=https://HOST bash

set -u
export PYTHONIOENCODING=utf-8
export GRAF_REPO="https://raw.githubusercontent.com/Richapp-py/Pytermux/main"
AQUI="$(cd "$(dirname "$0")" && pwd)"

C=$'\033[96m'; Y=$'\033[93m'; W=$'\033[97m'; S=$'\033[90m'
G=$'\033[92m'; R=$'\033[91m'; B=$'\033[1m'; D=$'\033[2m'; X=$'\033[0m'

if [ -z "${PREFIX:-}" ]; then
    clear
    echo "Esto es solo para Termux."
    exit 1
fi

E1="·"; E2="·"; E3="·"; E4="·"; E5="·"
ERRORES=""

read -r -d '' HUD <<'PLANTILLA'
╭─[● ● ●]──────[ ⎚-⎚ Graff // INSTALLER ]─────╮
│                                             │
│      ▪  I N S T A L A D O R   G R A F F  ▪  │
│         DESPLIEGUE DE ENTORNO PYTHON        │
│                                             │
├─[ PROGRESO DE INSTALACIÓN ]─────────────────┤
│                                             │
│  [████████████░░░░░░░░]  60%                │
│  ⠸ Instalando librerías...                  │
│                                             │
├─[ ETAPAS DEL SISTEMA ]──────────────────────┤
│                                             │
│  E1  [01] Repositorios Termux               │
│  E2  [02] Python 3 & Curl                   │
│  E3  [03] Librerías (requests, rich)        │
│  E4  [04] Almacenamiento y Carpetas         │
│  E5  [05] Panel de Control (graf)           │
│                                             │
╰─────────────────────────────────────────────╯
PLANTILLA

read -r -d '' HUD_FINAL <<'PLANTILLA'
╭─[● ● ●]──────[ ⎚-⎚ Graff // SYSTEM CORE ]───╮
│                                             │
│      ▪  I N S T A L A C I Ó N   O K  ▪      │
│          ENTORNO LISTO PARA OPERAR          │
│                                             │
├─[ PASO FINAL (SI NO ABRE SOLO) ]────────────┤
│                                             │
│  1. Copia y pega: source ~/.bashrc          │
│     y toca ENTER (↵)                        │
│  2. Y luego escribe: graf + ENTER (↵)       │
│                                             │
├─[ CONTROL DE COMANDOS ]─────────────────────┤
│                                             │
│  • Parar / Salir: CTRL + C / CTRL + D       │
│  • Fix (algraf): Repara librerías .py       │
│                                             │
╰─────────────────────────────────────────────╯
PLANTILLA

tput civis 2>/dev/null
trap 'tput cnorm 2>/dev/null' EXIT

pintar() {
    local pct=$1 msg=$2 spin=$3
    local llenos=$((pct * 24 / 100)) vacios=$((24 - pct * 24 / 100))
    local sangria
    sangria=$(printf "%$((45 - 31 - ${#pct}))s" " ")

    printf '\033[H'
    printf '%s\n' "$HUD" |
    sed \
        -e "s|  E1 |  ${E1} |" -e "s|  E2 |  ${E2} |" -e "s|  E3 |  ${E3} |" \
        -e "s|  E4 |  ${E4} |" -e "s|  E5 |  ${E5} |" |
    sed \
        -e "s|\[█*░*\]|[${G}$(printf "%${llenos}s" "" | tr ' ' '█')${X}${D}$(printf "%${vacios}s" "" | tr ' ' '░')${X}${C}]|" \
        -e "s| 60%|$(printf '%4d' "$pct")%${X}|" \
        -e "s|⠸ ${X}|${C}${spin} ${X}|" \
        -e "s|Instalando librerías\.\.\.|${W}$(printf '%-32.32s' "$msg")${X}|"
    printf '\n'
}

ejecutar_paso() {
    local pct_ini=$1 pct_fin=$2 texto=$3
    shift 3

    "$@" >/dev/null 2>&1 &
    local pid=$!
    local frames=(⠋ ⠙ ⠹ ⠸ ⠼ ⠴ ⠦ ⠧ ⠇ ⠏)
    local i=0 pct=$pct_ini

    while kill -0 "$pid" 2>/dev/null; do
        pintar "$pct" "$texto" "${frames[$i]}"
        i=$(( (i + 1) % 10 ))
        [ "$pct" -lt $((pct_fin - 1)) ] && pct=$((pct + 1))
        sleep 0.18
    done
    wait "$pid"
}

clear
E1="${Y}▸"
ejecutar_paso 2 20 "Actualizando repositorios..." bash -c "yes | pkg update -y && yes | pkg upgrade -y"
E1="${G}✔"

E2="${Y}▸"
ejecutar_paso 21 45 "Instalando Python y Curl..." bash -c "yes | pkg install -y python curl git"
command -v python >/dev/null 2>&1 || ERRORES="${ERRORES}python "
E2="${G}✔"

E3="${Y}▸"
ejecutar_paso 46 78 "Instalando librerías..." bash -c "curl -fsSL \"$GRAF_REPO/requirements.txt\" -o /tmp/req.txt && python -m pip install -q --upgrade pip && python -m pip install -q -r /tmp/req.txt"
E3="${G}✔"

E4="${Y}▸"
pintar 82 "Permiso de almacenamiento..." ⚡
termux-setup-storage >/dev/null 2>&1
for _ in 1 2 3 4 5 6 7 8 9 10; do [ -d /sdcard ] && break; sleep 1; done
if [ -d /sdcard ]; then
    for carpeta in Hits Combo Proxies Pytermux "Files py"; do
        mkdir -p "/storage/emulated/0/$carpeta"
    done
else
    ERRORES="${ERRORES}permiso "
fi
E4="${G}✔"

E5="${Y}▸"
ejecutar_paso 86 98 "Instalando Panel Graff..." bash -c "mkdir -p ~/.graf && if [ -f '$AQUI/graf.py' ]; then cp '$AQUI/graf.py' ~/.graf/graf.py; else curl -fsSL \"$GRAF_REPO/graf.py\" -o ~/.graf/graf.py; fi && python ~/.graf/graf.py --instalar"
grep -qxF 'alias graf="python ~/.graf/graf.py"' ~/.bashrc 2>/dev/null || echo 'alias graf="python ~/.graf/graf.py"' >> ~/.bashrc
grep -qxF 'alias algraf="python ~/.graf/graf.py --verificar"' ~/.bashrc 2>/dev/null || echo 'alias algraf="python ~/.graf/graf.py --verificar"' >> ~/.bashrc
E5="${G}✔"

pintar 100 "Instalación completada." ✔
sleep 0.8
tput cnorm 2>/dev/null

clear
printf '%s\n' "$HUD_FINAL"
printf '\n %s\n' "${Y}⚡ ${W}Abriendo Panel de Control en 3 segundos...${X}"
sleep 3
