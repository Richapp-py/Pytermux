"""Gestor de scripts Python para PC y Termux.

Uso: graf            (abre el menú)
     graf --instalar (repara carpetas, alias y lanzador)
     graf --verificar (audita e instala dependencias)
     graf --deps-auto (igual, sin pausas, para el instalador)
"""

from __future__ import annotations

import importlib.util
import os
import re
import select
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

ANCHO = 45
DENTRO = ANCHO - 2
LED = f"{B}{R}● {W}● {R}●{X}"
GIRO = "⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏"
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
    ),
    "Windows": (
        "@doskey graf=python \"%LOCALAPPDATA%\\GRAF\\graf.py\" $*",
        "@doskey algraf=python \"%LOCALAPPDATA%\\GRAF\\graf.py\" --verificar",
    ),
}


def visible(texto: str) -> int:
    return len(ANSI.sub("", texto))


def marco(interior: str = "", sangria: int = 0) -> str:
    relleno = max(0, DENTRO - sangria - visible(interior))
    return f"{S}│{X}{' ' * sangria}{interior}{' ' * relleno}{S}│{X}"


def barra(pct: int, ancho: int = 20) -> str:
    llenos = min(ancho, max(0, pct * ancho // 100))
    return f"{C}[{G}{'█' * llenos}{S}{'░' * (ancho - llenos)}{C}]{X}"


def pintar(marco_led: str = LED) -> None:
    sys.stdout.write("\033[H" + marco_led + "\n")
    sys.stdout.flush()


def cabecera() -> list[str]:
    return [f"{S}┌─[{LED}{S}]──[ {B}{C}⎚-⎚ Graff {S}// {W}SYSTEM CORE{S} ]─┐{X}", marco()]


def leer(render) -> str:
    os.system("clear")
    sys.stdout.write("\033[?25l")
    buffer = ""
    frame = 0
    try:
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


def contar(ruta: Path) -> str:
    if not ruta.exists():
        return f"{S}no existe{X}"
    total = sum(1 for f in ruta.iterdir() if f.suffix.lower() == ".py")
    return f"{G}{total:02d} scripts{X}"


def menu(aviso: str = "") -> None:
    while True:
        def render(frame: int, buffer: str) -> None:
            lineas = cabecera()
            lineas += [
                marco(),
                marco(f"{B}{C}▪  {W}P A N E L   {C}D E   {W}C O N T R O L  {C}▪{X}", 1),
                marco(f"{Y}GESTOR DE SCRIPTS PYTHON{X}", 6),
                marco(),
                f"{S}├─ {B}{Y}DIRECTORIOS DISPONIBLES{S} ─────────────────┤{X}",
                marco(),
                marco(f"{C}[{W}01{C}]{X} {W}Pytermux        {contar(CARPETAS['1'][1])}{X}", 1),
                marco(f"{C}[{W}02{C}]{X} {W}Files py         {contar(CARPETAS['2'][1])}{X}", 1),
                marco(),
                f"{S}├─ {B}{Y}SISTEMA Y HERRAMIENTAS{S} ──────────────────┤{X}",
                marco(),
                marco(f"{C}[{W}09{C}]{X} {W}Instalar dependencias{X}", 1),
                marco(f"{R}[{W}00{R}]{X} {S}Salir a terminal{X}", 1),
                marco(),
                f"{S}└{'─' * DENTRO}┘{X}",
                f" {C}❯ {W}Selecciona una opción {C}[{W}0-2 / 9{C}]{W}: {B}{C}{buffer}{W}█{X}" + " " * (8 - len(buffer)),
            ]
            if aviso:
                lineas.append(f" {R}{aviso}{X}" + " " * max(0, 44 - len(aviso)))
            pintar()
            sys.stdout.write("\n".join(lineas[1:]) + "\n")
            sys.stdout.flush()

        opcion = leer(render)
        aviso = ""
        if opcion in ("0", "00"):
            os.system("clear")
            return
        if opcion in ("1", "2", "3", "4", "5"):
            devuelto = listar(*CARPETAS[opcion])
            if devuelto:
                aviso = devuelto
        elif opcion in ("9", "09"):
            dependencias()
        else:
            aviso = "OPCIÓN INVÁLIDA"


def listar(titulo: str, ruta: Path) -> str:
    aviso = ""
    while True:
        ruta.mkdir(parents=True, exist_ok=True)
        archivos = sorted(
            (f for f in ruta.iterdir() if f.suffix.lower() == ".py" and f.is_file()),
            key=lambda f: f.name.lower(),
        )

        def render(frame: int, buffer: str) -> None:
            lineas = cabecera()
            lineas[1] = marco(f"{Y}{titulo.upper():^{DENTRO}}{X}")
            lineas += [marco(), f"{S}├─ {B}{Y}SCRIPTS ENCONTRADOS{S} ─────────────────────┤{X}", marco()]
            if archivos:
                for numero, archivo in enumerate(archivos, 1):
                    nombre = archivo.name if len(archivo.name) <= 28 else archivo.name[:25] + "..."
                    lineas.append(marco(f"{C}[{W}{numero:02d}{C}]{X} {W}{nombre}{X}", 1))
            else:
                lineas.append(marco(f"{Y}No hay archivos .py aquí{X}", 1))
            lineas += [
                marco(),
                f"{S}├─ {B}{Y}NAVEGACIÓN{S} ──────────────────────────────┤{X}",
                marco(),
                marco(f"{R}[{W}00{R}]{X} {W}Volver atrás  {C}[{W}R{C}]{X} {W}Recargar{X}", 1),
                marco(),
                f"{S}└{'─' * DENTRO}┘{X}",
                f" {C}❯ {W}Número de script {C}[{W}0-{len(archivos)}{C}]{W}: {B}{C}{buffer}{W}█{X}" + " " * (18 - len(str(len(archivos))) - len(buffer)),
            ]
            if aviso:
                lineas.append(f" {R}{aviso}{X}" + " " * max(0, 44 - len(aviso)))
            sys.stdout.write("\033[H" + "\n".join(lineas) + "\n")
            sys.stdout.flush()

        eleccion = leer(render)
        aviso = ""
        if eleccion in ("0", "00"):
            return ""
        if eleccion == "r":
            continue
        if eleccion.isdigit() and 1 <= int(eleccion) <= len(archivos):
            ejecutar(archivos[int(eleccion) - 1])
        else:
            aviso = "SELECCIÓN INVÁLIDA"


def ejecutar(script: Path) -> None:
    os.system("clear")
    print(f"{S}┌─[{LED}{S}]──[ {B}{C}⎚-⎚ Graff {S}// {W}SYSTEM CORE{S} ]─┐{X}")
    print(marco(f"{B}{C}▶ EJECUTANDO:{X} {W}{script.name[:26]}{X}", 1))
    print(f"{S}└{'─' * DENTRO}┘{X}\n")
    try:
        subprocess.run([sys.executable, str(script)], cwd=str(script.parent))
    except KeyboardInterrupt:
        print(f"\n{Y}Ejecución detenida.{X}")
    print(f"\n{S}{'─' * ANCHO}{X}")
    input(f"{C}✔ Finalizado. {W}Enter para volver...{X}")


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
    lineas = cabecera()
    lineas[1] = marco(f"{Y}DEPENDENCIAS DE PYTHON{X}", 4)
    lineas += [
        marco(),
        f"{S}├─ {B}{Y}AUDITORÍA DE PAQUETES{S} ───────────────────┤{X}",
        marco(),
        marco(f"Total: {C}{total:02d}{X}  {S}│{X} {W}Listos: {G}{listos:02d}{X}  {S}│{X} {W}Faltan: {R}{faltan:02d}{X}", 1),
        marco(),
        f"{S}├─ {B}{Y}PROGRESO{S} ────────────────────────────────┤{X}",
        marco(),
        marco(f"{barra(pct)} {B}{W}{pct:3d}% {S}{conteo}{X}", 1),
        marco(f"{W}{mensaje[:33]}{X}", 1),
        marco(),
        f"{S}├─ {B}{Y}ÚLTIMOS PROCESADOS{S} ──────────────────────┤{X}",
    ]
    for nombre, etiqueta in (historial[-4:] + [("", "")] * 4)[:4]:
        if not nombre:
            lineas.append(marco())
            continue
        if etiqueta == "OK":
            icono, orden = f"{G}✔{X}", f"{G}[OK]{X}"
        elif etiqueta == "ERR":
            icono, orden = f"{R}✖{X}", f"{R}[ERROR]{X}"
        else:
            icono, orden = f"{Y}▸{X}", f"{Y}[INSTALANDO]{X}"
        lineas.append(marco(f"{icono} {W}{nombre[:20]}{X} {orden}", 1))
    lineas += [marco(), f"{S}└{'─' * DENTRO}┘{X}"]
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
            sys.stdout.write("\033[H" + "\n".join(hud(
                indice, total, indice - len(faltantes), len(faltantes), pct,
                f"({indice}/{total})", f"Validando {pip_nombre}...", historial)) + "\n")
            sys.stdout.flush()
            time.sleep(0.04)

        if not faltantes:
            sys.stdout.write("\033[H" + "\n".join(hud(
                2, total, total, 0, 100, "(LISTO)", "Todo está instalado.", historial)) + "\n")
        else:
            for segundos in (2, 1):
                sys.stdout.write("\033[H" + "\n".join(hud(
                    segundos, total, total - len(faltantes), len(faltantes), 0,
                    f"(0/{len(faltantes)})", f"Auto-instalando en {segundos}s...", historial)) + "\n")
                sys.stdout.flush()
                time.sleep(0.8)

            instalados = 0
            for indice, (pip_nombre, _) in enumerate(faltantes, 1):
                proceso = subprocess.Popen(
                    [sys.executable, "-m", "pip", "install", "--no-input", "-q", pip_nombre],
                    stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
                )
                frame = 0
                while proceso.poll() is None:
                    sys.stdout.write("\033[H" + "\n".join(hud(
                        frame, total, (total - len(faltantes)) + instalados,
                        len(faltantes) - instalados, (indice - 1) * 100 // len(faltantes),
                        f"({indice}/{len(faltantes)})", f"{GIRO[frame % 10]} {pip_nombre}",
                        historial + [(pip_nombre, "RUN")])) + "\n")
                    sys.stdout.flush()
                    frame += 1
                    time.sleep(0.16)
                historial.append((pip_nombre, "OK" if proceso.returncode == 0 else "ERR"))
                instalados += 1 if proceso.returncode == 0 else 0

            sys.stdout.write("\033[H" + "\n".join(hud(
                2, total, (total - len(faltantes)) + instalados,
                len(faltantes) - instalados, 100, "(FIN)", "Proceso finalizado.", historial)) + "\n")
            sys.stdout.flush()
    finally:
        sys.stdout.write("\033[?25h")

    if not automatico:
        input(f"\n {C}✔ {W}Enter para volver...{X}")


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
        import shutil
        shutil.copyfile(Path(__file__).resolve(), destino / "graf.py")
    (destino / "graf.cmd").write_text(f'@echo off\r\npython "{destino}\\graf.py" %*\r\n', encoding="utf-8")
    return 0


def instalar_termux() -> int:
    import shutil
    import stat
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