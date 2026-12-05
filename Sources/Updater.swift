import AppKit
import Sparkle

/// Actualizaciones con Sparkle 2, SOLO a mano: ModelNap no se conecta a internet
/// por su cuenta. Únicamente cuando el usuario pulsa «Buscar actualizaciones…» se
/// descarga el appcast.xml de la última release de GitHub; la descarga se comprueba
/// con la firma EdDSA (clave pública en el Info.plist) antes de instalar nada.
@MainActor
final class Updater: NSObject, SPUUpdaterDelegate, SPUStandardUserDriverDelegate {
    private var controller: SPUStandardUpdaterController!

    override init() {
        super.init()
        controller = SPUStandardUpdaterController(startingUpdater: true, updaterDelegate: self, userDriverDelegate: self)
        // El Info.plist ya lo dice (SUEnableAutomaticChecks = false), pero se fuerza
        // aquí por si alguien lo cambió con `defaults`: nunca se busca solo.
        controller.updater.automaticallyChecksForUpdates = false
        controller.updater.automaticallyDownloadsUpdates = false
    }

    var canCheck: Bool { controller.updater.canCheckForUpdates }

    func check() {
        // La app vive en la barra de menús: sin esto la ventana de Sparkle sale detrás.
        NSApp.activate()
        controller.checkForUpdates(nil)
    }

    /// En macOS 14 `activate()` es cooperativo y a una app de barra de menús se le
    /// puede negar: la ventana de Sparkle se abría detrás de todo. Se trae delante
    /// a mano en cuanto Sparkle la enseña (aviso de versión nueva, «estás al día» o error).
    nonisolated func standardUserDriverWillHandleShowingUpdate(_ handleShowingUpdate: Bool,
                                                               forUpdate update: SUAppcastItem,
                                                               state: SPUUserUpdateState) {
        Task { @MainActor in Self.bringToFront() }
    }

    nonisolated func standardUserDriverWillShowModalAlert() {
        Task { @MainActor in Self.bringToFront() }
    }

    private static func bringToFront() {
        NSApp.activate()
        // Dos pasadas: la ventana puede no existir todavía cuando llega el aviso.
        for delay in [0.05, 0.4] {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                for window in NSApp.windows where window.isVisible && window.level == .normal
                    && !(window is NSPanel && window.styleMask.contains(.nonactivatingPanel)) {
                    window.orderFrontRegardless()
                }
            }
        }
    }

    /// Para probar una versión antes de publicarla:
    /// `defaults write com.taverassolutions.modelnap updateFeedOverride http://localhost:8765/appcast.xml`
    nonisolated func feedURLString(for updater: SPUUpdater) -> String? {
        UserDefaults.standard.string(forKey: "updateFeedOverride")
    }
}
