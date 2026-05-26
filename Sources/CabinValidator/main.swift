import CabinTogether
import Foundation

struct ValidationCheck: Codable {
    let name: String
    let status: String
    let detail: String
}

struct ValidationReport: Codable {
    let schemaVersion: String
    let generatedAt: String
    let packageRoot: String
    let overallStatus: String
    let checks: [ValidationCheck]
}

let fileManager = FileManager.default
let rootPath = ProcessInfo.processInfo.environment["CABIN_VALIDATOR_ROOT"]
    ?? fileManager.currentDirectoryPath
let root = URL(fileURLWithPath: rootPath, isDirectory: true)

var checks: [ValidationCheck] = []

@MainActor
func addCheck(_ name: String, _ passed: Bool, _ detail: String) {
    checks.append(ValidationCheck(name: name, status: passed ? "PASS" : "FAIL", detail: detail))
}

@MainActor
func exists(_ relativePath: String) -> Bool {
    fileManager.fileExists(atPath: root.appendingPathComponent(relativePath).path)
}

let requiredFiles = [
    "Package.swift",
    "LICENSE",
    "README.md",
    "SECURITY.md",
    "CONTRIBUTING.md",
    "GOVERNANCE.md",
    "ROADMAP.md",
    "RELEASE_CHECKLIST.md",
    "THIRD_PARTY_NOTICES.md",
    "docs/privacy.md",
    "docs/provenance.md",
    "Sources/CabinTogether/CabinTogether.swift",
    "Sources/CabinTogether/CabinGames.swift"
]

for path in requiredFiles {
    addCheck("required-file:\(path)", exists(path), path)
}

let solo = GamesSectionModel.model(isSessionActive: true, participantCount: 1)
let pair = GamesSectionModel.model(isSessionActive: true, participantCount: 2)
addCheck(
    "cabin-together-game-gating",
    solo.cards.allSatisfy { $0.enabled == false } && pair.cards.allSatisfy { $0.enabled },
    "Solo sessions disable shared game cards; two-person sessions enable them."
)

let lower = SeatPosition(column: "b", row: 2)
let earlier = SeatPosition(column: "A", row: 2)
addCheck(
    "seat-position-normalization",
    lower.column == "B" && earlier < lower,
    "Seat columns normalize to uppercase and sort by row then column."
)

var firstGenerator = SeededRandomGenerator(seed: 42)
var secondGenerator = SeededRandomGenerator(seed: 42)
let firstValues = (0..<8).map { _ in firstGenerator.nextUInt64() }
let secondValues = (0..<8).map { _ in secondGenerator.nextUInt64() }
addCheck(
    "seeded-random-determinism",
    firstValues == secondValues,
    "Seeded random output is deterministic for identical seeds."
)

let overallStatus = checks.allSatisfy { $0.status == "PASS" } ? "PASS" : "FAIL"
let report = ValidationReport(
    schemaVersion: "0.1.0",
    generatedAt: ISO8601DateFormatter().string(from: Date()),
    packageRoot: root.path,
    overallStatus: overallStatus,
    checks: checks
)

let data = try JSONEncoder.pretty.encode(report)
if CommandLine.arguments.contains("--json") {
    FileHandle.standardOutput.write(data)
    FileHandle.standardOutput.write(Data("\n".utf8))
} else {
    print("CabinValidator public draft: \(overallStatus)")
    for check in checks {
        print("[\(check.status)] \(check.name) - \(check.detail)")
    }
}

exit(overallStatus == "PASS" ? 0 : 1)

extension JSONEncoder {
    static var pretty: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return encoder
    }
}
