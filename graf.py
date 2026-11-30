"""Gestor de scripts Python para PC y Termux.

Uso: graf            (abre el menú)
     graf --instalar (repara carpetas, alias y lanzador)
     graf --deps     (instala dependencias de Python)
"""

from __future__ import annotations

import os
import re
import shutil
import stat
import subprocess
import sys
from pathlib import Path

C = "\033[96m"
Y = "\033[93m"
W = "\033[97m"
G = "\033[90m"
R = "\033[91m"
B = "\033[1m"
P = "\033[5m"
X = "\033[0m"
ANCHO = 56
ANSI = re.compile(r"\x1b\[[0-9;]*m")

DEPENDENCIAS = [
    "colorama", "termcolor", "requests", "cloudscraper", "beautifulsoup4",
    "pysocks", "tqdm", "rich", "tabulate", "emoji", "unidecode", "faker",
    "progressbar2", "pyfiglet", "names", "pyshorteners", "telethon", "ping3",
    "twocaptcha", "user_agent", "fake_useragent", "useragents", "setuptools",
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
        'alias algraf=\'python "$HOME/.graf/graf.py" --deps\'',
    ),
    "Windows": (
        "@doskey graf=python \"%LOCALAPPDATA%\\GRAF\\graf.py\" $*",
        "@doskey algraf=python \"%LOCALAPPDATA%\\GRAF\\graf.py\" --deps",
    ),
}


def visible(texto: str) -> int:
    return len(ANSI.sub("", texto))


def linea(interior: str = "") -> str:
    return f"{G}│{X}{interior}{' ' * (ANCHO - 2 - visible(interior))}{G}│{X}"


def fila(interior: str) -> str:
    return f"{G}│{X}  {interior}{' ' * (ANCHO - 6 - visible(interior))}  {G}│{X}"


def caja(titulo: str, filas: list[str]) -> None:
    print(f"{G}│  ┌─ {B}{Y}{titulo}{X} {G}{'─' * (ANCHO - 11 - len(titulo))}┐  │{X}")
    for contenido in filas:
        print(f"{G}│  │{X}  {contenido}{' ' * (ANCHO - 10 - visible(contenido))}│  │{X}")
    print(f"{G}│  └{'─' * (ANCHO - 8)}┘  │{X}")
    print(linea())


def limpiar() -> None:
    os.system("cls" if os.name == "nt" else "clear")


def banner(subtitulo: str = "GESTOR DE SCRIPTS PYTHON") -> None:
    limpiar()
    print(f"{G}┌─[{P}{R}● {W}● {R}●{X}{G}]────────[{B}{C}⎚-⎚ Graff {G}// {W}SYSTEM CORE{X}{G}]─┐{'─' * (ANCHO - 45)}{X}")
    print(linea())
    print(linea(f"{B}{C}▪  {W}P A N E L   {C}D E   {W}C O N T R O L  {C}▪{X}".center(ANCHO - 2)))
    print(linea(f"{Y}{subtitulo.center(ANCHO - 2)}{X}"))
    print(linea())


def pedir(etiqueta: str, limite: str) -> str:
    return input(f" {C}❯ {W}{etiqueta} {C}[{W}{limite}{C}]{W}: {X}").strip().lower()


def pausar(mensaje: str = f"{C}Presiona Enter para volver...{X}") -> None:
    input(f"\n {mensaje}")


def configurar_salida() -> None:
    for flujo in (sys.stdout, sys.stderr):
        try:
            flujo.reconfigure(encoding="utf-8")
        except AttributeError:
            pass
    if os.name == "nt":
        os.system("")


def menu_principal() -> None:
    while True:
        banner()
        caja("DIRECTORIOS DISPONIBLES", [
            f"{C}[{Y}01{C}]{X}  {W}Pytermux{X}   {G}scripts para Termux{X}",
            f"{C}[{Y}02{C}]{X}  {W}Files py{X}    {G}scripts de archivos{X}",
        ])
        caja("SISTEMA", [
            f"{C}[{Y}09{C}]{X}  {W}Instalar dependencias{X}",
            f"{R}[{Y}00{R}]{X}  {G}Salir a terminal{X}",
        ])
        print(linea(f"  {G}Raíz: {RAIZ}{X}"))

        opcion = pedir("Selecciona una opción", "0-5 / 9")
        if opcion in ("0", "00"):
            limpiar()
            return
        if opcion in ("9", "09"):
            instalar_dependencias()
        elif opcion.lstrip("0") in CARPETAS:
            listar_scripts(*CARPETAS[opcion.lstrip("0")])
        else:
            pausar(f"{R}✖ Opción inválida. Presiona Enter...{X}")


