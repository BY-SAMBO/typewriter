![Typewriter: the only light on is the one over your next word](docs/hero.jpg)

<p align="center">
  <a href="https://github.com/BY-SAMBO/typewriter/releases/latest/download/Typewriter-Mac.dmg"><b>Download for Mac</b></a>
  &nbsp;&nbsp;·&nbsp;&nbsp;
  <a href="https://github.com/BY-SAMBO/typewriter/releases/latest/download/Typewriter-Windows-Setup.exe"><b>Download for Windows</b></a>
</p>

<p align="center">Free and open source · No account · Works offline · <a href="#español">Español</a></p>

---

## A lamp, a sheet, and the next line

A small lamp rides the rail and lights the words as you type them. The keys strike, the bell rings near the margin, and Enter sends the carriage home.

![The lamp follows every letter, then returns with the carriage](docs/typing.webp)

## Leave your mistakes in

Turn on **Realism** and ⌫ no longer erases: it types an X over the letter. The margin locks. After 28 lines the sheet comes out and a clean one rolls in. In **Free mode** it erases and wraps like any editor.

![A crossed-out word in Realism](docs/realism.jpg)

## Write after dark

Night turns off the room. Click the candles to light them, and each one lets you see a little more of the page.

![Writing at night by candlelight](docs/night.jpg)

## Then sit back and read

Your sheets go into a ring binder, two at a time. Turn them with ← → and zoom in with a pinch, Ctrl + wheel or the + and − buttons.

![Two sheets in the ring binder](docs/read.jpg)

## Everything in its folder

The library is a filing drawer. Pull out a folder to open, read, rename or delete what is inside.

![The library, with one folder pulled out](docs/library.jpg)

**When it is done**, export to PDF with the cross-outs included, or to clean text.

---

## Install

| | |
|---|---|
| **Mac** (macOS 12 or later, Apple Silicon and Intel) | [Typewriter-Mac.dmg](https://github.com/BY-SAMBO/typewriter/releases/latest/download/Typewriter-Mac.dmg) |
| **Windows** (10 or 11, 64-bit) | [Typewriter-Windows-Setup.exe](https://github.com/BY-SAMBO/typewriter/releases/latest/download/Typewriter-Windows-Setup.exe) |

The app is free and is not signed with a paid developer certificate, so your computer will warn you the first time.

- **Mac:** open the .dmg and drag Typewriter to Applications. Open it once and close the warning. Then go to **System Settings → Privacy & Security**, scroll down, click **Open Anyway** and enter your password. On macOS 12 it is in **System Preferences → Security & Privacy**.
- **Windows:** run the installer. If you see "Windows protected your PC", click **More info → Run anyway**.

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

![Typewriter: la única luz encendida es la que alumbra tu próxima palabra](docs/hero-es.jpg)

<p align="center">
  <a href="https://github.com/BY-SAMBO/typewriter/releases/latest/download/Typewriter-Mac.dmg"><b>Descargar para Mac</b></a>
  &nbsp;&nbsp;·&nbsp;&nbsp;
  <a href="https://github.com/BY-SAMBO/typewriter/releases/latest/download/Typewriter-Windows-Setup.exe"><b>Descargar para Windows</b></a>
</p>

<p align="center">Gratis y de código abierto · Sin cuenta · Funciona sin internet</p>

**Una lámpara, una hoja y la próxima línea.** Una lamparita viaja por el riel y alumbra las palabras mientras las escribes. Las teclas golpean, la campanita suena cerca del margen y Enter devuelve el carro.

**Deja tus errores a la vista.** Con *Realismo*, ⌫ no borra: escribe una X encima. El margen se traba y, a las 28 líneas, sale la hoja y entra una limpia. En *modo libre* borra y pasa de línea como cualquier editor.

**Escribe de noche.** *Noche* apaga el cuarto. Haz clic en las velas para encenderlas: cada una deja ver un poco más de la página.

**Después, siéntate a leer.** Tus hojas van a una carpeta de anillos, de dos en dos. Se pasan con ← → y se acercan con un pellizco, Ctrl + rueda o los botones + y −.

**Todo en su carpeta.** La biblioteca es un archivador: saca una carpeta para abrir, leer, renombrar o borrar lo que hay adentro.

**Cuando termines**, exporta a PDF con los tachones incluidos, o a texto limpio.

## Instalar

| | |
|---|---|
| **Mac** (macOS 12 o posterior, Apple Silicon e Intel) | [Typewriter-Mac.dmg](https://github.com/BY-SAMBO/typewriter/releases/latest/download/Typewriter-Mac.dmg) |
| **Windows** (10 u 11, 64 bits) | [Typewriter-Windows-Setup.exe](https://github.com/BY-SAMBO/typewriter/releases/latest/download/Typewriter-Windows-Setup.exe) |

La app es gratis y no está firmada con un certificado de desarrollador de pago, así que tu computadora te mostrará un aviso la primera vez.

- **Mac:** abre el .dmg y arrastra Typewriter a Aplicaciones. Ábrela una vez y cierra el aviso. Después ve a **Ajustes del Sistema → Privacidad y seguridad**, baja, haz clic en **Abrir igualmente** y escribe tu contraseña. En macOS 12 está en **Preferencias del Sistema → Seguridad y privacidad**.
- **Windows:** abre el instalador. Si aparece "Windows protegió su PC", haz clic en **Más información → Ejecutar de todas formas**.

La app está en español e inglés: toma el idioma del sistema y se cambia en el menú, donde también hay una guía corta. Los atajos son los de la tabla de arriba, con Ctrl en vez de ⌘ en Windows.

**Lo que escribes es tuyo:** no hay cuentas ni rastreo, y la app funciona sin internet. Los documentos se guardan dentro de la app, en tu computadora, así que exporta lo que quieras respaldar.

El código tiene [licencia MIT](LICENSE): puedes usarlo, modificarlo y compartirlo.
