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
let bg = CGGradient(colorsSpace: cs, colors: [c(0.90, 0.905, 0.915), c(0.80, 0.81, 0.825)] as CFArray, locations: [0, 1])!
ctx.drawLinearGradient(bg, start: CGPoint(x: 0, y: S), end: CGPoint(x: 0, y: 0), options: [])

let barY: CGFloat = 360
// zona bajo la barra, más oscura
ctx.setFillColor(c(0.70, 0.71, 0.73)); ctx.fill(CGRect(x: 0, y: 0, width: S, height: barY))

// cono de luz cálida
ctx.saveGState()
let cone = CGMutablePath()
cone.move(to: CGPoint(x: S / 2 - 30, y: barY))
cone.addLine(to: CGPoint(x: S / 2 + 30, y: barY))
cone.addLine(to: CGPoint(x: S * 0.74, y: S))
cone.addLine(to: CGPoint(x: S * 0.18, y: S))
cone.closeSubpath()
ctx.addPath(cone); ctx.clip()
let beam = CGGradient(colorsSpace: cs, colors: [c(1, 0.97, 0.86, 1), c(1, 0.93, 0.75, 0.85), c(1, 0.95, 0.85, 0)] as CFArray, locations: [0, 0.35, 1])!
ctx.drawRadialGradient(beam, startCenter: CGPoint(x: S / 2, y: barY), startRadius: 0,
                       endCenter: CGPoint(x: S / 2, y: barY), endRadius: 620, options: [])
ctx.restoreGState()

// renglones de texto escritos a máquina
ctx.setFillColor(c(0.16, 0.15, 0.14, 0.85))
let rows: [(CGFloat, [CGFloat])] = [
  (580, [3, 4, 2]),
  (510, [5, 2]),
  (440, [2, 3]),
]
let cw: CGFloat = 24
for (y, words) in rows {
    var x: CGFloat = S / 2 - 14 - CGFloat(words.reduce(0, +) + CGFloat(words.count - 1)) * cw
    for w in words {
        for _ in 0..<Int(w) {
            ctx.fill(CGRect(x: x + 4, y: y, width: cw - 8, height: 28)); x += cw
        }
        x += cw
    }
}

// barra
ctx.setFillColor(c(0.13, 0.13, 0.14)); ctx.fill(CGRect(x: 0, y: barY - 8, width: S, height: 16))
ctx.setFillColor(c(1, 1, 1, 0.35)); ctx.fill(CGRect(x: 0, y: barY + 8, width: S, height: 3))

// guía en T
ctx.setFillColor(c(0.13, 0.12, 0.11))
ctx.fill(CGRect(x: S / 2 - 22, y: barY + 70, width: 44, height: 9))
ctx.fill(CGRect(x: S / 2 - 4.5, y: barY + 30, width: 9, height: 45))

// lamparita
ctx.saveGState()
ctx.setShadow(offset: .zero, blur: 60, color: c(1, 0.92, 0.7, 0.9))
let pill = CGPath(roundedRect: CGRect(x: S / 2 - 105, y: barY - 42, width: 210, height: 84), cornerWidth: 42, cornerHeight: 42, transform: nil)
ctx.addPath(pill); ctx.setFillColor(c(0.98, 0.98, 0.97)); ctx.fillPath()
ctx.restoreGState()
ctx.setFillColor(c(0.6, 0.6, 0.62))
ctx.fillEllipse(in: CGRect(x: S / 2 - 52, y: barY - 7, width: 14, height: 14))
ctx.fillEllipse(in: CGRect(x: S / 2 - 30, y: barY - 7, width: 14, height: 14))

ctx.restoreGState()
img.unlockFocus()

let rep = NSBitmapImageRep(data: img.tiffRepresentation!)!
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