def listar_scripts(titulo: str, ruta: Path) -> None:
    while True:
        banner(titulo.upper())
        try:
            ruta.mkdir(parents=True, exist_ok=True)
            archivos = sorted(
                (f for f in ruta.iterdir() if f.suffix.lower() == ".py" and f.is_file()),
                key=lambda f: f.name.lower(),
            )
        except OSError as error:
            print(fila(f"{R}✖ No se puede leer: {error}{X}"))
            print(fila(f"{G}{ruta}{X}"))
            pausar()
            return

        if not archivos:
            caja("SCRIPTS ENCONTRADOS", [f"{G}⚠ No hay archivos .py aquí.{X}"])
            print(fila(f"{G}{ruta}{X}"))
            pausar()
            return

        caja("SCRIPTS ENCONTRADOS", [
            f"{C}[{Y}{n:02d}{C}]{X}  {W}{f.name if len(f.name) <= 28 else f.name[:25] + '...'}{X}"
            for n, f in enumerate(archivos, 1)
        ])
        caja("NAVEGACIÓN", [f"{R}[{Y}00{R}]{X}  {W}Volver atrás  {C}[{Y}R{C}]{X}  {W}Recargar{X}"])
        print(fila(f"{G}{ruta}{X}"))

        eleccion = pedir("Número de script", f"0-{len(archivos)}")
        if eleccion in ("0", "00"):
            return
        if eleccion == "r":
            continue
        if eleccion.isdigit() and 1 <= int(eleccion) <= len(archivos):
            ejecutar_script(archivos[int(eleccion) - 1])
        else:
            pausar(f"{R}✖ Selección inválida. Presiona Enter...{X}")


def ejecutar_script(script: Path) -> None:
    limpiar()
    print(f"{G}┌{'─' * (ANCHO - 2)}┐{X}")
    print(f"{G}│{X} {B}{C}▶ EJECUTANDO:{X} {W}{script.name[:31]}{' ' * (ANCHO - 17 - len(script.name[:31]))}{G}│{X}")
    if not ES_FUENTE:
        print(f"{G}│{X} {G}Modo empaquetado: el script usa su propio Python{X}{G}│{X}")
    print(f"{G}└{'─' * (ANCHO - 2)}┘{X}\n")

    comando = [sys.executable if ES_FUENTE else "python", str(script)]
    try:
        subprocess.run(comando, cwd=str(script.parent))
    except FileNotFoundError:
        print(f"{R}✖ No se encontró Python en el PATH.{X}")
    except KeyboardInterrupt:
        print(f"\n{R}⚠ Ejecución detenida por el usuario.{X}")
    print(f"\n{G}{'─' * ANCHO}{X}")
    pausar(f"{C}✔ Finalizado. {W}Presiona Enter para volver...{X}")


def instalar_dependencias() -> None:
    banner("DEPENDENCIAS DE PYTHON")
    print(fila(f"{W}{len(DEPENDENCIAS)} paquetes por instalar{X}"))
    print(fila(f"{G}Requiere conexión y puede tardar.{X}"))
    if pedir("¿Continuar?", "s/N") not in ("s", "si", "sí"):
        return

    fallos = []
    for paquete in DEPENDENCIAS:
        resultado = subprocess.run(
            [sys.executable, "-m", "pip", "install", "-q", "--upgrade", paquete],
            capture_output=True, text=True,
        )
        marca = f"{C}✓{X}" if resultado.returncode == 0 else f"{R}✖{X}"
        print(fila(f"{marca} {paquete}"))
        if resultado.returncode != 0:
            fallos.append(paquete)
    print(linea())
    print(fila(f"{C if not fallos else R}{len(DEPENDENCIAS) - len(fallos)}/{len(DEPENDENCIAS)} instalados{X}"))
    pausar()


def crear_carpetas() -> list[Path]:
    creadas = []
    for _, ruta in CARPETAS.values():
        try:
            ruta.mkdir(parents=True, exist_ok=True)
            creadas.append(ruta)
        except OSError as error:
            print(f"  ✖ {ruta}: {error}")
    print(f"✔ Raíz: {RAIZ}")
    for ruta in creadas:
        print(f"  • {ruta}")
    return creadas


