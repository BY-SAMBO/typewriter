// Prueba de punta a punta: abre la app de verdad, escribe con el teclado, recorre las secciones y exporta.
//   cd windows && npm test        (capturas en windows/test/out)
const { app, BrowserWindow, dialog, clipboard } = require('electron');
const fs = require('fs'), os = require('os'), path = require('path');
const OUT = path.join(__dirname, 'out');
fs.rmSync(OUT, { recursive: true, force: true }); fs.mkdirSync(OUT, { recursive: true });
app.setPath('userData', fs.mkdtempSync(path.join(os.tmpdir(), 'tw-')));    // nunca toca los documentos reales
if (process.platform === 'darwin') app.setActivationPolicy('accessory');     // sin robar el foco a quien esté usando la Mac
let saved = null;
dialog.showSaveDialog = async (_w, o) => ({ canceled: false, filePath: (saved = path.join(OUT, path.basename(o.defaultPath))) });
require('../main.js');

const wait = ms => new Promise(r => setTimeout(r, ms));
let fails = 0;
const ok = (name, cond, extra = '') => { if (!cond) fails++; console.log(`${cond ? 'ok  ' : 'FAIL'} ${name} ${cond ? '' : JSON.stringify(extra)}`); };
setTimeout(() => { console.log('FAIL tiempo agotado'); app.exit(1); }, 110000);

