// Typewriter para Windows: envuelve web/index.html en una ventana de Electron.
const { app, BrowserWindow, Menu, dialog, ipcMain, clipboard, shell } = require('electron');
const path = require('path');
const fs = require('fs/promises');

let win;
let lang = 'en';
const tr = (es, en) => lang === 'es' ? es : en;

if (!app.requestSingleInstanceLock()) app.quit();
app.on('second-instance', () => { if (win) { if (win.isMinimized()) win.restore(); win.focus(); } });

function act(name) {
  if (win) win.webContents.executeJavaScript(`window.twAct && twAct(${JSON.stringify(name)})`).catch(() => {});
}

function buildMenu() {
  const item = (label, accelerator, a) => ({ label, accelerator, click: () => act(a) });
  const sep = { type: 'separator' };
  Menu.setApplicationMenu(Menu.buildFromTemplate([
    { label: tr('Archivo', 'File'), submenu: [
      item(tr('Nuevo documento', 'New Document'), 'CmdOrCtrl+N', 'new'),
      item(tr('Biblioteca…', 'Library…'), 'CmdOrCtrl+O', 'lib'),
      item(tr('Exportar…', 'Export…'), 'CmdOrCtrl+S', 'export'),
      sep,
      item(tr('Eliminar hoja', 'Delete Sheet'), undefined, 'rip'),
      item(tr('Hoja nueva (realismo)', 'New Sheet (Realism)'), undefined, 'page'),
      sep,
      { label: tr('Salir', 'Exit'), role: 'quit' },
    ] },
    { label: tr('Edición', 'Edit'), submenu: [
      { label: tr('Cortar', 'Cut'), role: 'cut' },
      { label: tr('Copiar', 'Copy'), role: 'copy' },
      { label: tr('Pegar', 'Paste'), role: 'paste' },
    ] },
    { label: tr('Ver', 'View'), submenu: [
      item(tr('Escribir', 'Write'), 'CmdOrCtrl+1', 'write'),
      item(tr('Leer', 'Read'), 'CmdOrCtrl+2', 'read'),
      item(tr('Biblioteca', 'Library'), 'CmdOrCtrl+3', 'lib'),
      sep,
      item(tr('Acercar', 'Zoom In'), 'CmdOrCtrl+=', 'zin'),
      item(tr('Alejar', 'Zoom Out'), 'CmdOrCtrl+-', 'zout'),
      item(tr('Ajustar a la ventana', 'Fit to Window'), 'CmdOrCtrl+0', 'zfit'),
      sep,
      item(tr('Realismo', 'Realism'), undefined, 'real'),
      item(tr('Noche', 'Night'), undefined, 'night'),
      item(tr('Sonido', 'Sound'), 'CmdOrCtrl+K', 'sound'),
      sep,
      item(tr('English', 'Español'), undefined, 'lang'),
      { label: tr('Pantalla completa', 'Full Screen'), role: 'togglefullscreen' },
    ] },
    { label: tr('Ayuda', 'Help'), submenu: [item(tr('Cómo se usa', 'How to Use Typewriter'), 'F1', 'help')] },
  ]));
}

function createWindow() {
  win = new BrowserWindow({
    width: 1320, height: 860, minWidth: 720, minHeight: 520,
    backgroundColor: '#9a9eb0',
    title: 'Typewriter',
    icon: path.join(__dirname, 'web', 'icon.png'),
    autoHideMenuBar: true,                 // el menú aparece con la tecla Alt
    webPreferences: {
      preload: path.join(__dirname, 'preload.js'),
      contextIsolation: true,
      nodeIntegration: false,
      sandbox: true,
      spellcheck: false,
    },
  });
  win.loadFile(path.join(__dirname, 'web', 'index.html'));

  // Nunca navegar fuera de la app: los enlaces externos se abren en el navegador
  win.webContents.setWindowOpenHandler(({ url }) => {
    if (/^https?:/.test(url)) shell.openExternal(url);
    return { action: 'deny' };
  });
  win.webContents.on('will-navigate', (e, url) => {
    if (!url.startsWith('file://')) { e.preventDefault(); if (/^https?:/.test(url)) shell.openExternal(url); }
  });
}

// Guardar PDF / TXT con el diálogo "Guardar como" de Windows
ipcMain.handle('tw-save', async (_e, { name, data }) => {
  const ext = path.extname(name).slice(1).toLowerCase();
  const filters = ext === 'pdf' ? [{ name: 'PDF', extensions: ['pdf'] }] : [{ name: tr('Texto', 'Text'), extensions: ['txt'] }];
  const { canceled, filePath } = await dialog.showSaveDialog(win, {
    defaultPath: path.join(app.getPath('documents'), name), filters,
  });
  if (canceled || !filePath) return false;
  try { await fs.writeFile(filePath, Buffer.from(data, 'base64')); }
  catch (e) { dialog.showErrorBox(tr('No se pudo guardar', 'Could not save'), e.message); return false; }
  return true;
});
ipcMain.handle('tw-copy', (_e, text) => { clipboard.writeText(String(text)); return true; });

ipcMain.on('tw-lang', (_e, l) => { if (['es', 'en'].includes(l) && l !== lang) { lang = l; buildMenu(); } });

app.whenReady().then(() => { lang = app.getLocale().startsWith('es') ? 'es' : 'en'; buildMenu(); createWindow(); });
app.on('window-all-closed', () => app.quit());
