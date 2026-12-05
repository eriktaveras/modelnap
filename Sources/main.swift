import AppKit
import SwiftUI
import ServiceManagement

// Uso por terminal, con el mismo camino que el interruptor del panel:
//   ModelNap --status | --on | --off
//   ModelNap --check-updates   (abre la app y busca una versión nueva, como el menú)
//   ModelNap --snapshot salida.png [dark|light] [settings] [demo]
if CommandLine.arguments.contains("--memory") {
    let m = SystemMemory.current()
    print("memoria usada \(m.used.memoryGB) de \(m.total.memoryGB) · presión \(m.pressure)")
    for pid in ProcessCPU.runnerPIDs() {
        print("runner \(pid): \(String(format: "%.3f", ProcessCPU.seconds(pid) ?? -1)) s de CPU")
    }
    exit(0)
}

// Prueba de la liberación automática con un límite en segundos:
//   ModelNap --idle-test 20
if let i = CommandLine.arguments.firstIndex(of: "--idle-test"),
   let limit = CommandLine.arguments.dropFirst(i + 1).first.flatMap(TimeInterval.init) {
    MainActor.assumeIsolated {
        let ollama = OllamaController()
        ollama.idleLimitOverride = limit
        let start = Date()
        ollama.onAutoRelease = { names in
            print(String(format: "[%5.1fs] liberado automáticamente: %@", Date().timeIntervalSince(start),
                         names.joined(separator: ", ")))
        }
        Task { @MainActor in
            while Date().timeIntervalSince(start) < limit + 120 {
                await ollama.refresh()
                let idle = ollama.idleSeconds.map { String(format: "%.1f", $0) } ?? "-"
                print(String(format: "[%5.1fs] modelos=%@ sin uso=%@ s", Date().timeIntervalSince(start),
                             ollama.loaded.map(\.name).joined(separator: ","), idle))
                if ollama.autoReleased != nil { exit(0) }
                try? await Task.sleep(nanoseconds: 2_500_000_000)
            }
            print("no se liberó a tiempo"); exit(1)
        }
        RunLoop.main.run()
    }
}

// Splash por terminal, con el mismo camino que su interruptor:
//   ModelNap --splash status | on [modelo] | off
if let i = CommandLine.arguments.firstIndex(of: "--splash") {
    let args = Array(CommandLine.arguments.dropFirst(i + 1))
    func up() -> Bool {
        let sem = DispatchSemaphore(value: 0)
        var ok = false
        Task.detached { ok = await SplashAPI.healthy(); sem.signal() }
        sem.wait()
        return ok
    }
    guard SplashCLI.binary() != nil else { print("Splash no está instalado"); exit(1) }
    switch args.first ?? "status" {
    case "on":
        // El mismo camino que el interruptor: vacía antes la memoria de Ollama.
        MainActor.assumeIsolated {
            let splash = SplashController()
            let ollama = OllamaController()
            splash.freeOtherEngines = {
                await ollama.refresh()
                let names = ollama.loaded.map(\.name)
                await ollama.releaseAll()
                if !names.isEmpty { print("liberado de Ollama: \(names.joined(separator: ", "))") }
            }
            let start = Date()
            Task { @MainActor in
                await splash.refresh()
                if let m = args.dropFirst().first { splash.selected = m }
                splash.setOn(true)
                while Date().timeIntervalSince(start) < 200 {
                    try? await Task.sleep(nanoseconds: 500_000_000)
                    await splash.refresh()
                    if splash.power == .on {
                        print(String(format: "encendido %@ en %.1f s · %@", splash.selected,
                                     Date().timeIntervalSince(start), splash.footprint.memoryGB)); exit(0)
                    }
                    if splash.power == .off, let e = splash.error { print(e); exit(1) }
                }
                print("no respondió a tiempo"); exit(1)
            }
            RunLoop.main.run()
        }
    case "idle-test":
        // Apagado automático con un límite en segundos: --splash idle-test 20
        let limit = args.dropFirst().first.flatMap(TimeInterval.init) ?? 20
        MainActor.assumeIsolated {
            let splash = SplashController()
            splash.idleLimitOverride = limit
            let start = Date()
            Task { @MainActor in
                while Date().timeIntervalSince(start) < limit + 120 {
                    await splash.refresh()
                    let idle = splash.idleSeconds.map { String(format: "%.1f", $0) } ?? "-"
                    print(String(format: "[%5.1fs] %@ · %@ · sin uso=%@ s", Date().timeIntervalSince(start),
                                 "\(splash.power)", splash.footprint.memoryGB, idle))
                    if splash.power == .off, splash.autoStopped != nil { print("apagado por falta de uso"); exit(0) }
                    try? await Task.sleep(nanoseconds: 2_500_000_000)
                }
                print("no se apagó a tiempo"); exit(1)
            }
            RunLoop.main.run()
        }
    case "off":
        let start = Date()
        SplashCLI.stop()
        print(String(format: "apagado en %.1f s", Date().timeIntervalSince(start))); exit(0)
    default:
        let tree = SplashCLI.processTree(SplashCLI.serverPIDs())
        print("modelos: \(SplashCLI.installedModels().map { "\($0.id) (\($0.bytes.gigabytes))" }.joined(separator: ", "))")
        print("API \(SplashAPI.hostLabel): \(up() ? "responde" : "no responde") · modelo en marcha: \(SplashCLI.lockedModel() ?? "-")")
        for pid in tree {
            let cpu = ProcessCPU.seconds(pid).map { String(format: "%.2f", $0) } ?? "-"
            print("  pid \(pid): \(cpu) s de CPU")
        }
        let sem = DispatchSemaphore(value: 0)
        var st: SplashStatus?
        Task.detached { st = await SplashAPI.status(); sem.signal() }
        sem.wait()
        if let st {
            print("  memoria del motor \(st.bytes.memoryGB) · peticiones \(st.submitted) · \(st.busy ? "generando" : "en reposo")")
        }
        exit(0)
    }
}

