import Foundation

/// Un comando que llega por `modelnap://`. La app solo entiende estos cuatro;
/// lo demás se ignora para que una URL inventada no rompa nada.
enum URLCommand: Equatable {
    case on
    case off
    case free
    case status

    /// Convierte una URL en comando. `nil` si no es de ModelNap o si el comando
    /// no existe. Función pura: no toca el disco ni la app.
    static func parse(_ url: URL) -> URLCommand? {
        guard url.scheme?.lowercased() == "modelnap" else { return nil }
        // El comando va en el host: modelnap://on. Sin host no hay comando:
        // solo se acepta modelnap://<orden>.
        guard let host = url.host?.lowercased() else { return nil }
        switch host {
        case "on": return .on
        case "off": return .off
        case "free": return .free
        case "status": return .status
        default: return nil
        }
    }
}
