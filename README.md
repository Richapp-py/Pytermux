# 🚀 TERMUX // SYSTEM CORE — Panel de Control 

Instalador automático de un entorno Python para Termux en Android.
Crea un panel (`graf`) para lanzar tus scripts sin escribir rutas.

## 🧭 Guía para nuevos

1. Instala **Termux desde F-Droid** (versión *sugerido*, sin betas):
   <https://f-droid.org/packages/com.termux/>
2. Abre Termux y pega esta línea:

```bash
curl -fsSL https://raw.githubusercontent.com/Richapp-py/Pytermux/main/instalar.sh | GRAF_REPO=https://raw.githubusercontent.com/Richapp-py/Pytermux/main bash
```

3. Autoriza el permiso de archivos cuando lo pida.
4. Al terminar escribe:

```bash
source ~/.bashrc
graf
```

Guía con imágenes: <https://richapp-py.github.io/Pytermux/instalar.html>

## 📁 Carpetas creadas

En `/storage/emulated/0`:

`Hits` · `Combo` · `Proxies` · `Pytermux` · `Files py`

El panel solo muestra `Pytermux` y `Files py`. Las otras tres quedan para tus archivos.

## 🛠 Mantenimiento

Actualizar, borrar o reparar Termux:

```bash
bash /sdcard/Download/Pytermux/mantenimiento.sh
```

Opciones: `A` ver en F-Droid, `I` instalar la estable, `B` borrar, `N` reparar enlaces, `0` salir.

## 🔁 Reparar dependencias

```bash
algraf
```

O desde el panel: opción `09` (verifica lo que falta y lo instala).

## ❓ Problemas

- **Play Store no sirve**: su versión es vieja.
- **`curl: command not found`**: ejecuta `pkg install curl -y`.
- **`command not found` al pegar**: copia la línea completa, no la escribas a mano.
- **No pide permiso**: ejecuta `termux-setup-storage` y pulsa Permitir.
