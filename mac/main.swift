// Typewriter — app de Mac que envuelve web/index.html en una ventana nativa.
import Cocoa
import WebKit
import UniformTypeIdentifiers

/// WKWebView que le pasa el pellizco del trackpad a la página (zoom en Leer).
final class PaperView: WKWebView {
    override func magnify(with event: NSEvent) {
        let p = convert(event.locationInWindow, from: nil)
        let y = isFlipped ? p.y : bounds.height - p.y
        evaluateJavaScript("window.twPinch && twPinch(\(event.magnification), \(p.x), \(y))", completionHandler: nil)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate, WKNavigationDelegate, WKScriptMessageHandler {
    var window: NSWindow!
    var webView: WKWebView!
    let haptics = Haptics()
    var lang = (Locale.preferredLanguages.first ?? "en").hasPrefix("es") ? "es" : "en"
    func tr(_ es: String, _ en: String) -> String { lang == "es" ? es : en }

    func applicationDidFinishLaunching(_ note: Notification) {
        // sin el globito de acentos al dejar una tecla oprimida: en una máquina, la letra se repite
        UserDefaults.standard.register(defaults: ["ApplePressAndHoldEnabled": false])
        buildMenu()

        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()            // guarda el texto entre aperturas
        config.mediaTypesRequiringUserActionForPlayback = []
        let ucc = WKUserContentController()
        ucc.add(self, name: "save")
        ucc.add(self, name: "copy")
        ucc.add(self, name: "haptic")
        ucc.add(self, name: "lang")
        config.userContentController = ucc

        webView = PaperView(frame: .zero, configuration: config)
        webView.navigationDelegate = self
        webView.allowsBackForwardNavigationGestures = false
        webView.allowsMagnification = false
        webView.setValue(false, forKey: "drawsBackground")

        let screen = NSScreen.main?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)
        let size = NSSize(width: min(1320, screen.width * 0.9), height: min(860, screen.height * 0.9))
        window = NSWindow(
            contentRect: NSRect(origin: .zero, size: size),
            styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
            backing: .buffered, defer: false)
        window.title = "Typewriter"
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.isMovableByWindowBackground = false
        window.backgroundColor = NSColor(red: 0.604, green: 0.62, blue: 0.69, alpha: 1)
        window.minSize = NSSize(width: 720, height: 520)
        window.collectionBehavior = [.fullScreenPrimary]
        window.contentView = webView
        window.setFrameAutosaveName("TypewriterMain")
        if !window.setFrameUsingName("TypewriterMain") { window.center() }
        window.makeKeyAndOrderFront(nil)

        if let index = Bundle.main.url(forResource: "index", withExtension: "html", subdirectory: "web") {
            webView.loadFileURL(index, allowingReadAccessTo: index.deletingLastPathComponent())
        }
        NSApp.activate(ignoringOtherApps: true)
    }

    // un instante para que WebKit termine de escribir en disco la última letra
    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { sender.reply(toApplicationShouldTerminate: true) }
        return .terminateLater
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        // la página sabe si hay motor directo (se siente sin apoyar el dedo)
        webView.evaluateJavaScript("window.twHapticMotor = \(haptics.hasMotor)", completionHandler: nil)
        window.makeFirstResponder(webView)
    }

