// Copia la página compartida (../web) dentro de la app de Windows.
const fs = require('fs'), path = require('path');
const dst = path.join(__dirname, 'web');
fs.rmSync(dst, { recursive: true, force: true });
fs.cpSync(path.join(__dirname, '..', 'web'), dst, { recursive: true });
fs.copyFileSync(path.join(__dirname, 'build', 'icon.png'), path.join(dst, 'icon.png'));
