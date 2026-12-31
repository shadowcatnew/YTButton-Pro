<div align="center">

<img src="docs/YTButtonPro.png" width="100" alt="YTButton Pro">

# YTButton Pro

**Descarga audio, vídeo y subtítulos desde YouTube en Windows.**

[![Descargar para Windows x64](https://img.shields.io/badge/Descargar_para_Windows-x64-7c3aed?style=for-the-badge)](https://github.com/shadowcatnew/YTButton-Pro/releases/latest/download/YTButton-Pro-Setup.exe)
[![Última versión](https://img.shields.io/github/v/release/shadowcatnew/YTButton-Pro?label=Versi%C3%B3n&style=for-the-badge&color=087f85)](https://github.com/shadowcatnew/YTButton-Pro/releases/latest)
[![Estrellas](https://img.shields.io/github/stars/shadowcatnew/YTButton-Pro?style=for-the-badge&color=f5ba37)](https://github.com/shadowcatnew/YTButton-Pro/stargazers)

[Guía completa](LEEME.md) · [Novedades y sumas SHA-256](https://github.com/shadowcatnew/YTButton-Pro/releases) · [Informar de un problema](https://github.com/shadowcatnew/YTButton-Pro/issues)

</div>

![Ejemplo de recorte desde 00:12 hasta 00:48 y botones de subtítulos, audio y vídeo](docs/portada.svg)

## ¿Qué quieres guardar?

| Botón | Opciones |
| --- | --- |
| 🟣 **AUDIO** | Elige MP3, M4A, FLAC, Opus o el audio original. Ajusta la tasa de bits y guarda solo el fragmento que quieras. |
| 🔵 **VIDEO** | Selecciona la resolución y el formato. Para recortar, marca el inicio y el final mientras ves el vídeo. |
| 🟡 **SUBTÍTULOS** | Elige el idioma y la pista manual o automática disponible. Exporta en SRT, VTT o TXT, con o sin marcas de tiempo. |

Cada botón recuerda su propia carpeta de descarga. Puedes cambiarla desde el engranaje de su panel.

## Instalación en Windows 10 y 11

**Si vienes de la versión 9**, ejecuta el nuevo instalador una vez. Conserva tus preferencias, navegador y sesión en este equipo. Desactiva los scripts anteriores en Tampermonkey antes de instalar el complemento de YTButton Pro.

1. **[Descarga el instalador de 64 bits](https://github.com/shadowcatnew/YTButton-Pro/releases/latest/download/YTButton-Pro-Setup.exe)** y elige Opera, Opera GX, Chrome, Edge o Firefox.
2. **Instala Tampermonkey** desde la tienda que abre el asistente. Activa los permisos que indique la guía.
3. **Instala los tres botones juntos** con el script de YTButtonPro. Confirma la instalación en Tampermonkey y recarga YouTube.

> Si ya usas el script combinado, deja desactivados los tres scripts individuales para evitar duplicados.

## Preguntas frecuentes

<details>
<summary><strong>¿Tengo que abrir el servidor cada vez?</strong></summary>

Se inicia al entrar en Windows. En el Administrador de tareas aparece como **YTButton Pro**. Con el servidor activo puedes [abrir la guía local](http://127.0.0.1:9876/instalar).

</details>

<details>
<summary><strong>¿Para qué sirve conectar la sesión de YouTube?</strong></summary>

Algunos vídeos requieren iniciar sesión. Usa esta opción si YouTube pide autenticación. La disponibilidad de las pistas y las traducciones depende de cada vídeo.

</details>

<details>
<summary><strong>¿Cómo se actualiza?</strong></summary>

Cada día el servidor comprueba las versiones de YTButton Pro, yt-dlp, FFmpeg, FFprobe, Node.js y Deno. Verifica los archivos y espera a que terminen las descargas antes de aplicar cambios. Si el servidor no arranca, recupera la versión anterior.

Tampermonkey comprueba las actualizaciones de los botones en GitHub. Recarga YouTube para ver los cambios.

</details>

---

[Compilación y publicación](LEEME.md) · [Pruebas en GitHub Actions](https://github.com/shadowcatnew/YTButton-Pro/actions/workflows/build.yml) · [Licencia](LicenciaLite.html)
