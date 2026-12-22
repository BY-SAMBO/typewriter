"""Genera web/vendor/courier-prime.js: la fuente en base64 y los caracteres que contiene, para el PDF."""
import base64, struct, pathlib, json
root = pathlib.Path(__file__).resolve().parent.parent
b = (root / 'web/fonts/CourierPrime-Regular.ttf').read_bytes()
u16 = lambda o: struct.unpack('>H', b[o:o+2])[0]
u32 = lambda o: struct.unpack('>I', b[o:o+4])[0]
cmap = next(u32(12 + i*16 + 8) for i in range(u16(4)) if b[12+i*16:16+i*16] == b'cmap')
chars = set()
for i in range(u16(cmap + 2)):
    o = cmap + u32(cmap + 4 + i*8 + 4)
    if u16(o) != 4: continue
    n = u16(o + 6) // 2
    for s in range(n):
        end, start = u16(o + 14 + s*2), u16(o + 16 + n*2 + s*2)
        if end != 0xFFFF: chars.update(range(start, end + 1))
rs, out = sorted(chars), []
for c in rs:
    if out and out[-1][1] == c - 1: out[-1][1] = c
    else: out.append([c, c])
(root / 'web/vendor/courier-prime.js').write_text(
    '// Courier Prime (SIL Open Font License, ver fonts/OFL.txt). Generado por tools/make-pdf-font.py\n'
    f'window.twFont = {{ ranges: {json.dumps(out, separators=(",", ":"))}, data: "{base64.b64encode(b).decode()}" }};\n')
print(len(rs), 'caracteres')