if let flag = CommandLine.arguments.dropFirst().first(where: { ["--status", "--on", "--off"].contains($0) }) {
    func apiUp() -> Bool {
        let sem = DispatchSemaphore(value: 0)
        var up = false
        Task.detached { up = await OllamaAPI.version() != nil; sem.signal() }
        sem.wait()
        return up
    }
    func wait(for up: Bool, seconds: Int) -> Bool {
        for _ in 0..<(seconds * 2) {
            if apiUp() == up { return true }
            usleep(500_000)
        }
        return false
    }
    let backend = Detector.detect()
    switch flag {
    case "--on":
        if let e = Switch.start(backend) { print(e); exit(1) }
        print(wait(for: true, seconds: 90) ? "encendido (\(backend.summary))" : "no respondió en 90 s"); exit(0)
    case "--off":
        if let e = Switch.stop(backend) { print(e); exit(1) }
        print(wait(for: false, seconds: 30) ? "apagado (\(backend.summary))" : "sigue respondiendo"); exit(0)
    default:
        print("mecanismo: \(backend.summary) · API \(OllamaAPI.hostLabel): \(apiUp() ? "responde" : "no responde")")
        exit(0)
    }
}

/// Preferencias de la app que la interfaz necesita observar.
@MainActor
final class Prefs: ObservableObject {
    private let askedKey = "loginItemAsked"
    @Published private(set) var shouldOfferLogin: Bool
    @Published var hotKeyError: String?
    @Published var hotKeyEnabled: Bool = UserDefaults.standard.object(forKey: "hotKeyEnabled") as? Bool ?? true {
        didSet {
            UserDefaults.standard.set(hotKeyEnabled, forKey: "hotKeyEnabled")
            onHotKeyChange?(hotKeyEnabled)
        }
    }
    var onHotKeyChange: ((Bool) -> Void)?
    var openLog: (() -> Void)?
    var openSplashLog: (() -> Void)?
    @Published private(set) var language = Language.current

