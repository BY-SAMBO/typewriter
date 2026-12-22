// Puente entre la página y Windows. Imita la forma del puente de la app de Mac
// (window.webkit.messageHandlers) para que la misma página funcione en las dos.
const { contextBridge, ipcRenderer } = require('electron');

contextBridge.exposeInMainWorld('webkit', {
  messageHandlers: {
    save: { postMessage: m => ipcRenderer.invoke('tw-save', m) },
    copy: { postMessage: t => ipcRenderer.invoke('tw-copy', t) },
    lang: { postMessage: l => ipcRenderer.send('tw-lang', l) },
  },
});
contextBridge.exposeInMainWorld('twPlatform', process.platform);
