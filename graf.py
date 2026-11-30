"""Gestor de scripts Python para PC y Termux.

Uso: graf            (abre el menú)
     graf --instalar (repara carpetas, alias y lanzador)
     graf --deps     (audita e instala dependencias)
     graf --deps-auto (igual, sin pausas, para el instalador)
"""

from __future__ import annotations

import importlib.util
import os
import re
import select
import shutil
import stat
import subprocess
import sys
import time
from pathlib import Path

C = "\033[96m"
Y = "\033[93m"
W = "\033[97m"
S = "\033[90m"
G = "\033[92m"
R = "\033[91m"
B = "\033[1m"
X = "\033[0m"

LEDS = (
    f"{B}{R}● {S}○ ○{X}",
    f"{B}{R}● {W}● {S}○{X}",
    f"{B}{R}● {W}● {R}●{X}",
    f"{S}○ {B}{W}● {R}●{X}",
    f"{S}○ ○ {B}{R}●{X}",
    f"{S}○ ○ ○{X}",
)
GIRO = "⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏"

ANSI = re.compile(r"\x1b\[[0-9;]*m")
ANCHO = 47
CABECERA = "{S}┌─[{led}{S}]──[ {B}{C}⎚-⎚ Graff {S}// {titulo}{S} ]───────┐{X}"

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
ES_FUENTE = Path(__file__).suffix == ".py"
RAIZ = Path("/storage/emulated/0") if ES_TERMUX else Path(os.environ.get("GRAF_RAIZ", "D:\\"))

CARPETAS: dict[str, tuple[str, Path]] = {
    "1": ("Pytermux", RAIZ / "Pytermux"),
    "2": ("Files py", RAIZ / "Files py"),
    "3": ("Hits", RAIZ / "Hits"),
    "4": ("Combo", RAIZ / "Combo"),
    "5": ("Proxies", RAIZ / "Proxies"),
}

ALIAS = {
    "Termux": (
        'alias graf=\'python "$HOME/.graf/graf.py"\'',
        'alias algraf=\'python "$HOME/.graf/graf.py" --verificar\'',
        'alias garf=\'python "$HOME/.graf/graf.py" --verificar\'',
    ),
    "Windows": (
        "@doskey graf=python \"%LOCALAPPDATA%\\GRAF\\graf.py\" $*",
        "@doskey algraf=python \"%LOCALAPPDATA%\\GRAF\\graf.py\" --verificar",
        "@doskey garf=python \"%LOCALAPPDATA%\\GRAF\\graf.py\" --verificar",
    ),
}

ANSI_RE = ANSI


def visible(texto: str) -> int:
    return len(ANSI_RE.sub("", texto))


def marco(interior: str, sangria: str = "") -> str:
    relleno = max(0, ANCHO - 2 - visible(sangria) - visible(interior))
    return f"{S}│{sangria}{X}{interior}{' ' * relleno}{S}│{X}"