app.whenReady().then(async () => {
  await wait(1500);
  const w = BrowserWindow.getAllWindows()[0], wc = w.webContents;
  w.setContentSize(1320, 860);
  const errors = [];
  wc.on('console-message', e => { if (e.level === 'error' || e.level === 3) errors.push(e.message); });
  const js = c => wc.executeJavaScript(c);
  const act = a => js(`twAct('${a}')`);
  const shot = async n => fs.writeFileSync(path.join(OUT, n + '.png'), (await wc.capturePage()).toPNG());
  const key = async (k, mods = []) => { wc.sendInputEvent({ type: 'keyDown', keyCode: k, modifiers: mods }); wc.sendInputEvent({ type: 'keyUp', keyCode: k, modifiers: mods }); await wait(25); };
  const type = async s => { for (const c of s) { if (c === '\n') { wc.sendInputEvent({ type: 'keyDown', keyCode: 'Return' }); wc.sendInputEvent({ type: 'char', keyCode: '\r' }); wc.sendInputEvent({ type: 'keyUp', keyCode: 'Return' }); } else wc.sendInputEvent({ type: 'char', keyCode: c }); await wait(6); } };
  const insert = async s => { await wc.insertText(s); await wait(80); };
  const lines = () => js(`(() => { const l = JSON.parse(localStorage['typewriter.library.v1']); return JSON.parse(localStorage['typewriter.doc.' + l.current]).lines; })()`);
  const has = c => js(`document.body.classList.contains('${c}')`);
  const txt = s => js(`document.querySelector('${s}').textContent`);
  const click = s => js(`document.querySelector('${s}').click()`);
  try {
    if (await js(`document.documentElement.lang`) !== 'en') { await act('lang'); }
    await act('sound');
    ok('carga y puente', await js(`!!window.webkit.messageHandlers.save && document.fonts.check('16px "Courier Prime"')`));
    if (process.platform === 'win32') ok('clase windows', await js(`document.documentElement.classList.contains('win')`));

    ok('guía la primera vez', await js(`!document.querySelector('#help').hidden`)); await shot('0-help');
    await key('Escape'); ok('la guía se cierra', await js(`document.querySelector('#help').hidden`));
    await click('#menuBtn'); await wait(400); ok('menú', await has('menu')); await shot('0-menu');
    await click('#menuBtn'); await wait(300);

    // escribir
    await wait(300); await type('The rain was heavy.');
    ok('teclado', (await lines())[0] === 'The rain was heavy.', await lines());
    ok('hoja visible en modo libre', await js(`document.querySelectorAll('#paper .pg').length === 1`));
    await key('Backspace');
    ok('borrar en modo libre', (await lines())[0] === 'The rain was heavy');
    await insert('.\nHeavier than I remembered it being. I don’t know when exactly it all happened, only that my mind refuses to believe that it did.\n\tÑandú, año, 😀 ❤️ © 👨‍👩‍👧 “quotes”.\n');
    ok('ajuste de línea', (await lines()).every(l => l.length <= 60), await lines());
    await shot('1-write-free');
    // AltGr no es un atajo (teclado español en Windows: AltGr+2 = @)
    await key('2', ['control', 'alt']);
    ok('AltGr+2 no cambia de sección', !(await has('reader')));
    // más de una hoja
    await insert(Array.from({ length: 60 }, (_, i) => `Line ${i + 1} of a long story about the rain.`).join('\n'));
    await wait(500);
    ok('hoja anterior a la vista', await js(`document.querySelectorAll('#paper .pg').length > 1`));
    const gap = await js(`(() => { const a = document.querySelectorAll('#paper .line'); return a[a.length-1].getBoundingClientRect().bottom; })()`);
    ok('la línea actual queda sobre la barra', Math.abs(gap - (0.7 * (await js('innerHeight')) - 30)) < 2, gap);
    await key('Up'); await wait(400); ok('releer', await has('reviewing'), await txt('#review'));
    await key('Escape'); await wait(400); ok('volver de releer', !(await has('reviewing')));

    // realismo
    await act('real'); await wait(200);
    await insert('\n'); await type('Hello');
    await key('Backspace');
    ok('tachar', JSON.stringify((await lines()).at(-1)).includes('\\b'), (await lines()).at(-1));
    await shot('2-write-realism');
    await act('rip'); await wait(1900);
    ok('eliminar hoja', (await lines()).length % 28 === 1, (await lines()).length);
    const n0 = (await lines()).length; await key('z', [process.platform === 'darwin' ? 'meta' : 'control']); await wait(300);
    ok('deshacer eliminar', (await lines()).length > n0, [n0, (await lines()).length]);
    // seguir tecleando mientras cambia la hoja no pierde nada
    await act('page'); await wait(200); await type('It was raining when we arrived home'); await wait(2200);
    ok('teclear durante el cambio de hoja', (await lines()).at(-1) === 'It was raining when we arrived home', (await lines()).at(-1));
    await act('rip'); await wait(1700); await type('kept'); await click('#toast button'); await wait(400);
    ok('deshacer conserva lo nuevo', JSON.stringify(await lines()).includes('It was raining when') && (await lines()).at(-1) === 'kept', (await lines()).slice(-3));
    await act('rip'); await wait(1700);
    await act('night'); await js(`document.querySelectorAll('.candle').forEach(c => c.click())`); await wait(1500); await shot('3-night');
    await act('night'); await act('real');

    // leer
    await act('read'); await wait(900); ok('leer', await has('reader'));
    await js(`document.querySelector('[data-rd=prev]').click()`); await wait(1000); await shot('4-read');
    const size = () => js(`parseFloat(getComputedStyle(document.querySelector('#spread .rp-in')).fontSize)`);
    const s0 = await size();
    const fit = await js(`(() => { const r = document.querySelector('.leather').getBoundingClientRect(); return r.left >= 0 && r.right <= innerWidth && r.top >= 0 && r.bottom <= innerHeight; })()`);
    ok('la carpeta cabe entera', fit);
    ok('el texto cabe en la hoja', await js(`[...document.querySelectorAll('#spread .rp-in')].every(p => p.scrollHeight <= p.clientHeight + 1)`));
    for (let i = 0; i < 3; i++) await click('[data-rd=in]');
    await wait(200); const s1 = await size();
    ok('zoom', s1 > s0 * 1.8, [s0, s1]); await shot('5-read-zoom');
    await js(`document.querySelector('#rd-scroll').scrollTo(0, 0)`);
    await key('Right'); await wait(700);
    ok('con zoom → va a la página derecha', await js(`document.querySelector('#rd-scroll').scrollLeft > 40`));
    await js(`dispatchEvent(new WheelEvent('wheel', { ctrlKey: true, deltaY: 10, clientX: 600, clientY: 400, cancelable: true }))`);
    ok('ctrl + rueda aleja', await size() < s1);
    await click('[data-rd=fit]'); ok('ajustar', Math.abs(await size() - s0) < .1);
    await act('zin'); ok('zoom desde el menú', await size() > s0); await act('zfit');

    for (let i = 0; i < 20; i++) await js(`twPinch(.02, 500, 400)`);
    ok('pellizco lento', await size() > s0 * 1.2); await act('zfit');

    await click('[data-rd=in]'); await act('write'); await wait(800);
    ok('el zoom de Leer no mueve la hoja de Escribir', await js(`getComputedStyle(document.documentElement).getPropertyValue('--gap').trim() === '30px'`)); await act('read'); await wait(500); await act('zfit');

    // biblioteca (documento nuevo desde Leer vuelve a la máquina)
    await act('new'); await wait(2200); ok('nuevo desde Leer', !(await has('reader'))); await type('A second document');
    await act('lib'); await wait(1500); ok('biblioteca', (await js(`document.querySelectorAll('.fold[data-id]').length`)) === 2);
    await js(`document.querySelector('.fold[data-id]:not(.cur)').click()`); await wait(700); await shot('6-library');
    const over = await js(`(() => { const f = document.querySelector('.fold.pulled .c-foot'); return f.scrollWidth > f.clientWidth + 1; })()`);
    ok('botones de la tarjeta caben', !over);
    await act('lang'); await wait(200); ok('español', (await txt('.b-label')).includes('BIBLIOTECA'), await txt('.b-label')); await shot('7-library-es'); await act('lang');
    await click('.fold.pulled [data-sh=del]'); await wait(200); await shot('8-confirm');
    await click('[data-ask=cancel]'); await wait(100); ok('cancelar borrado', (await js(`document.querySelectorAll('.fold[data-id]').length`)) === 2);
    await js(`document.querySelector('.fold[data-id]:not(.cur) [data-sh=open]').click()`); await wait(3000);
    ok('abrir desde la biblioteca', (await lines()).length > 20);

    // exportar
    await act('export'); await wait(200); await shot('9-export');
    await click('[data-exp=pdf]'); await wait(2500);
    const pdf = saved && fs.readFileSync(saved);
    ok('PDF', pdf && pdf.subarray(0, 5).toString() === '%PDF-' && pdf.length > 20000, saved); 
    await act('export'); await click('[data-exp=txt]'); await wait(700);
    const t = fs.readFileSync(saved, 'utf8'); ok('TXT', t.includes('Ñandú, año, :) <3 ©  “quotes”.') && !t.includes('\b'), t.slice(0, 300));
    ok('sin errores en consola', errors.length === 0, errors);
  } catch (e) { fails++; console.log('FAIL excepción', e.stack || e); await shot('error').catch(() => {}); }
  console.log(fails ? `\n${fails} fallas` : '\ntodo bien');
  app.exit(fails ? 1 : 0);
});
