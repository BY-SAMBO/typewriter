// Dibuja el ícono de la app (1024×1024) → argumento 1: ruta del PNG.
import Cocoa

let S: CGFloat = 1024
let img = NSImage(size: NSSize(width: S, height: S))
img.lockFocus()
let ctx = NSGraphicsContext.current!.cgContext
let cs = CGColorSpaceCreateDeviceRGB()
func c(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1) -> CGColor { CGColor(colorSpace: cs, components: [r, g, b, a])! }

// forma base (squircle de macOS)
let inset: CGFloat = 100
let rect = CGRect(x: inset, y: inset, width: S - 2 * inset, height: S - 2 * inset)
let shape = CGPath(roundedRect: rect, cornerWidth: 185, cornerHeight: 185, transform: nil)

ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: -14), blur: 28, color: c(0, 0, 0, 0.35))
ctx.addPath(shape); ctx.setFillColor(c(0.83, 0.84, 0.85)); ctx.fillPath()
ctx.restoreGState()

ctx.saveGState()
ctx.addPath(shape); ctx.clip()
// fondo
let bg = CGGradient(colorsSpace: cs, colors: [c(0.50, 0.525, 0.61), c(0.66, 0.67, 0.74)] as CFArray, locations: [0, 1])!
ctx.drawLinearGradient(bg, start: CGPoint(x: 0, y: S), end: CGPoint(x: 0, y: 0), options: [])

let barY: CGFloat = 360
// zona bajo la barra, más oscura
ctx.setFillColor(c(0.655, 0.67, 0.735)); ctx.fill(CGRect(x: 0, y: 0, width: S, height: barY))

// cono de luz cálida
ctx.saveGState()
// abanico: muchas cuñas finas superpuestas dan el borde difuso
let cx0: CGFloat = 430
for k in 0..<40 {
    let f = CGFloat(k) / 39, a0 = (20 + 24 * f) * .pi / 180, a1 = .pi - a0
    let wedge = CGMutablePath()
    wedge.move(to: CGPoint(x: cx0, y: barY - 26))
    wedge.addArc(center: CGPoint(x: cx0, y: barY - 26), radius: 900, startAngle: a0, endAngle: a1, clockwise: false)
    wedge.closeSubpath()
    ctx.saveGState(); ctx.addPath(wedge); ctx.clip()
    let al: CGFloat = 0.075
    let beam = CGGradient(colorsSpace: cs, colors: [c(1, 0.87, 0.55, al), c(0.98, 0.76, 0.47, al), c(0.9, 0.7, 0.55, al * 0.5), c(0.8, 0.7, 0.65, 0)] as CFArray, locations: [0, 0.38, 0.72, 1])!
    ctx.drawRadialGradient(beam, startCenter: CGPoint(x: cx0, y: barY), startRadius: 0,
                           endCenter: CGPoint(x: cx0, y: barY), endRadius: 560, options: [])
    ctx.restoreGState()
}
ctx.restoreGState()

// renglones de texto escritos a máquina
ctx.setFillColor(c(0.16, 0.15, 0.14, 0.85))
let rows: [(CGFloat, [CGFloat])] = [
  (610, [3, 5, 2, 6]),
  (540, [6, 2, 4]),
  (470, [2, 5]),
]
let cw: CGFloat = 24
for (y, words) in rows {
    var x: CGFloat = 212
    for w in words {
        for _ in 0..<Int(w) {
            ctx.fill(CGRect(x: x + 4, y: y, width: cw - 8, height: 28)); x += cw
        }
        x += cw
    }
}

// riel de acero
let rail = CGGradient(colorsSpace: cs, colors: [c(0.14, 0.16, 0.22), c(0.17, 0.19, 0.27), c(0.60, 0.72, 0.89), c(0.33, 0.41, 0.55), c(0.09, 0.14, 0.17), c(0.05, 0.08, 0.09)] as CFArray, locations: [0, 0.16, 0.38, 0.55, 0.7, 1])!
ctx.saveGState(); ctx.clip(to: CGRect(x: 0, y: barY - 17, width: S, height: 34))
ctx.drawLinearGradient(rail, start: CGPoint(x: 0, y: barY + 17), end: CGPoint(x: 0, y: barY - 17), options: [])
ctx.restoreGState()

// guía en T
ctx.setFillColor(c(0.14, 0.13, 0.17))
ctx.fill(CGRect(x: cx0 - 24, y: barY + 78, width: 48, height: 9))
ctx.fill(CGRect(x: cx0 - 3.5, y: barY + 40, width: 7, height: 42))

// cápsula con la lámpara
let pr = CGRect(x: cx0 - 128, y: barY - 52, width: 256, height: 102)
let pill = CGPath(roundedRect: pr, cornerWidth: 46, cornerHeight: 46, transform: nil)
ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: -14), blur: 26, color: c(0.08, 0.06, 0.16, 0.5))
ctx.addPath(pill); ctx.setFillColor(c(0.2, 0.16, 0.3)); ctx.fillPath()
ctx.restoreGState()
ctx.saveGState(); ctx.addPath(pill); ctx.clip()
let body = CGGradient(colorsSpace: cs, colors: [c(0.17, 0.145, 0.27), c(0.31, 0.27, 0.43), c(0.56, 0.525, 0.73), c(0.29, 0.25, 0.41), c(0.23, 0.19, 0.34), c(0.10, 0.08, 0.18)] as CFArray, locations: [0, 0.09, 0.15, 0.25, 0.5, 1])!
ctx.drawLinearGradient(body, start: CGPoint(x: 0, y: pr.maxY), end: CGPoint(x: 0, y: pr.minY), options: [])
ctx.restoreGState()
for (k, col) in [c(0.96, 0.89, 0.7), c(0.91, 0.6, 0.65), c(0.48, 0.43, 0.61)].enumerated() {
    ctx.setFillColor(col); ctx.fillEllipse(in: CGRect(x: pr.minX + 42 + CGFloat(k) * 30, y: barY - 18, width: 15, height: 15))
}

ctx.restoreGState()
img.unlockFocus()

let rep = NSBitmapImageRep(data: img.tiffRepresentation!)!
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