    /// Cambia el idioma y relanza la app: los textos se resuelven al arrancar.
    func setLanguage(_ lang: Language) {
        guard lang != language else { return }
        lang.apply()
        language = lang
        guard Bundle.main.bundleURL.pathExtension == "app" else { return }
        let relaunch = Process()
        relaunch.executableURL = URL(fileURLWithPath: "/bin/sh")
        relaunch.arguments = ["-c", "sleep 0.6; /usr/bin/open -n \"$0\"", Bundle.main.bundlePath]
        try? relaunch.run()
        NSApp.terminate(nil)
    }

    init() {
        shouldOfferLogin = !UserDefaults.standard.bool(forKey: askedKey)
            && SMAppService.mainApp.status != .enabled
    }

    private var demoLogin: Bool?
    var opensAtLogin: Bool { demoLogin ?? (SMAppService.mainApp.status == .enabled) }

    /// Para las capturas: sin la pregunta de inicio de sesión y con el atajo activo.
    func loadDemo() {
        shouldOfferLogin = false
        demoLogin = true
        hotKeyError = nil
    }

    func answerLogin(_ yes: Bool) {
        UserDefaults.standard.set(true, forKey: askedKey)
        shouldOfferLogin = false
        if yes { try? SMAppService.mainApp.register() }
    }

    func toggleLogin() throws {
        objectWillChange.send()
        UserDefaults.standard.set(true, forKey: askedKey)
        shouldOfferLogin = false
        if opensAtLogin {
            try SMAppService.mainApp.unregister()
        } else {
            try SMAppService.mainApp.register()
        }
    }
}