    // Abrir enlaces externos en el navegador, nunca dentro de la app
    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        if let url = action.request.url, url.scheme == "http" || url.scheme == "https" {
            NSWorkspace.shared.open(url)
            decisionHandler(.cancel); return
        }
        decisionHandler(.allow)
    }

    // ---------- Puente con la página ----------
    func userContentController(_ ucc: WKUserContentController, didReceive message: WKScriptMessage) {
        if message.name == "haptic" {
            if let b = message.body as? [String: Any], let kind = b["kind"] as? String {
                haptics.play(kind, level: Haptics.Level(rawValue: b["level"] as? String ?? "") ?? .normal)
            } else if let kind = message.body as? String {
                haptics.play(kind, level: .normal)
            }
            return
        }
        if message.name == "lang", let l = message.body as? String {
            if l != lang { lang = l; buildMenu() }
            return
        }
        if message.name == "copy", let text = message.body as? String {
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(text, forType: .string)
        }
        if message.name == "save", let body = message.body as? [String: Any],
           let name = body["name"] as? String, let b64 = body["data"] as? String,
           let data = Data(base64Encoded: b64) {
            let panel = NSSavePanel()
            panel.nameFieldStringValue = name
            panel.canCreateDirectories = true
            panel.directoryURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
            let ext = (name as NSString).pathExtension
            if let t = UTType(filenameExtension: ext) { panel.allowedContentTypes = [t] }
            panel.beginSheetModal(for: window) { resp in
                if resp == .OK, let url = panel.url {
                    do { try data.write(to: url) }
                    catch { NSAlert(error: error).runModal() }
                }
                self.window.makeFirstResponder(self.webView)
            }
        }
    }

    @objc func menuAct(_ sender: NSMenuItem) {
        guard let act = sender.representedObject as? String else { return }
        webView.evaluateJavaScript("window.twAct && twAct('\(act)')", completionHandler: nil)
        window.makeFirstResponder(webView)
    }

    // ---------- Menú ----------
    func buildMenu() {
        let main = NSMenu()

        let appItem = NSMenuItem(); main.addItem(appItem)
        let app = NSMenu()
        app.addItem(withTitle: tr("Acerca de Typewriter", "About Typewriter"), action: #selector(NSApplication.orderFrontStandardAboutPanel(_:)), keyEquivalent: "")
        app.addItem(.separator())
        app.addItem(withTitle: tr("Ocultar Typewriter", "Hide Typewriter"), action: #selector(NSApplication.hide(_:)), keyEquivalent: "h")
        let others = app.addItem(withTitle: tr("Ocultar otros", "Hide Others"), action: #selector(NSApplication.hideOtherApplications(_:)), keyEquivalent: "h")
        others.keyEquivalentModifierMask = [.command, .option]
        app.addItem(.separator())
        app.addItem(withTitle: tr("Salir de Typewriter", "Quit Typewriter"), action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        appItem.submenu = app

        let fileItem = NSMenuItem(); main.addItem(fileItem)
        let file = NSMenu(title: tr("Archivo", "File"))
        for (title, key, act) in [(tr("Nuevo documento", "New Document"), "n", "new"), (tr("Biblioteca…", "Library…"), "o", "lib"), (tr("Exportar…", "Export…"), "s", "export")] {
            let it = file.addItem(withTitle: title, action: #selector(menuAct(_:)), keyEquivalent: key)
            it.target = self; it.representedObject = act
        }
        file.addItem(.separator())
        let rip = file.addItem(withTitle: tr("Eliminar hoja", "Delete Sheet"), action: #selector(menuAct(_:)), keyEquivalent: "")
        rip.target = self; rip.representedObject = "rip"
        let sheet = file.addItem(withTitle: tr("Hoja nueva (realismo)", "New Sheet (Realism)"), action: #selector(menuAct(_:)), keyEquivalent: "")
        sheet.target = self; sheet.representedObject = "page"
        fileItem.submenu = file

        let viewItem = NSMenuItem(); main.addItem(viewItem)
        let view = NSMenu(title: tr("Ver", "View"))
        for (title, key, act) in [(tr("Escribir", "Write"), "1", "write"), (tr("Leer", "Read"), "2", "read"), (tr("Biblioteca", "Library"), "3", "lib")] {
            let it = view.addItem(withTitle: title, action: #selector(menuAct(_:)), keyEquivalent: key)
            it.target = self; it.representedObject = act
        }
        view.addItem(.separator())
        for (title, key, act) in [(tr("Acercar", "Zoom In"), "+", "zin"), (tr("Alejar", "Zoom Out"), "-", "zout"), (tr("Ajustar a la ventana", "Fit to Window"), "0", "zfit")] {
            let it = view.addItem(withTitle: title, action: #selector(menuAct(_:)), keyEquivalent: key)
            it.target = self; it.representedObject = act
        }
        view.addItem(.separator())
        for (title, act) in [(tr("Realismo", "Realism"), "real"), (tr("Noche", "Night"), "night"), (tr("Sonido", "Sound"), "sound"), (tr("Háptica", "Haptics"), "haptic")] {
            let it = view.addItem(withTitle: title, action: #selector(menuAct(_:)), keyEquivalent: "")
            it.target = self; it.representedObject = act
        }
        view.addItem(.separator())
        let other = view.addItem(withTitle: tr("English", "Español"), action: #selector(menuAct(_:)), keyEquivalent: "")
        other.target = self; other.representedObject = "lang"
        viewItem.submenu = view

        let editItem = NSMenuItem(); main.addItem(editItem)
        let edit = NSMenu(title: tr("Edición", "Edit"))
        edit.addItem(withTitle: tr("Cortar", "Cut"), action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        edit.addItem(withTitle: tr("Copiar", "Copy"), action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        edit.addItem(withTitle: tr("Pegar", "Paste"), action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        editItem.submenu = edit

        let winItem = NSMenuItem(); main.addItem(winItem)
        let win = NSMenu(title: tr("Ventana", "Window"))
        win.addItem(withTitle: tr("Minimizar", "Minimize"), action: #selector(NSWindow.performMiniaturize(_:)), keyEquivalent: "m")
        let fs = win.addItem(withTitle: tr("Pantalla completa", "Full Screen"), action: #selector(NSWindow.toggleFullScreen(_:)), keyEquivalent: "f")
        fs.keyEquivalentModifierMask = [.command, .control]
        win.addItem(withTitle: tr("Cerrar", "Close"), action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
        winItem.submenu = win
        NSApp.windowsMenu = win

        let helpItem = NSMenuItem(); main.addItem(helpItem)
        let help = NSMenu(title: tr("Ayuda", "Help"))
        let how = help.addItem(withTitle: tr("Cómo se usa", "How to Use Typewriter"), action: #selector(menuAct(_:)), keyEquivalent: "?")
        how.target = self; how.representedObject = "help"
        helpItem.submenu = help
        NSApp.helpMenu = help

        NSApp.mainMenu = main
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.regular)
app.run()