def instalar_windows() -> int:
    destino = Path(os.environ["LOCALAPPDATA"]) / "GRAF"
    destino.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(Path(__file__).resolve(), destino / "graf.py")

    lanzador = destino / "graf.cmd"
    lanzador.write_text(
        f'@echo off\r\npython "{destino / "graf.py"}" %*\r\n',
        encoding="utf-8",
    )

    usuario = subprocess.run(["reg", "query", "HKCU\\Environment", "/v", "Path"],
                             capture_output=True, text=True).stdout
    ruta_usuario = ""
    for linea_reg in usuario.splitlines():
        if "Path" in linea_reg:
            ruta_usuario = linea_reg.split("REG_", 1)[1].split(None, 1)[1].strip()
    if str(destino) not in ruta_usuario:
        nuevo = ";".join(filter(None, (ruta_usuario, str(destino))))
        subprocess.run(["reg", "add", "HKCU\\Environment", "/v", "Path", "/t", "REG_EXPAND_SZ",
                        "/d", nuevo, "/f"], capture_output=True)
        print(f"✔ Añadido al PATH del usuario: {destino}")

    shells = subprocess.run(["reg", "query", "HKCU\\Software\\Microsoft\\Command Processor", "/v", "AutoRun"],
                            capture_output=True, text=True).stdout
    ruta_arranque = None
    for linea_reg in shells.splitlines():
        if "AutoRun" in linea_reg:
            ruta_arranque = linea_reg.split("REG_", 1)[1].split(None, 1)[1].strip()
    if not ruta_arranque:
        ruta_arranque = str(Path(os.environ["APPDATA"]) / "GraffAutoRun.cmd")
        subprocess.run(["reg", "add", "HKCU\\Software\\Microsoft\\Command Processor", "/v", "AutoRun",
                        "/t", "REG_SZ", "/d", ruta_arranque, "/f"], capture_output=True)
    arranque = Path(ruta_arranque)
    arranque.touch(exist_ok=True)
    texto = arranque.read_text(encoding="utf-8", errors="replace")
    if "GRAF\\graf.py" not in texto:
        with arranque.open("a", encoding="utf-8") as gestor:
            gestor.write("\r\n".join(ALIAS["Windows"]) + "\r\n")

    print(f"✔ Copiado a {destino}")
    print("✔ Alias 'graf' y 'algraf' registrados")
    print(f"✔ Archivo de arranque: {arranque}")
    print("\nAbre una consola NUEVA y escribe:  graf\n")
    return 0


def instalar_termux() -> int:
    hogar = Path(os.environ["HOME"])
    destino = hogar / ".graf"
    destino.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(Path(__file__).resolve(), destino / "graf.py")
    (destino / "env").write_text(f"GRAF_RAIZ={RAIZ}\n", encoding="utf-8")

    lanzador = Path(os.environ["PREFIX"]) / "bin" / "graf"
    lanzador.write_text('#!/data/data/com.termux/files/usr/bin/sh\nexec python "$HOME/.graf/graf.py" "$@"\n', encoding="utf-8")
    lanzador.chmod(lanzador.stat().st_mode | stat.S_IEXEC)

    configuracion = hogar / ".bashrc"
    configuracion.touch(exist_ok=True)
    actual = configuracion.read_text(encoding="utf-8", errors="replace")
    for bloque in ALIAS["Termux"]:
        if bloque.split("=")[0] not in actual:
            with configuracion.open("a", encoding="utf-8") as gestor:
                gestor.write(f"{bloque}\n")

    print("✔ Copiado a ~/.graf")
    print("✔ Alias 'graf' y 'algraf' listos")
    print("\nReinicia Termux o ejecuta:  source ~/.bashrc\n")
    return 0


def instalar() -> int:
    creadas = crear_carpetas()
    if len(creadas) != len(CARPETAS):
        print("\n⚠ Faltaron carpetas. Revisa permisos.\n")
        return 1
    return 0


def principal() -> int:
    configurar_salida()
    global RAIZ, CARPETAS
    archivo_entorno = Path(os.environ.get("HOME", "")).joinpath(".graf", "env")
    if ES_TERMUX and archivo_entorno.is_file() and not os.environ.get("GRAF_RAIZ"):
        for linea_env in archivo_entorno.read_text(encoding="utf-8").splitlines():
            if linea_env.startswith("GRAF_RAIZ="):
                RAIZ = Path(linea_env.split("=", 1)[1].strip())
                CARPETAS = {k: (v[0], RAIZ / v[1].name) for k, v in CARPETAS.items()}
    try:
        if "--instalar" in sys.argv:
            return instalar()
        if "--deps" in sys.argv:
            instalar_dependencias()
            return 0
        menu_principal()
        return 0
    except KeyboardInterrupt:
        limpiar()
        return 130


if __name__ == "__main__":
    sys.exit(principal())