if let i = CommandLine.arguments.firstIndex(of: "--snapshot"), CommandLine.arguments.count > i + 1 {
    let out = URL(fileURLWithPath: CommandLine.arguments[i + 1])
    let rest = CommandLine.arguments.dropFirst(i + 2)
    let dark = !rest.contains("light")
    let settings = rest.contains("settings")
    let demo = rest.contains("demo")
    MainActor.assumeIsolated {
        let ollama = OllamaController()
        let splash = SplashController()
        let prefs = Prefs()
        Task { @MainActor in
            if demo {
                let withSplash = rest.contains("splash")
                ollama.loadDemo(modelLoaded: !withSplash)
                prefs.loadDemo()
                if withSplash { splash.loadDemo() }
            } else {
                await ollama.refresh()
                await splash.refresh()
            }
            let view = ContentView(ollama: ollama, splash: splash, prefs: prefs, showingSettings: settings)
                .environment(\.colorScheme, dark ? .dark : .light)
            let r = ImageRenderer(content: view)
            r.scale = 2
            if let img = r.nsImage, let tiff = img.tiffRepresentation,
               let png = NSBitmapImageRep(data: tiff)?.representation(using: .png, properties: [:]) {
                try? png.write(to: out)
                print("captura: \(out.path)")
            }
            exit(0)
        }
        RunLoop.main.run()
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {

    private var statusItem: NSStatusItem!
    private let popover = NSPopover()
    private let ollama = OllamaController()
    private let splash = SplashController()
    private let prefs = Prefs()
    private let updater = Updater()
    private var blink: Timer?
    private var splashTimer: Timer?
    private var blinkOn = true
    private lazy var hotKey = HotKey { [weak self] in self?.ollama.toggle() }
    /// Comandos modelnap:// que llegaron antes de que la app estuviera lista.
    private var pendingCommands: [URLCommand] = []
    private var launched = false

    func applicationDidFinishLaunching(_ notification: Notification) {

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem.button {
            button.target = self
            button.action = #selector(statusClicked)
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        }

        let hosting = NSHostingController(rootView: ContentView(ollama: ollama, splash: splash, prefs: prefs))
        hosting.sizingOptions = [.preferredContentSize]
        popover.contentViewController = hosting
        popover.behavior = .transient
        popover.animates = true

        prefs.onHotKeyChange = { [weak self] on in self?.applyHotKey(on) }
        prefs.openLog = { [weak self] in self?.openLogs() }
        prefs.openSplashLog = { [weak self] in self?.openSplashLogs() }
        applyHotKey(prefs.hotKeyEnabled)

        ollama.onPowerChange = { [weak self] _ in self?.repaint() }
        splash.onPowerChange = { [weak self] _ in self?.repaint() }
        splash.freeOtherEngines = { [weak self] in await self?.ollama.releaseAll() }
        repaint()
        ollama.startPolling()
        Task { await splash.refresh() }
        splashTimer = Timer.scheduledTimer(withTimeInterval: 2.5, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                Task { await self.splash.refresh() }
            }
        }

        // Primera vez: se abre el panel para que se vea dónde vive y qué hace.
        // `showPanel()` y no `togglePopover()`: si ya está abierto (por ejemplo
        // con un modelnap://status), no se cierra.
        if prefs.shouldOfferLogin {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { [weak self] in self?.showPanel() }
        }

        // La app ya está lista: se aplican los comandos modelnap:// que esperando.
        launched = true
        let cmds = pendingCommands
        pendingCommands = []
        for c in cmds { run(c) }

        // `ModelNap --check-updates`: lo mismo que «Buscar actualizaciones…» del menú.
        if CommandLine.arguments.contains("--check-updates") { updater.check() }
    }

    /// modelnap://on|off|free|status. En un arranque en frío la URL puede llegar
    /// antes de que la app esté lista: se guarda y se aplica al terminar.
    func application(_ application: NSApplication, open urls: [URL]) {
        for url in urls {
            guard let command = URLCommand.parse(url) else { continue }
            if launched {
                run(command)
            } else {
                pendingCommands.append(command)
            }
        }
    }

    private func run(_ command: URLCommand) {
        Task { @MainActor in
            switch command {
            case .on, .off, .free:
                await ollama.apply(command)
            case .status:
                await ollama.apply(command)
                showPanel()
            }
        }
    }

    private func applyHotKey(_ on: Bool) {
        if on {
            prefs.hotKeyError = hotKey.register()
                ? nil
                : tr("No se pudo activar el atajo %@.", HotKey.display)
        } else {
            hotKey.unregister()
            prefs.hotKeyError = nil
        }
    }

    // MARK: - ícono

    /// El ícono resume los dos motores: parpadea si alguno cambia de estado y
    /// lleva el punto si alguno está encendido.
    private func repaint() {
        let s = splash.power
        if s.isTransition && !ollama.power.isTransition {
            paint(s, name: "Splash")
        } else if s == .on && ollama.power != .on && !ollama.power.isTransition {
            paint(.on, name: "Splash")
        } else {
            paint(ollama.power, name: "Ollama")
        }
    }

    private func paint(_ power: Power, name: String) {
        blink?.invalidate()
        blink = nil
        guard let button = statusItem.button else { return }
        switch power {
        case .on:
            button.image = Mark.statusImage(dot: .on, dimmed: false)
            button.toolTip = name == "Splash" ? tr("Splash encendido") : tr("Ollama encendido")
        case .off:
            button.image = Mark.statusImage(dot: .none, dimmed: true)
            button.toolTip = tr("Ollama apagado")
        case .missing:
            button.image = Mark.statusImage(dot: .none, dimmed: true)
            button.toolTip = tr("Ollama no está instalado")
        case .starting, .stopping:
            button.toolTip = name == "Splash"
                ? (power == .starting ? tr("Splash arrancando…") : tr("Splash apagándose…"))
                : (power == .starting ? tr("Ollama arrancando…") : tr("Ollama apagándose…"))
            blinkOn = true
            button.image = Mark.statusImage(dot: .busy, dimmed: false)
            blink = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
                MainActor.assumeIsolated {
                    guard let self, let b = self.statusItem.button else { return }
                    self.blinkOn.toggle()
                    b.image = Mark.statusImage(dot: self.blinkOn ? .busy : .none, dimmed: !self.blinkOn)
                }
            }
        }
    }

    // MARK: - clics

    @objc private func statusClicked() {
        if NSApp.currentEvent?.type == .rightMouseUp {
            showMenu()
        } else {
            togglePopover()
        }
    }

    /// Muestra el panel sin cerrarlo si ya está abierto (lo usa modelnap://status).
    private func showPanel() {
        guard !popover.isShown, let button = statusItem.button else { return }
        Task { await ollama.refresh() }
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        popover.contentViewController?.view.window?.makeKey()
        NSApp.activate(ignoringOtherApps: true)
    }

    private func togglePopover() {
        if popover.isShown {
            popover.performClose(nil)
        } else {
            showPanel()
        }
    }

    private func showMenu() {
        let menu = NSMenu()

        switch ollama.power {
        case .missing:
            add(menu, tr("Descargar Ollama…"), #selector(togglePower))
        default:
            let power = add(menu, ollama.power == .on ? tr("Apagar Ollama") : tr("Encender Ollama"), #selector(togglePower))
            power.isEnabled = !ollama.power.isTransition
            if prefs.hotKeyEnabled {
                power.keyEquivalent = "o"
                power.keyEquivalentModifierMask = [.command, .option]
            }
        }

        if splash.isInstalled {
            let item = add(menu, splash.power == .on ? tr("Apagar Splash") : tr("Encender Splash"), #selector(toggleSplash))
            item.isEnabled = !splash.power.isTransition
        }

        menu.addItem(.separator())

        let logs = add(menu, tr("Ver el log de Ollama"), #selector(openLogs))
        logs.isEnabled = ollama.backend.logURL != nil
        if splash.isInstalled {
            let splashLogs = add(menu, tr("Ver el log de Splash"), #selector(openSplashLogs))
            splashLogs.isEnabled = splash.logURL != nil
        }

        let login = add(menu, tr("Abrir al iniciar sesión"), #selector(toggleLogin))
        login.state = prefs.opensAtLogin ? .on : .off

        menu.addItem(.separator())
        add(menu, tr("Acerca de ModelNap"), #selector(showAbout))
        let update = add(menu, tr("Buscar actualizaciones…"), #selector(checkForUpdates))
        update.isEnabled = updater.canCheck
        add(menu, "Taveras Solutions", #selector(openBrand))
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: tr("Salir"), action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))

        statusItem.menu = menu
        statusItem.button?.performClick(nil)
        statusItem.menu = nil
    }

    @discardableResult
    private func add(_ menu: NSMenu, _ title: String, _ action: Selector) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: "")
        item.target = self
        menu.addItem(item)
        return item
    }

    @objc private func togglePower() { ollama.toggle() }
    @objc private func checkForUpdates() { updater.check() }
    @objc private func toggleSplash() { splash.toggle() }

    @objc private func openSplashLogs() { openInConsole(splash.logURL) }
    @objc private func openLogs() { openInConsole(ollama.backend.logURL) }

    private func openInConsole(_ url: URL?) {
        guard let url else { return }
        if let console = NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.apple.Console") {
            NSWorkspace.shared.open([url], withApplicationAt: console, configuration: NSWorkspace.OpenConfiguration())
        } else {
            NSWorkspace.shared.open(url)
        }
    }

    @objc private func toggleLogin() {
        do { try prefs.toggleLogin() } catch {
            ollama.error = tr("Inicio de sesión: %@", error.localizedDescription)
        }
    }

    @objc private func openBrand() { NSWorkspace.shared.open(Paths.brand) }

    @objc private func showAbout() {
        let credits = NSMutableAttributedString(
            string: tr("Deja dormir a tus modelos locales y recupera la memoria del Mac.\n\nmodelnap.com\nHecho por Taveras Solutions LLC\n\nProyecto independiente, no afiliado a Ollama ni a Inco AI."),
            attributes: [.font: NSFont.systemFont(ofSize: 11), .foregroundColor: NSColor.secondaryLabelColor])
        let link = (credits.string as NSString).range(of: "modelnap.com")
        credits.addAttribute(.link, value: Paths.web, range: link)
        let centered = NSMutableParagraphStyle()
        centered.alignment = .center
        credits.addAttribute(.paragraphStyle, value: centered, range: NSRange(location: 0, length: credits.length))

        NSApp.activate(ignoringOtherApps: true)
        NSApp.orderFrontStandardAboutPanel(options: [.credits: credits])
    }
}

MainActor.assumeIsolated {
    let app = NSApplication.shared
    let delegate = AppDelegate()
    app.delegate = delegate
    app.setActivationPolicy(.accessory)   // vive en la barra de menús, no en el Dock
    app.run()
}
