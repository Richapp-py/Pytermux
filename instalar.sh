#!/data/data/com.termux/files/usr/bin/bash
# Instalador del entorno Graff (Termux).
# Uso local:  bash instalar.sh
# Uso remoto: curl -fsSL https://HOST/instalar.sh | GRAF_REPO=https://HOST bash

set -u

R=$'\033[96m'; Y=$'\033[93m'; G=$'\033[90m'; X=$'\033[0m'
ANCHO=56

linea() { printf '%s│%s%-*s%s│%s\n' "$G" "$X" "$((ANCHO - 2))" "$1" "$G" "$X"; }
titulo() { clear; linea ""; linea "${Y}$1${X}"; linea ""; }
paso() { linea " [$1] $2"; }
ok() { linea "      ✓ $1"; }
malo() { linea "      ✖ $1"; }

if [ -z "${PREFIX:-}" ]; then
    clear
    echo "Esto es solo para Termux. En esta PC usa el instalador de Windows."
    exit 1
fi

titulo "INSTALADOR GRAFF"
linea ""
linea "   ${Y}No uses Play Store${X}: Termux se instala desde F-Droid."
linea ""

paso 1 "Actualizando Termux"
yes | pkg update -y >/dev/null 2>&1
yes | pkg upgrade -y >/dev/null 2>&1
ok "Paquetes al día"

paso 2 "Instalando Python, git y curl"
yes | pkg install -y python git curl >/dev/null 2>&1
command -v python >/dev/null 2>&1 || { malo "No se pudo instalar Python"; exit 1; }
ok "Python $(python -V 2>&1 | cut -d' ' -f2)"

paso 3 "Pidiendo permiso de archivos"
termux-setup-storage >/dev/null 2>&1
for _ in 1 2 3 4 5 6 7 8 9 10; do [ -d /sdcard ] && break; sleep 1; done
[ -d /sdcard ] || { malo "Concede el permiso y repite"; exit 1; }
ok "Almacenamiento listo"

paso 4 "Instalando el panel"
mkdir -p "$HOME/.graf"
if [ -f ./graf.py ]; then
    cp ./graf.py "$HOME/.graf/graf.py"
    ok "Panel copiado desde el archivo local"
elif [ -n "${GRAF_REPO:-}" ]; then
    curl -fsSL "$GRAF_REPO/graf.py" -o "$HOME/.graf/graf.py" || { malo "Descarga fallida"; exit 1; }
    ok "Panel descargado"
else
    malo "Falta graf.py al lado o la variable GRAF_REPO"
    exit 1
fi

paso 5 "Creando carpetas en la memoria"
for carpeta in Hits Combo Proxies "Pytermux" "Files py"; do
    mkdir -p "/storage/emulated/0/$carpeta"
done
ok "Hits · Combo · Proxies · Pytermux · Files py"

python "$HOME/.graf/graf.py" --instalar | sed 's/^/      /'
python "$HOME/.graf/graf.py" --deps < /dev/tty

titulo "INSTALACIÓN TERMINADA"
linea "   Recarga la consola y escribe:  ${Y}source ~/.bashrc${X}"
linea "   Luego abre el panel con:  ${Y}graf${X}"
linea "   Reparar dependencias:  ${Y}algraf${X}"
linea ""
