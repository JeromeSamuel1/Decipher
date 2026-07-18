import Foundation

enum Verdict: String, Codable {
    case `true`
    case `false`
    case unverified
}

struct ClaimCheck: Identifiable, Codable {
    let id: UUID
    let user: String
    let claim: String
    let verdict: Verdict
    let explanation: String
}

struct DebateConfig {
    var userAName = ""
    var userBName = ""
    var topic = ""
    var userAStance = ""
    var userBStance = ""
}

enum AppPhase {
    case setup
    case debate
    case results
}