def barra(pct: int, ancho: int = 20) -> str:
    llenos = min(ancho, max(0, pct * ancho // 100))
    return f"{C}[{G}{'█' * llenos}{S}{'░' * (ancho - llenos)}{C}]{X}"


def pintar(pantalla: list[str]) -> None:
    sys.stdout.write("\033[H" + "\n".join(pantalla) + "\n")
    sys.stdout.flush()


def cabecera(frame: int, titulo: str = "SYSTEM CORE") -> list[str]:
    return [
        f"{S}┌─[{LEDS[frame % len(LEDS)]}{S}]──[ {B}{C}⎚-⎚ Graff {S}// {W}{titulo}{S} ]────┐{X}",
        marco(""),
        marco(f"{B}{C}▪  {W}P A N E L   {C}D E   {W}C O N T R O L  {C}▪{X}", "      "),
    ]


def leer(render) -> str:
    """Lee una opción manteniendo el HUD animado."""
    os.system("clear")
    sys.stdout.write("\033[?25l")
    buffer = ""
    frame = 0
    try:
        import termios
        import tty
        descriptor = sys.stdin.fileno()
        previo = termios.tcgetattr(descriptor)
        tty.setcbreak(descriptor)
        try:
            while True:
                render(frame, buffer)
                frame += 1
                if select.select([sys.stdin], [], [], 0.22)[0]:
                    tecla = sys.stdin.read(1)
                    if tecla in ("\n", "\r"):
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
        return input().strip().lower()
    finally:
        sys.stdout.write("\033[?25h")


def contar(ruta: Path) -> str:
    if not ruta.exists():
        return f"{R}NO EXISTE{X}"
    total = sum(1 for f in ruta.iterdir() if f.suffix.lower() == ".py")
    return f"{G}{total:02d} scripts{X}"


def menu() -> None:
    while True:
        def render(frame: int, buffer: str) -> None:
            lineas = cabecera(frame)
            lineas[2] = marco(f"{Y}{'GESTOR DE SCRIPTS PYTHON'.center(ANCHO - 2)}{X}")
            lineas += [
                marco(""),
                f"{S}│  ┌─ {B}{Y}DIRECTORIOS DISPONIBLES{S} ─────────────┐  │{X}",
                marco(f"{C}[{W}01{C}] {W}Pytermux        {contar(CARPETAS['1'][1])}   {S}", "  │  "),
                marco(f"{C}[{W}02{C}] {W}Files py         {contar(CARPETAS['2'][1])}   {S}", "  │  "),
                f"{S}│  └───────────────────────────────────────┘  │{X}",
                marco(""),
                f"{S}│  ┌─ {B}{Y}SISTEMA Y HERRAMIENTAS{S} ──────────────┐  │{X}",
                marco(f"{C}[{W}09{C}] {W}Verificar paquetes faltantes     {S}", "  │  "),
                marco(f"{R}[{W}00{R}] {S}Salir a terminal                {S}", "  │  "),
                f"{S}│  └───────────────────────────────────────┘  │{X}",
                f"{S}└{'─' * (ANCHO - 2)}┘{X}",
                f" {C}❯ {W}Selecciona una opción {C}[{W}0-2 / 9{C}]{W}: {B}{C}{buffer}{W}█{X}       ",
            ]
            pintar(lineas)

        opcion = leer(render)
        if opcion in ("0", "00"):
            os.system("clear")
            return
        if opcion in ("9", "09"):
            dependencias()
        elif opcion in ("1", "2"):
            listar(*CARPETAS[opcion])
        elif opcion in ("3", "4", "5"):
            listar(*CARPETAS[opcion])


def listar(titulo: str, ruta: Path) -> None:
    while True:
        ruta.mkdir(parents=True, exist_ok=True)
        archivos = sorted(
            (f for f in ruta.iterdir() if f.suffix.lower() == ".py" and f.is_file()),
            key=lambda f: f.name.lower(),
        )

        def render(frame: int, buffer: str) -> None:
            lineas = cabecera(frame)
            lineas[2] = marco(f"{Y}{titulo.upper().center(ANCHO - 2)}{X}")
            lineas += ["", f"{S}│  ┌─ {B}{Y}SCRIPTS ENCONTRADOS ({len(archivos):02d}){S} ────────────┐  │{X}"]
            if archivos:
                for numero, archivo in enumerate(archivos, 1):
                    nombre = archivo.name if len(archivo.name) <= 30 else archivo.name[:27] + "..."
                    lineas.append(marco(f"{C}[{W}{numero:02d}{C}]{X}  {W}{nombre}{X}", "  │  "))
            else:
                lineas.append(marco(f"{Y}⚠ No hay archivos .py aquí.{X}", "  │  "))
            lineas += [
                f"{S}│  └───────────────────────────────────────┘  │{X}",
                marco(""),
                f"{S}│  ┌─ {B}{Y}NAVEGACIÓN{S} ──────────────────────────┐  │{X}",
                marco(f"{R}[{W}00{R}]  {W}Volver atrás     {C}[{W}R{C}]  {W}Recargar   {S}", "  │  "),
                f"{S}│  └───────────────────────────────────────┘  │{X}",
                f"{S}└{'─' * (ANCHO - 2)}┘{X}",
                f" {C}❯ {W}Número de script {C}[{W}0-{len(archivos)}{C}]{W}: {B}{C}{buffer}{W}█{X}       ",
            ]
            pintar(lineas)

        eleccion = leer(render)
        if eleccion in ("0", "00"):
            return
        if eleccion == "r":
            continue
        if eleccion.isdigit() and 1 <= int(eleccion) <= len(archivos):
            ejecutar(archivos[int(eleccion) - 1])


def ejecutar(script: Path) -> None:
    os.system("clear")
    print(f"{S}┌─[{LEDS[2]}{S}]──[ {B}{C}⎚-⎚ Graff {S}// {W}SYSTEM CORE{S} ]────┐{X}")
    print(f"{S}│ {B}{C}▶ EJECUTANDO:{X} {W}{script.name[:31].ljust(31)}{S}│{X}")
    print(f"{S}└{'─' * (ANCHO - 2)}┘{X}\n")
    try:
        subprocess.run([sys.executable, str(script)], cwd=str(script.parent))
    except KeyboardInterrupt:
        print(f"\n{Y}⚠ Ejecución detenida por el usuario.{X}")
    print(f"\n{S}{'─' * ANCHO}{X}")
    input(f"{C}✔ Finalizado. {W}Presiona Enter para volver...{X}")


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


def hud_dependencias(frame: int, total: int, listos: int, faltan: int, pct: int,
                     conteo: str, mensaje: str, historial: list[tuple[str, str]]) -> list[str]:
    lineas = cabecera(frame)
    lineas[2] = marco(f"{Y}{'DEPENDENCIAS DE PYTHON'.center(ANCHO - 2)}{X}")
    lineas += [
        marco(""),
        f"{S}│  ┌─ {B}{Y}AUDITORÍA DE PAQUETES{S} ───────────────┐  │{X}",
        marco(f"{W}Total: {C}{total:02d}  {S}│  {W}Listos: {G}{listos:02d}  {S}│ {W}Faltan: {R}{faltan:02d}{S}", "  │  "),
        f"{S}│  └───────────────────────────────────────┘  │{X}",
        marco(""),
        f"{S}│  ┌─ {B}{Y}PROGRESO DE INSTALACIÓN{S} ─────────────┐  │{X}",
        marco(f"{barra(pct)} {B}{W}{pct:3d}% {S}{conteo.ljust(7)}", "  │  "),
        marco(f"{W}{mensaje[:37].ljust(37)}", "  │  "),
        f"{S}│  └───────────────────────────────────────┘  │{X}",
        marco(""),
        f"{S}│  ┌─ {B}{Y}ÚLTIMOS PROCESADOS{S} ──────────────────┐  │{X}",
    ]
    for nombre, etiqueta in (historial[-4:] + [("", "")] * 4)[:4]:
        if not nombre:
            lineas.append(f"{S}│  │                                       │  │{X}")
            continue
        if etiqueta == "OK":
            icono, orden = f"{G}✔{X}", f"{G}[OK]        {X}"
        elif etiqueta == "ERR":
            icono, orden = f"{R}✖{X}", f"{R}[ERROR]     {X}"
        else:
            icono, orden = f"{Y}▸{X}", f"{Y}[INSTALANDO]{X}"
        lineas.append(marco(f"{icono} {W}{nombre[:21].ljust(21)} {orden}", "  │  "))
    lineas += [
        f"{S}│  └───────────────────────────────────────┘  │{X}",
        f"{S}└{'─' * (ANCHO - 2)}┘{X}",
    ]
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
            ok = not falta(importacion)
            if ok:
                historial.append((pip_nombre, "OK"))
            else:
                faltantes.append((pip_nombre, importacion))
            pintar(hud_dependencias(
                indice, total, indice - len(faltantes), len(faltantes), pct,
                f"({indice}/{total})", f"🔍 Validando {pip_nombre}...", historial,
            ))
            time.sleep(0.04)

        if not faltantes:
            historial = historial[-4:]
            final = "✔ Todos los paquetes están instalados."
            pintar(hud_dependencias(2, total, total, 0, 100, "(LISTO)",
                                    f"{G}{final[:37]}", historial))
        else:
            for segundos in (2, 1):
                pintar(hud_dependencias(segundos, total, total - len(faltantes), len(faltantes), 0,
                                        f"(0/{len(faltantes)})",
                                        f"{Y}⚡ Auto-instalando en {segundos}s...", historial))
                time.sleep(0.8)

            instalados = 0
            for indice, (pip_nombre, _) in enumerate(faltantes, 1):
                proceso = subprocess.Popen(
                    [sys.executable, "-m", "pip", "install", "--no-input", "-q", pip_nombre],
                    stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
                )
                pct = (indice - 1) * 100 // len(faltantes)
                frame = 0
                while proceso.poll() is None:
                    pintar(hud_dependencias(
                        frame, total, (total - len(faltantes)) + instalados,
                        len(faltantes) - instalados, pct, f"({indice}/{len(faltantes)})",
                        f"{C}{GIRO[frame % 10]} {W}Instalando {pip_nombre}...",
                        historial + [(pip_nombre, "RUN")],
                    ))
                    frame += 1
                    time.sleep(0.16)
                if proceso.returncode == 0:
                    historial.append((pip_nombre, "OK"))
                    instalados += 1
                else:
                    historial.append((pip_nombre, "ERR"))

            pintar(hud_dependencias(
                2, total, (total - len(faltantes)) + instalados,
                len(faltantes) - instalados, 100, f"({len(faltantes)}/{len(faltantes)})",
                f"✔ Proceso finalizado.", historial,
            ))
    finally:
        sys.stdout.write("\033[?25h")

    if not automatico:
        input(f"\n {C}✔ {W}Presiona Enter para volver al menú...{X}")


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
    shutil.copyfile(Path(__file__).resolve(), destino / "graf.py")
    (destino / "graf.cmd").write_text(f'@echo off\r\npython "{destino}\\graf.py" %*\r\n', encoding="utf-8")

    usuario = subprocess.run(["reg", "query", "HKCU\\Environment", "/v", "Path"],
                             capture_output=True, text=True).stdout
    ruta_usuario = ""
    for linea in usuario.splitlines():
        if "Path" in linea:
            ruta_usuario = linea.split("REG_", 1)[1].split(None, 1)[1].strip()
    if str(destino) not in ruta_usuario:
        nuevo = ";".join(filter(None, (ruta_usuario, str(destino))))
        subprocess.run(["reg", "add", "HKCU\\Environment", "/v", "Path", "/t", "REG_EXPAND_SZ",
                        "/d", nuevo, "/f"], capture_output=True)

    arranque = Path(os.environ["APPDATA"]) / "GraffAutoRun.cmd"
    arranque.touch(exist_ok=True)
    if "GRAF\\graf.py" not in arranque.read_text(encoding="utf-8", errors="replace"):
        with arranque.open("a", encoding="utf-8") as manejador:
            manejador.write("\r\n".join(ALIAS["Windows"]) + "\r\n")
    subprocess.run(["reg", "add", "HKCU\\Software\\Microsoft\\Command Processor", "/v", "AutoRun",
                    "/t", "REG_SZ", "/d", str(arranque), "/f"], capture_output=True)
    return 0


def instalar_termux() -> int:
    hogar = Path(os.environ["HOME"])
    destino = hogar / ".graf"
    destino.mkdir(parents=True, exist_ok=True)
    if Path(__file__).resolve() != (destino / "graf.py").resolve():
        shutil.copyfile(Path(__file__).resolve(), destino / "graf.py")
    (destino / "env").write_text(f"GRAF_RAIZ={RAIZ}\n", encoding="utf-8")

    lanzador = Path(os.environ["PREFIX"]) / "bin" / "graf"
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
        print("\n⚠ Faltaron carpetas. Revisa permisos.\n")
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
        if "--verificar" in sys.argv or "--deps-auto" in sys.argv:
            dependencias(automatico=True)
            return 0
        if "--deps" in sys.argv:
            dependencias()
            return 0
        menu()
        return 0
    except KeyboardInterrupt:
        os.system("clear")
        return 130


if __name__ == "__main__":
    sys.exit(principal())
