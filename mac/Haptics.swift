// Háptica de Typewriter.
//
// 1) Motor directo del trackpad (framework privado MultitouchSupport, como TPHaptics / nospeaker):
//    golpes 1…6 de más suave a más fuerte, y se siente SIN apoyar el dedo.
// 2) Si el motor no está disponible (otro Mac, una actualización de macOS lo rompió…),
//    se usa la háptica oficial NSHapticFeedbackManager, que necesita el dedo apoyado.
import Cocoa
import Darwin

final class TrackpadMotor {
    // Funciones privadas: se buscan con dlsym (en Apple Silicon no se pueden enlazar directo).
    private typealias CreateList = @convention(c) () -> Unmanaged<CFArray>?
    private typealias IsBuiltIn  = @convention(c) (UnsafeRawPointer) -> Bool
    private typealias GetID      = @convention(c) (UnsafeRawPointer, UnsafeMutablePointer<UInt64>) -> Int32
    private typealias ActCreate  = @convention(c) (UInt64) -> UnsafeMutableRawPointer?
    private typealias ActOpen    = @convention(c) (UnsafeMutableRawPointer) -> Int32
    private typealias ActClose   = @convention(c) (UnsafeMutableRawPointer) -> Int32
    private typealias ActActuate = @convention(c) (UnsafeMutableRawPointer, Int32, UInt32, Float, Float) -> Int32

    private let actuator: UnsafeMutableRawPointer
    private let actuate: ActActuate
    private let closeFn: ActClose

    init?() {
        guard let h = dlopen("/System/Library/PrivateFrameworks/MultitouchSupport.framework/MultitouchSupport", RTLD_NOW)
        else { return nil }
        func sym<T>(_ name: String, _ type: T.Type) -> T? {
            guard let p = dlsym(h, name) else { return nil }
            return unsafeBitCast(p, to: type)
        }
        guard let createList = sym("MTDeviceCreateList", CreateList.self),
              let getID      = sym("MTDeviceGetDeviceID", GetID.self),
              let create     = sym("MTActuatorCreateFromDeviceID", ActCreate.self),
              let open       = sym("MTActuatorOpen", ActOpen.self),
              let act        = sym("MTActuatorActuate", ActActuate.self),
              let close      = sym("MTActuatorClose", ActClose.self),
              let list       = createList()?.takeRetainedValue()
        else { return nil }

        var devices: [UnsafeRawPointer] = []
        for i in 0..<CFArrayGetCount(list) {
            if let p = CFArrayGetValueAtIndex(list, i) { devices.append(p) }
        }
        if let builtIn = sym("MTDeviceIsBuiltIn", IsBuiltIn.self) {   // el trackpad del portátil primero
            devices.sort { builtIn($0) && !builtIn($1) }
        }
        for d in devices {
            var id: UInt64 = 0
            guard getID(d, &id) == 0, id != 0, let a = create(id) else { continue }
            if open(a) == 0 {
                actuator = a; actuate = act; closeFn = close
                return
            }
        }
        return nil
    }

    deinit { _ = closeFn(actuator) }

    /// Un golpe del motor. id 1 (suave) … 6 (máxima potencia normal del actuador).
    @discardableResult
    func click(_ id: Int32) -> Bool { actuate(actuator, id, 0, 0, 0) == 0 }
}

final class Haptics {
    enum Level: String { case suave, normal, fuerte }

    private let motor = TrackpadMotor()
    private let queue = DispatchQueue(label: "typewriter.haptics", qos: .userInteractive)
    private var motorWorks = true
    var hasMotor: Bool { motor != nil }

    // Qué golpe (1…6) usa cada evento en cada nivel. No pasamos del 6: más allá el motor se traba.
    private let table: [Level: [String: Int32]] = [
        .suave:  ["tap": 1, "ret": 2, "lock": 2, "bell": 3, "page": 1],
        .normal: ["tap": 3, "ret": 4, "lock": 4, "bell": 5, "page": 2],
        .fuerte: ["tap": 5, "ret": 6, "lock": 6, "bell": 6, "page": 4],
    ]

    func play(_ kind: String, level: Level) {
        // Patrón: lista de (retraso en segundos)
        let times: [Double]
        switch kind {
        case "bell": times = [0, 0.09]                          // doble toque, como la campanita
        case "page": times = (0..<6).map { Double($0) * 0.07 }  // el rodillo
        default:     times = [0]
        }

        if let motor = motor, motorWorks {
            let id = table[level]?[kind] ?? 1
            for t in times {
                queue.asyncAfter(deadline: .now() + t) { [weak self] in      // cada golpe bloquea ~5 ms
                    if !motor.click(id) { DispatchQueue.main.async { self?.motorWorks = false } }   // p. ej. se desconectó el trackpad
                }
            }
            return
        }

        // Respaldo: háptica oficial (necesita el dedo en el trackpad, intensidad fija)
        let hp = NSHapticFeedbackManager.defaultPerformer
        let pattern: NSHapticFeedbackManager.FeedbackPattern =
            level == .suave ? .generic : (kind == "tap" && level == .normal ? .generic : .levelChange)
        let repeats = level == .fuerte ? 2 : 1                   // en "fuerte", golpes dobles muy pegados
        for t in times {
            for r in 0..<repeats {
                DispatchQueue.main.asyncAfter(deadline: .now() + t + Double(r) * 0.018) {
                    hp.perform(pattern, performanceTime: .now)
                }
            }
        }
    }
}
