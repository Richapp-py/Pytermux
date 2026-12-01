"""Gestor de scripts Python para PC y Termux — GRAFF // PY-ENGINE v1.2.

Paleta: Deep Obsidian + Púrpura Eléctrico + Cyan Neón + Naranja Solar.
Uso: graf            (abre el menú)
     graff           (alias alternativo)
     graf --instalar (repara carpetas, alias y lanzador)
     graf --verificar (audita e instala dependencias)
     graf --deps-auto (igual, sin pausas, para el instalador)
"""

from __future__ import annotations

import datetime
import importlib.util
import os
import re
import shutil
import subprocess
import sys
import time
from pathlib import Path

# Paleta Deep Obsidian + Púrpura Eléctrico + Cyan Neón + Naranja Solar (ANSI 256)
PUR = "\033[38;5;135m"  # Púrpura Eléctrico (#9d4edd - gráfica central / marca)
LAV = "\033[38;5;183m"  # Lavanda Suave (etiquetas secundarias)
CYN = "\033[38;5;45m"   # Cyan Eléctrico (#00e5ff - gráfica derecha / conteos)
ORG = "\033[38;5;208m"  # Naranja Solar (#ff8c00 - badges / botones / prompt)
IND = "\033[38;5;60m"   # Índigo Pizarra (bordes de contenedores)
WHT = "\033[38;5;255m"  # Blanco Puro (títulos / valores)
RED = "\033[38;5;196m"  # Rojo Neón (LEDs / Salir)
B = "\033[1m"
X = "\033[0m"

ANCHO = 45
DENTRO = ANCHO - 2

LEDS = [
    f"{B}{RED}● {IND}○ ○{X}",
    f"{B}{RED}● {WHT}● {IND}○{X}",
    f"{B}{RED}● {WHT}● {RED}●{X}",
    f"{IND}○ {B}{WHT}● {RED}●{X}",
    f"{IND}○ ○ {B}{RED}●{X}",
    f"{IND}○ ○ ○{X}",
]

ONDAS = [
    "▁▂▄▆█▆▄▂▃▅▇█▇▅▃▂",
    "▂▄▆█▆▄▂▃▅▇█▇▅▃▂▁",
    "▄▆█▆▄▂▃▅▇█▇▅▃▂▁▂",
    "▆█▆▄▂▃▅▇█▇▅▃▂▁▂▄",
    "█▆▄▂▃▅▇█▇▅▃▂▁▂▄▆",
    "▆▄▂▃▅▇█▇▅▃▂▁▂▄▆█",
]

GIRO = "|/-\\"
ANSI = re.compile(r"\x1b\[[0-9;]*m")

DEPENDENCIAS = [
    ("colorama", "colorama"), ("termcolor", "termcolor"), ("requests", "requests"),
    ("cloudscraper", "cloudscraper"), ("beautifulsoup4", "bs4"), ("pysocks", "socks"),
    ("tqdm", "tqdm"), ("rich", "rich"), ("httpx", "httpx"), ("aiohttp", "aiohttp"),
    ("urllib3", "urllib3"), ("certifi", "certifi"), ("charset-normalizer", "charset_normalizer"),
    ("idna", "idna"), ("soupsieve", "soupsieve"), ("pycryptodome", "Crypto"),
    ("user-agent", "user_agent"), ("fake-useragent", "fake_useragent"), ("lxml", "lxml"),
    ("psutil", "psutil"), ("pyfiglet", "pyfiglet"), ("tabulate", "tabulate"),
    ("python-dotenv", "dotenv"), ("unidecode", "unidecode"), ("faker", "faker"),
    ("pyshorteners", "pyshorteners"), ("telethon", "telethon"), ("ping3", "ping3"),
]

ES_TERMUX = "com.termux" in os.environ.get("PREFIX", "")
RAIZ = Path("/storage/emulated/0") if ES_TERMUX else Path(os.environ.get("GRAF_RAIZ", "D:\\"))

# ==============================================================================
# DIRECTORIOS DEL MENÚ PRINCIPAL (Puedes añadir la opción "3", "4", etc. aquí)
# ==============================================================================
CARPETAS: dict[str, tuple[str, Path]] = {
    "1": ("Pytermux", RAIZ / "Pytermux"),
    "2": ("Files py", RAIZ / "Files py"),
    # "3": ("Hits", RAIZ / "Hits"),
    # "4": ("Combo", RAIZ / "Combo"),
}

