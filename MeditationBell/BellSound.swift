import Foundation

enum BellSound: String, CaseIterable, Identifiable {
    case temple = "temple"
    case bowl = "bowl"
    case chime = "chime"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .temple: return "Temple Bell"
        case .bowl: return "Singing Bowl"
        case .chime: return "Tingsha Chime"
        }
    }

    var fileName: String { rawValue + ".wav" }
}
