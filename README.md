# Typewriter

A quiet typewriter for Mac and Windows. The paper moves, the keys sound, and there is little else on the screen.

**[Español más abajo](#español)**

![Writing at night by candlelight](docs/night.png)

## Download

| | |
|---|---|
| **Mac** (macOS 12 or later, Apple Silicon and Intel) | [Typewriter-Mac.dmg](https://github.com/BY-SAMBO/typewriter/releases/latest/download/Typewriter-Mac.dmg) |
| **Windows** (10 or 11, 64-bit) | [Typewriter-Windows-Setup.exe](https://github.com/BY-SAMBO/typewriter/releases/latest/download/Typewriter-Windows-Setup.exe) |

The app is free and is not signed with a paid developer certificate, so your computer will warn you the first time.

- **Mac:** open the .dmg and drag Typewriter to Applications. Open it once and close the warning. Then go to **System Settings → Privacy & Security**, scroll down, click **Open Anyway** and enter your password. On macOS 12 it is in **System Preferences → Security & Privacy**.
- **Windows:** run the installer. If you see "Windows protected your PC", click **More info → Run anyway**.

## What it does

**Write.** The carriage stays still and the sheet slides under it. A bell rings near the margin.

- *Free mode* erases and wraps like any editor.
- *Realism* behaves like the real machine: ⌫ types an X over the letter, the margin locks, and a full 28-line sheet comes out so a new one can go in.
- *Night* turns off the lights. Click the candles to light them.

**Read.** Your sheets in a ring binder, two at a time. Turn them with ← →, and zoom with a pinch, Ctrl + wheel or the + and − buttons.

**Library.** A filing drawer with every document. Click a folder to pull it out.

**Export** to PDF, cross-outs included, or to clean text.

| | |
|---|---|
| ![A sheet in free mode](docs/write.png) | ![The ring binder](docs/read.png) |
| ![Zoomed in](docs/zoom.png) | ![The library](docs/library.png) |

The app is in English and Spanish. It follows your system language, and you can change it in the menu, where you will also find a short guide.

### Shortcuts

Use Ctrl instead of ⌘ on Windows. The Windows menu appears when you press Alt.

| | |
|---|---|
| ⌘1 · ⌘2 · ⌘3 | Write · Read · Library |
| ⌘N · ⌘S | New document · Export |
| ⌘+ · ⌘− · ⌘0 | Zoom while reading |
| ↑ ↓ or scroll | Roll the paper back to reread |
| ← | Move the carriage back (realism) |
| ⌘K | Sound on or off |

On Macs with a Force Touch trackpad, each key also gives a small tap. You can change its strength or turn it off.

## Your writing stays with you

There is no account and no tracking, and the app works offline. Documents are saved inside the app on your computer, so export anything you want to keep a copy of.

## Build it yourself

The app is one page, [`web/index.html`](web/index.html), inside a small native shell for each system.

```bash
./mac/build.sh --install      # Mac: needs Xcode
```

```bash
cd windows && npm ci && npm run dist      # Windows installer
```

`npm test` inside `windows` opens the app, types in it and checks every section.

## License

The code is under the [MIT License](LICENSE). The font and libraries below keep their own.

## Credits

[Courier Prime](https://github.com/quoteunquoteapps/CourierPrime) (SIL Open Font License) · [jsPDF](https://github.com/parallax/jsPDF) (MIT) · [Electron](https://www.electronjs.org) (MIT, Windows only). The trackpad taps were made possible by what [TPHaptics](https://github.com/jgm240/TPHaptics) and [nospeaker](https://github.com/os6/nospeaker) figured out.

---

# Español

Una máquina de escribir tranquila para Mac y Windows. El papel se mueve, las teclas suenan y casi no hay nada más en la pantalla.

## Descargar

| | |
|---|---|
| **Mac** (macOS 12 o posterior, Apple Silicon e Intel) | [Typewriter-Mac.dmg](https://github.com/BY-SAMBO/typewriter/releases/latest/download/Typewriter-Mac.dmg) |
| **Windows** (10 u 11, 64 bits) | [Typewriter-Windows-Setup.exe](https://github.com/BY-SAMBO/typewriter/releases/latest/download/Typewriter-Windows-Setup.exe) |

La app es gratis y no está firmada con un certificado de desarrollador de pago, así que tu computadora te mostrará un aviso la primera vez.

- **Mac:** abre el .dmg y arrastra Typewriter a Aplicaciones. Ábrela una vez y cierra el aviso. Después ve a **Ajustes del Sistema → Privacidad y seguridad**, baja, haz clic en **Abrir igualmente** y escribe tu contraseña. En macOS 12 está en **Preferencias del Sistema → Seguridad y privacidad**.
- **Windows:** abre el instalador. Si aparece "Windows protegió su PC", haz clic en **Más información → Ejecutar de todas formas**.

## Qué hace

**Escribir.** El carro se queda quieto y la hoja corre por debajo. Cerca del margen suena la campanita.

- El *modo libre* borra y pasa de línea como cualquier editor.
- *Realismo* funciona como la máquina de verdad: ⌫ escribe una X encima, el margen se traba y, al llenar 28 líneas, sale la hoja y entra una nueva.
- *Noche* apaga la luz. Haz clic en las velas para encenderlas.

**Leer.** Tus hojas en una carpeta de anillos, de dos en dos. Se pasan con ← → y se acercan con un pellizco, Ctrl + rueda o los botones + y −.

**Biblioteca.** Un archivador con todos tus documentos. Haz clic en una carpeta para sacarla.

**Exportar** a PDF, con tachones incluidos, o a texto limpio.

La app está en español e inglés: toma el idioma del sistema y se cambia en el menú, donde también hay una guía corta. Los atajos son los de la tabla de arriba, con Ctrl en vez de ⌘ en Windows.

**Lo que escribes es tuyo:** no hay cuentas ni rastreo, y la app funciona sin internet. Los documentos se guardan dentro de la app, en tu computadora, así que exporta lo que quieras respaldar.

El código tiene [licencia MIT](LICENSE): puedes usarlo, modificarlo y compartirlo.