ALIAS = {
    "Termux": (
        'alias graf=\'python "$HOME/.graf/graf.py"\'',
        'alias graff=\'python "$HOME/.graf/graf.py"\'',
        'alias algraf=\'python "$HOME/.graf/graf.py" --verificar\'',
    ),
    "Windows": (
        '@doskey graf=python "%LOCALAPPDATA%\\GRAF\\graf.py" $*',
        '@doskey graff=python "%LOCALAPPDATA%\\GRAF\\graf.py" $*',
        '@doskey algraf=python "%LOCALAPPDATA%\\GRAF\\graf.py" --verificar',
    ),
}


def margen_izq() -> str:
    cols = shutil.get_terminal_size(fallback=(49, 24)).columns
    pad = max(2, (cols - ANCHO) // 2)
    return " " * pad


def visible(texto: str) -> int:
    return len(ANSI.sub("", texto))


def marco(interior: str = "", sangria: int = 0) -> str:
    relleno = max(0, DENTRO - sangria - visible(interior))
    return f"{IND}│{X}{' ' * sangria}{interior}{' ' * relleno}{IND}│{X}"


def sep(titulo: str = "") -> str:
    if not titulo:
        return f"{IND}├{'─' * DENTRO}┤{X}"
    bloque = f"─[ {B}{CYN}{titulo}{IND} ]"
    relleno = max(0, DENTRO - visible(bloque))
    return f"{IND}├{bloque}{'─' * relleno}┤{X}"


def barra(pct: int, ancho: int = 20) -> str:
    llenos = min(ancho, max(0, pct * ancho // 100))
    return f"{PUR}[{B}{CYN}{'█' * llenos}{X}{IND}{'░' * (ancho - llenos)}{PUR}]{X}"


def cabecera(frame: int = 2) -> list[str]:
    led = LEDS[frame % len(LEDS)]
    return [
        f"{IND}┌─[{led}{IND}]──[ {B}{PUR}>> GRAFF {IND}// {CYN}PY-ENGINE {IND}]───┐{X}",
        marco(),
    ]


def dibujar_pantalla(lineas: list[str]) -> None:
    pad = margen_izq()
    bloque = "\n".join(f"{pad}{linea}" for linea in lineas)
    sys.stdout.write("\033[H\n\n" + bloque + "\n")
    sys.stdout.flush()


def leer(render) -> str:
    os.system("clear")
    sys.stdout.write("\033[?25l")
    buffer = ""
    frame = 0
    try:
        import select
        import termios
        import tty
        descriptor = sys.stdin.fileno()
        if not sys.stdin.isatty():
            raise OSError
        previo = termios.tcgetattr(descriptor)
        tty.setcbreak(descriptor)
        try:
            while True:
                render(frame, buffer)
                frame += 1
                if select.select([sys.stdin], [], [], 0.22)[0]:
                    tecla = sys.stdin.read(1)
                    if tecla in ("", "\n", "\r"):
                        if tecla == "":
                            raise EOFError
                        return buffer.strip().lower()
                    if tecla in ("\x7f", "\b"):
                        buffer = buffer[:-1]
                    elif tecla == "\x03":
                        raise KeyboardInterrupt
                    elif tecla.isprintable() and len(buffer) < 6:
                        buffer += tecla
        finally:
            termios.tcsetattr(descriptor, termios.TCSADRAIN, previo)
    except Exception:
        render(2, "")
        try:
            return input().strip().lower()
        except EOFError:
            os.system("clear")
            sys.exit(0)
    finally:
        sys.stdout.write("\033[?25h")


def total_scripts_global() -> int:
    suma = 0
    for _, ruta in CARPETAS.values():
        if ruta.exists():
            suma += sum(1 for f in ruta.iterdir() if f.suffix.lower() == ".py")
    return suma


def contar(ruta: Path) -> str:
    if not ruta.exists():
        return f"{RED}no existe{X}"
    total = sum(1 for f in ruta.iterdir() if f.suffix.lower() == ".py")
    if total == 0:
        return f"{IND}00 vacio{X}"
    return f"{B}{CYN}{total:02d} scripts{X}"


def menu(aviso: str = "") -> None:
    while True:
        claves_ordenadas = sorted(CARPETAS.keys(), key=int)
        rango_txt = f"1-{claves_ordenadas[-1]}" if len(claves_ordenadas) > 1 else claves_ordenadas[0]

        def render(frame: int, buffer: str) -> None:
            reloj = datetime.datetime.now().strftime("%H:%M:%S")
            onda = ONDAS[frame % len(ONDAS)]
            tot_py = total_scripts_global()

            lineas = cabecera(frame)
            lineas += [
                marco(f"{B}{PUR}*  {WHT}P A N E L   {ORG}D E   {WHT}C O N T R O L  {PUR}*{X}", 4),
                marco(f"{LAV}PY-ENGINE v1.2 {IND}│ {B}{CYN}{reloj}{X}", 9),
                marco(),
                sep("TELEMETRIA & ACTIVIDAD"),
                marco(),
                marco(f"{B}{PUR}{onda[:8]}{CYN}{onda[8:]}{X}   {B}{WHT}{tot_py:02d} SCRIPTS .PY{X}", 2),
                marco(f"{LAV}MODO: {B}{ORG}NEON DARK{X}  {IND}│  {LAV}CORE: {B}{CYN}ONLINE{X}", 2),
                marco(),
                sep("DIRECTORIOS DE TRABAJO"),
                marco(),
            ]
            for clave in claves_ordenadas:
                nombre_dir, ruta_dir = CARPETAS[clave]
                etiqueta = nombre_dir[:20].ljust(20)
                lineas.append(
                    marco(f"{B}{ORG}[{WHT}{int(clave):02d}{ORG}]{X} {WHT}{etiqueta} {contar(ruta_dir)}", 2)
                )

            lineas += [
                marco(),
                sep("ACCIONES & SISTEMA"),
                marco(),
                marco(f"{B}{PUR}[{WHT}09{PUR}]{X} {WHT}Auditar Librerias   {B}{RED}[{WHT}00{RED}]{X} {LAV}Salir{X}", 2),
                marco(),
                f"{IND}└{'─' * DENTRO}┘{X}",
                f" {B}{ORG}❯ {WHT}Opcion {PUR}[{WHT}{rango_txt} / 9 / 0{PUR}]{WHT}: {B}{CYN}{buffer}{ORG}█{X}" + " " * (8 - len(buffer)),
            ]
            if aviso:
                lineas.append(f" {RED}! {aviso}{X}" + " " * max(0, 40 - len(aviso)))
            dibujar_pantalla(lineas)

        opcion = leer(render)
        aviso = ""
        if opcion in ("0", "00"):
            os.system("clear")
            return
        if opcion.isdigit() and str(int(opcion)) in CARPETAS:
            clave = str(int(opcion))
            devuelto = listar(*CARPETAS[clave])
            if devuelto:
                aviso = devuelto
        elif opcion in ("9", "09"):
            dependencias()
        else:
            aviso = "OPCION INVALIDA"


def listar(titulo: str, ruta: Path) -> str:
    aviso = ""
    while True:
        ruta.mkdir(parents=True, exist_ok=True)
        archivos = sorted(
            (f for f in ruta.iterdir() if f.suffix.lower() == ".py" and f.is_file()),
            key=lambda f: f.name.lower(),
        )

        def render(frame: int, buffer: str) -> None:
            lineas = cabecera(frame)
            lineas[1] = marco(f"{B}{ORG}* {titulo.upper()} *{X}", max(1, (DENTRO - len(titulo) - 4) // 2))
            lineas += [marco(), sep(f"SCRIPTS ({len(archivos):02d})"), marco()]
            if archivos:
                for numero, archivo in enumerate(archivos, 1):
                    nombre = archivo.name if len(archivo.name) <= 30 else archivo.name[:27] + "..."
                    lineas.append(marco(f"{B}{ORG}[{WHT}{numero:02d}{ORG}]{X} {WHT}{nombre}{X}", 2))
            else:
                lineas.append(marco(f"{LAV}No hay scripts .py en esta carpeta{X}", 2))
            lineas += [
                marco(),
                sep("NAVEGACION"),
                marco(),
                marco(f"{B}{RED}[{WHT}00{RED}]{X} {WHT}Volver atras   {B}{CYN}[{WHT}R{CYN}]{X} {WHT}Recargar{X}", 2),
                marco(),
                f"{IND}└{'─' * DENTRO}┘{X}",
                f" {B}{ORG}❯ {WHT}Script {PUR}[{WHT}0-{len(archivos)}{PUR}]{WHT}: {B}{CYN}{buffer}{ORG}█{X}" + " " * (14 - len(str(len(archivos))) - len(buffer)),
            ]
            if aviso:
                lineas.append(f" {RED}! {aviso}{X}" + " " * max(0, 40 - len(aviso)))
            dibujar_pantalla(lineas)

        eleccion = leer(render)
        aviso = ""
        if eleccion in ("0", "00"):
            return ""
        if eleccion == "r":
            continue
        if eleccion.isdigit() and 1 <= int(eleccion) <= len(archivos):
            ejecutar(archivos[int(eleccion) - 1])
        else:
            aviso = "SELECCION INVALIDA"


def ejecutar(script: Path) -> None:
    os.system("clear")
    pad = margen_izq()
    print("\n")
    print(f"{pad}{IND}┌─[{LEDS[2]}{IND}]──[ {B}{PUR}>> GRAFF {IND}// {CYN}EXECUTION {IND}]───┐{X}")
    print(f"{pad}{marco(f'{B}{ORG}> EJECUTANDO:{X} {WHT}{script.name[:26]}{X}', 1)}")
    print(f"{pad}{IND}└{'─' * DENTRO}┘{X}\n")
    try:
        subprocess.run([sys.executable, str(script)], cwd=str(script.parent))
    except KeyboardInterrupt:
        print(f"\n{ORG}! Ejecucion detenida por usuario.{X}")
    print(f"\n{IND}{'─' * ANCHO}{X}")
    input(f"{B}{CYN}✔ Finalizado. {WHT}Presiona Enter para volver...{X}")


def falta(importacion: str) -> bool:
    if importlib.util.find_spec(importacion) is not None:
        return False
    if not ES_TERMUX:
        sitio = Path(sys.prefix) / "Lib" / "site-packages"
        if sitio.exists():
            for carpeta in sitio.glob(importacion.split(".")[0] + "*"):
                if carpeta.is_dir() or carpeta.suffix in (".py", ".pyd"):
                    return False
    return True


def hud(frame: int, total: int, listos: int, faltan: int, pct: int, conteo: str,
        mensaje: str, historial: list[tuple[str, str]]) -> list[str]:
    lineas = cabecera(frame)
    lineas[1] = marco(f"{B}{ORG}* DEPENDENCIAS DE PYTHON *{X}", 8)
    lineas += [
        marco(),
        sep("AUDITORIA DE PAQUETES"),
        marco(),
        marco(f"{WHT}Total: {PUR}{total:02d} {IND}│ {WHT}Listos: {B}{CYN}{listos:02d}{X} {IND}│ {WHT}Faltan: {ORG}{faltan:02d}{X}", 2),
        marco(),
        sep("PROGRESO EN VIVO"),
        marco(),
        marco(f"{barra(pct)} {B}{WHT}{pct:3d}% {LAV}{conteo}{X}", 2),
        marco(f"{CYN}{mensaje[:36]}{X}", 2),
        marco(),
        sep("ULTIMOS PROCESADOS"),
    ]
    for nombre, etiqueta in (historial[-4:] + [("", "")] * 4)[:4]:
        if not nombre:
            lineas.append(marco())
            continue
        if etiqueta == "OK":
            icono, orden = f"{B}{CYN}✔{X}", f"{B}{CYN}[OK]{X}"
        elif etiqueta == "ERR":
            icono, orden = f"{RED}✖{X}", f"{RED}[ERROR]{X}"
        else:
            icono, orden = f"{ORG}▸{X}", f"{ORG}[INSTALANDO]{X}"
        lineas.append(marco(f"{icono} {WHT}{nombre[:20].ljust(20)} {orden}", 2))
    lineas += [marco(), f"{IND}└{'─' * DENTRO}┘{X}"]
    return lineas


def dependencias(automatico: bool = False) -> None:
    os.system("clear")
    sys.stdout.write("\033[?25l")
    total = len(DEPENDENCIAS)
    faltantes: list[tuple[str, str]] = []
    historial: list[tuple[str, str]] = []

    try:
        for indice, (pip_nombre, importacion) in enumerate(DEPENDENCIAS, 1):
            pct = indice * 100 // total
            if falta(importacion):
                faltantes.append((pip_nombre, importacion))
            else:
                historial.append((pip_nombre, "OK"))
            dibujar_pantalla(hud(
                indice, total, indice - len(faltantes), len(faltantes), pct,
                f"({indice}/{total})", f"Validando {pip_nombre}...", historial))
            time.sleep(0.04)

        if not faltantes:
            dibujar_pantalla(hud(
                2, total, total, 0, 100, "(LISTO)", "Todos los paquetes instalados.", historial))
        else:
            for segundos in (2, 1):
                dibujar_pantalla(hud(
                    segundos, total, total - len(faltantes), len(faltantes), 0,
                    f"(0/{len(faltantes)})", f"Auto-instalando en {segundos}s...", historial))
                time.sleep(0.8)

            instalados = 0
            for indice, (pip_nombre, _) in enumerate(faltantes, 1):
                proceso = subprocess.Popen(
                    [sys.executable, "-m", "pip", "install", "--no-input", "-q", pip_nombre],
                    stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
                )
                frame = 0
                while proceso.poll() is None:
                    dibujar_pantalla(hud(
                        frame, total, (total - len(faltantes)) + instalados,
                        len(faltantes) - instalados, (indice - 1) * 100 // len(faltantes),
                        f"({indice}/{len(faltantes)})", f"{GIRO[frame % 4]} Instalando {pip_nombre}...",
                        historial + [(pip_nombre, "RUN")]))
                    frame += 1
                    time.sleep(0.16)
                historial.append((pip_nombre, "OK" if proceso.returncode == 0 else "ERR"))
                instalados += 1 if proceso.returncode == 0 else 0

            dibujar_pantalla(hud(
                2, total, (total - len(faltantes)) + instalados,
                len(faltantes) - instalados, 100, "(FIN)", "Proceso finalizado.", historial))
    finally:
        sys.stdout.write("\033[?25h")

    if not automatico:
        pad = margen_izq()
        input(f"\n{pad}{B}{CYN}✔ {WHT}Presiona Enter para volver...{X}")


def crear_carpetas() -> list[Path]:
    creadas = []
    for _, ruta in CARPETAS.values():
        try:
            ruta.mkdir(parents=True, exist_ok=True)
            creadas.append(ruta)
        except OSError as error:
            print(f"  ✖ {ruta}: {error}")
    return creadas


def instalar_windows() -> int:
    destino = Path(os.environ["LOCALAPPDATA"]) / "GRAF"
    destino.mkdir(parents=True, exist_ok=True)
    if Path(__file__).resolve() != (destino / "graf.py").resolve():
        shutil.copyfile(Path(__file__).resolve(), destino / "graf.py")
    (destino / "graf.cmd").write_text(f'@echo off\r\npython "{destino}\\graf.py" %*\r\n', encoding="utf-8")
    return 0


def instalar_termux() -> int:
    import stat
    hogar = Path(os.environ["HOME"])
    destino = hogar / ".graf"
    destino.mkdir(parents=True, exist_ok=True)
    if Path(__file__).resolve() != (destino / "graf.py").resolve():
        shutil.copyfile(Path(__file__).resolve(), destino / "graf.py")
    (destino / "env").write_text(f"GRAF_RAIZ={RAIZ}\n", encoding="utf-8")

    for nombre_bin in ("graf", "graff"):
        lanzador = Path(os.environ["PREFIX"]) / "bin" / nombre_bin
        lanzador.write_text(
            '#!/data/data/com.termux/files/usr/bin/sh\n[ -f "$HOME/.graf/env" ] && . "$HOME/.graf/env"\n'
            'exec python "$HOME/.graf/graf.py" "$@"\n', encoding="utf-8")
        lanzador.chmod(lanzador.stat().st_mode | stat.S_IEXEC)

    configuracion = hogar / ".bashrc"
    configuracion.touch(exist_ok=True)
    actual = configuracion.read_text(encoding="utf-8", errors="replace")
    for bloque in ALIAS["Termux"]:
        if bloque.split("=")[0] not in actual:
            with configuracion.open("a", encoding="utf-8") as manejador:
                manejador.write(f"{bloque}\n")
    return 0


def instalar() -> int:
    creadas = crear_carpetas()
    if len(creadas) != len(CARPETAS):
        print("\n! Faltaron carpetas. Revisa permisos.\n")
        return 1
    return instalar_termux() if ES_TERMUX else instalar_windows()


def principal() -> int:
    for flujo in (sys.stdout, sys.stderr):
        try:
            flujo.reconfigure(encoding="utf-8")
        except AttributeError:
            pass

    global RAIZ, CARPETAS
    archivo = Path(os.environ.get("HOME", "")).joinpath(".graf", "env")
    if ES_TERMUX and archivo.is_file() and not os.environ.get("GRAF_RAIZ"):
        for fila in archivo.read_text(encoding="utf-8").splitlines():
            if fila.startswith("GRAF_RAIZ="):
                RAIZ = Path(fila.split("=", 1)[1].strip())
                CARPETAS = {k: (v[0], RAIZ / v[1].name) for k, v in CARPETAS.items()}

    try:
        if "--instalar" in sys.argv:
            return instalar()
        if "--deps-auto" in sys.argv:
            dependencias(automatico=True)
            return 0
        if "--verificar" in sys.argv or "--deps" in sys.argv:
            dependencias()
            return 0
        menu()
        return 0
    except KeyboardInterrupt:
        os.system("clear")
        return 130


if __name__ == "__main__":
    sys.exit(principal())