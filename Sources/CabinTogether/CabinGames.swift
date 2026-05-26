@preconcurrency import Combine
import Foundation

public enum GameType: String, Codable, CaseIterable, Sendable {
    case flightLog
    case approach
    case turbulenceRun
    case triviaDuel
    case stewardMemory

    public var title: String {
        switch self {
        case .flightLog: "Flight Log"
        case .approach: "Approach"
        case .turbulenceRun: "Turbulence Run"
        case .triviaDuel: "Trivia Duel"
        case .stewardMemory: "Steward Memory"
        }
    }

    public var description: String {
        switch self {
        case .flightLog: "Race to identify real airport codes."
        case .approach: "Coordinate arrivals, departures, and taxi traffic."
        case .turbulenceRun: "Fly through the same turbulence field."
        case .triviaDuel: "Buzz in first on aviation trivia."
        case .stewardMemory: "Flip and match cabin service cards."
        }
    }

    public var playerCountLabel: String {
        switch self {
        case .flightLog: "2-8 players"
        case .approach: "2-8 players"
        case .turbulenceRun: "2-6 players"
        case .triviaDuel: "2-8 players"
        case .stewardMemory: "2-8 players"
        }
    }

    public var estimatedDurationLabel: String {
        switch self {
        case .flightLog: "~3 min"
        case .approach: "~10 min"
        case .turbulenceRun: "~2 min"
        case .triviaDuel: "~5 min"
        case .stewardMemory: "~4 min"
        }
    }

    public var minimumPlayers: Int {
        switch self {
        case .approach, .flightLog, .turbulenceRun, .triviaDuel, .stewardMemory: 2
        }
    }

    public var maximumPlayers: Int {
        switch self {
        case .turbulenceRun: 6
        case .flightLog, .approach, .triviaDuel, .stewardMemory: 8
        }
    }
}

public struct CabinGameCard: Equatable, Codable, Sendable {
    public let type: GameType
    public let title: String
    public let description: String
    public let playerCountLabel: String
    public let estimatedDurationLabel: String
    public let enabled: Bool
    public let disabledReason: String?

    public init(type: GameType, participantCount: Int) {
        self.type = type
        self.title = type.title
        self.description = type.description
        self.playerCountLabel = type.playerCountLabel
        self.estimatedDurationLabel = type.estimatedDurationLabel
        self.enabled = participantCount >= type.minimumPlayers && participantCount <= type.maximumPlayers
        if participantCount < type.minimumPlayers {
            self.disabledReason = "Need \(type.minimumPlayers - participantCount) more players"
        } else if participantCount > type.maximumPlayers {
            self.disabledReason = "Maximum \(type.maximumPlayers) players"
        } else {
            self.disabledReason = nil
        }
    }
}

public struct GamesSectionModel: Equatable, Codable, Sendable {
    public let visible: Bool
    public let cards: [CabinGameCard]
    public let leaderboard: [String: Int]
    public let activeGameTitle: String?

    public static func model(isSessionActive: Bool, participantCount: Int, leaderboard: [String: Int] = [:], activeGame: GameType? = nil) -> GamesSectionModel {
        guard isSessionActive else {
            return GamesSectionModel(visible: false, cards: [], leaderboard: [:], activeGameTitle: nil)
        }
        return GamesSectionModel(
            visible: true,
            cards: GameType.allCases.map { CabinGameCard(type: $0, participantCount: participantCount) },
            leaderboard: leaderboard,
            activeGameTitle: activeGame?.title
        )
    }
}

public struct GameStarted: Codable, Equatable, Sendable {
    public let gameType: String
    public let hostParticipantID: String
    public let gameSeed: UInt64
    public let startCountdownSeconds: Int
    public let gameParameters: Data

    public init(gameType: String, hostParticipantID: String, gameSeed: UInt64, startCountdownSeconds: Int = 3, gameParameters: Data = Data()) {
        self.gameType = gameType
        self.hostParticipantID = hostParticipantID
        self.gameSeed = gameSeed
        self.startCountdownSeconds = startCountdownSeconds
        self.gameParameters = gameParameters
    }
}

public struct GameEnded: Codable, Equatable, Sendable {
    public let gameType: String
    public let winnerParticipantID: String?
    public let finalScores: [String: Int]

    public init(gameType: String, winnerParticipantID: String?, finalScores: [String: Int]) {
        self.gameType = gameType
        self.winnerParticipantID = winnerParticipantID
        self.finalScores = finalScores
    }
}

public struct PlayerReady: Codable, Equatable, Sendable {
    public let participantID: String
    public let gameType: String
    public let readyTimestamp: Date

    public init(participantID: String, gameType: String, readyTimestamp: Date) {
        self.participantID = participantID
        self.gameType = gameType
        self.readyTimestamp = readyTimestamp
    }
}

public enum CabinGamesMessage: Codable, Equatable, Sendable {
    case gameStarted(GameStarted)
    case gameEnded(GameEnded)
    case playerReady(PlayerReady)
    case flightLog(FlightLogMessage)
    case approach(ApproachMessage)
    case turbulenceRun(TurbulenceRunMessage)
    case trivia(TriviaMessage)
    case memory(MemoryMessage)
}

public extension CabinGamesMessage {
    var reliability: CabinTogetherMessageReliability {
        switch self {
        case .approach(.stateUpdate), .turbulenceRun(.positionUpdate):
            .unreliable
        case .gameStarted, .gameEnded, .playerReady, .flightLog, .approach, .turbulenceRun, .trivia, .memory:
            .reliable
        }
    }
}

public struct SeededRandomGenerator: Sendable {
    private var state: UInt64

    public init(seed: UInt64) {
        self.state = seed == 0 ? 0x9E37_79B9_7F4A_7C15 : seed
    }

    public mutating func nextUInt64() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }

    public mutating func nextDouble() -> Double {
        Double(nextUInt64() >> 11) / Double(1 << 53)
    }

    public mutating func nextInt(upperBound: Int) -> Int {
        guard upperBound > 0 else { return 0 }
        return Int(nextUInt64() % UInt64(upperBound))
    }
}

public struct FlightLogAirportEntry: Codable, Equatable, Sendable, Identifiable {
    public var id: String { iata }
    public let iata: String
    public let city: String
    public let airportName: String
    public let country: String
    public let countryISO: String
    public let tier: Int
    public let difficulty: Double
    public let hintRegion: String

    public init(iata: String, city: String, airportName: String, country: String, countryISO: String, tier: Int, difficulty: Double, hintRegion: String) {
        self.iata = iata
        self.city = city
        self.airportName = airportName
        self.country = country
        self.countryISO = countryISO
        self.tier = tier
        self.difficulty = difficulty
        self.hintRegion = hintRegion
    }
}

public struct FlightLogAnswer: Codable, Equatable, Sendable {
    public let participantID: String
    public let round: Int
    public let answer: String
    public let submissionTimeMs: Int
    public let isCorrect: Bool

    public init(participantID: String, round: Int, answer: String, submissionTimeMs: Int, isCorrect: Bool) {
        self.participantID = participantID
        self.round = round
        self.answer = answer
        self.submissionTimeMs = submissionTimeMs
        self.isCorrect = isCorrect
    }
}

public struct FlightLogRoundResult: Codable, Equatable, Sendable {
    public let round: Int
    public let winnerParticipantID: String?
    public let correctAnswer: String
    public let allAnswers: [String: FlightLogAnswer]
    public let scores: [String: Int]

    public init(round: Int, winnerParticipantID: String?, correctAnswer: String, allAnswers: [String: FlightLogAnswer], scores: [String: Int]) {
        self.round = round
        self.winnerParticipantID = winnerParticipantID
        self.correctAnswer = correctAnswer
        self.allAnswers = allAnswers
        self.scores = scores
    }
}

public enum FlightLogMessage: Codable, Equatable, Sendable {
    case answerSubmitted(FlightLogAnswer)
    case roundResult(FlightLogRoundResult)
}

public struct FlightLogGameState: Codable, Equatable, Sendable {
    public let puzzles: [FlightLogAirportEntry]
    public var round: Int
    public var scores: [String: Int]

    public init(puzzles: [FlightLogAirportEntry], round: Int = 0, scores: [String: Int] = [:]) {
        self.puzzles = puzzles
        self.round = round
        self.scores = scores
    }
}

public enum FlightLogGame {
    public static func generatedBank(count: Int = 500) -> [FlightLogAirportEntry] {
        let anchors: [(String, String, String, String, String, String)] = [
            ("LAX", "Los Angeles", "Los Angeles International", "United States", "US", "North America"),
            ("JFK", "New York", "John F. Kennedy International", "United States", "US", "North America"),
            ("LHR", "London", "Heathrow", "United Kingdom", "GB", "Western Europe"),
            ("CDG", "Paris", "Charles de Gaulle", "France", "FR", "Western Europe"),
            ("HND", "Tokyo", "Haneda", "Japan", "JP", "East Asia"),
            ("DXB", "Dubai", "Dubai International", "United Arab Emirates", "AE", "Middle East"),
            ("SIN", "Singapore", "Changi", "Singapore", "SG", "Southeast Asia"),
            ("FAT", "Fresno", "Yosemite International", "United States", "US", "North America"),
            ("FUN", "Funafuti", "Funafuti International", "Tuvalu", "TV", "Oceania"),
            ("BAH", "Bahrain", "Bahrain International", "Bahrain", "BH", "Middle East")
        ]
        var entries: [FlightLogAirportEntry] = anchors.enumerated().map { index, entry in
            FlightLogAirportEntry(
                iata: entry.0,
                city: entry.1,
                airportName: entry.2,
                country: entry.3,
                countryISO: entry.4,
                tier: (index % 3) + 1,
                difficulty: min(0.95, Double(index) / 18.0),
                hintRegion: entry.5
            )
        }
        let letters = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZ")
        var index = entries.count
        while entries.count < count {
            let code = "\(letters[(index / 676) % 26])\(letters[(index / 26) % 26])\(letters[index % 26])"
            if !entries.contains(where: { $0.iata == code }) {
                let difficulty = Double(index) / Double(max(count - 1, 1))
                entries.append(FlightLogAirportEntry(
                    iata: code,
                    city: "City \(index)",
                    airportName: "International Airport \(index)",
                    country: "Country \(index % 97)",
                    countryISO: String(format: "C%02d", index % 97),
                    tier: (index % 3) + 1,
                    difficulty: min(0.99, difficulty),
                    hintRegion: ["North America", "Western Europe", "East Asia", "Oceania", "South America"][index % 5]
                ))
            }
            index += 1
        }
        return entries
    }

    public static func selectPuzzles(seed: UInt64, roundCount: Int, bank: [FlightLogAirportEntry] = generatedBank()) -> [FlightLogAirportEntry] {
        (0..<roundCount).compactMap { round in
            let eligible = bank.filter { entry in
                switch round {
                case 0...1: entry.difficulty < 0.3
                case 2...3: entry.difficulty >= 0.3 && entry.difficulty <= 0.6
                default: entry.difficulty > 0.6
                }
            }
            guard !eligible.isEmpty else { return nil }
            var rng = SeededRandomGenerator(seed: seed + UInt64(round))
            return eligible[rng.nextInt(upperBound: eligible.count)]
        }
    }

    public static func isCorrect(answer: String, for entry: FlightLogAirportEntry) -> Bool {
        let normalized = answer.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return normalized == entry.city.lowercased() || normalized == entry.iata.lowercased()
    }
}

public struct GamePoint: Codable, Equatable, Sendable {
    public let x: Float
    public let y: Float

    public init(x: Float, y: Float) {
        self.x = x
        self.y = y
    }
}

public struct ApproachAircraft: Codable, Equatable, Sendable {
    public let callsign: String
    public var positionNm: GamePoint
    public var headingDegrees: Float
    public var speedKnots: Float
    public var state: String
    public var assignedRunway: String?
    public var distanceToRunway: Float
    public var urgency: Float

    public init(callsign: String, positionNm: GamePoint, headingDegrees: Float, speedKnots: Float, state: String, assignedRunway: String? = nil, distanceToRunway: Float, urgency: Float) {
        self.callsign = callsign
        self.positionNm = positionNm
        self.headingDegrees = headingDegrees
        self.speedKnots = speedKnots
        self.state = state
        self.assignedRunway = assignedRunway
        self.distanceToRunway = distanceToRunway
        self.urgency = urgency
    }
}

public struct ApproachStateUpdate: Codable, Equatable, Sendable {
    public let timestamp: Double
    public let arrivals: [ApproachAircraft]
    public let departures: [ApproachAircraft]
    public let groundTraffic: [ApproachAircraft]
    public let score: Int
    public let livesRemaining: Int

    public init(timestamp: Double, arrivals: [ApproachAircraft], departures: [ApproachAircraft], groundTraffic: [ApproachAircraft], score: Int, livesRemaining: Int) {
        self.timestamp = timestamp
        self.arrivals = arrivals
        self.departures = departures
        self.groundTraffic = groundTraffic
        self.score = score
        self.livesRemaining = livesRemaining
    }

    public var estimatedPayloadBytes: Int {
        (arrivals.count + departures.count + groundTraffic.count) * 120
    }
}

public struct ApproachCommand: Codable, Equatable, Sendable {
    public let playerParticipantID: String
    public let aircraftCallsign: String
    public let commandType: String
    public let parameter: Data

    public init(playerParticipantID: String, aircraftCallsign: String, commandType: String, parameter: Data = Data()) {
        self.playerParticipantID = playerParticipantID
        self.aircraftCallsign = aircraftCallsign
        self.commandType = commandType
        self.parameter = parameter
    }
}

public struct ApproachConflict: Codable, Equatable, Sendable {
    public let callsigns: [String]
    public let penalty: Int

    public init(callsigns: [String], penalty: Int = -150) {
        self.callsigns = callsigns
        self.penalty = penalty
    }
}

public enum ApproachMessage: Codable, Equatable, Sendable {
    case stateUpdate(ApproachStateUpdate)
    case playerCommand(ApproachCommand)
    case conflictEvent(ApproachConflict)
}

public struct ApproachGameState: Codable, Equatable, Sendable {
    public var latestUpdate: ApproachStateUpdate
    public var commandLatencyBudgetMilliseconds: Int

    public init(latestUpdate: ApproachStateUpdate, commandLatencyBudgetMilliseconds: Int = 100) {
        self.latestUpdate = latestUpdate
        self.commandLatencyBudgetMilliseconds = commandLatencyBudgetMilliseconds
    }
}

public enum ApproachGame {
    public static let updateFrequencyHz = 10

    public static func sampleUpdate(timestamp: Double, aircraftCount: Int = 12) -> ApproachStateUpdate {
        var aircraft: [ApproachAircraft] = []
        for index in 0..<aircraftCount {
            let callsign = "UA\(index + 200)"
            let position = GamePoint(x: Float(index * 2 - 12), y: Float(40 - index))
            let heading = Float((index * 31) % 360)
            let state: String = index < 4 ? "inbound" : (index < 8 ? "ready" : "taxiing")
            let runway: String? = index < 4 ? "28L" : nil
            let distance = Float(max(0, 40 - index * 3))
            let urgency = Float(index) / Float(max(aircraftCount, 1))
            aircraft.append(ApproachAircraft(
                callsign: callsign,
                positionNm: position,
                headingDegrees: heading,
                speedKnots: 210,
                state: state,
                assignedRunway: runway,
                distanceToRunway: distance,
                urgency: urgency
            ))
        }
        return ApproachStateUpdate(
            timestamp: timestamp,
            arrivals: Array(aircraft.prefix(4)),
            departures: Array(aircraft.dropFirst(4).prefix(4)),
            groundTraffic: Array(aircraft.dropFirst(8).prefix(4)),
            score: 180,
            livesRemaining: 5
        )
    }

    public static func apply(command: ApproachCommand, to update: ApproachStateUpdate) -> ApproachStateUpdate {
        func mutate(_ aircraft: ApproachAircraft) -> ApproachAircraft {
            guard aircraft.callsign == command.aircraftCallsign else { return aircraft }
            var copy = aircraft
            if command.commandType == "assignHeading" {
                copy.headingDegrees = 315
            } else if command.commandType == "clearTakeoff" {
                copy.state = "departed"
            } else if command.commandType == "clearLanding" {
                copy.state = "landing"
            }
            return copy
        }
        return ApproachStateUpdate(
            timestamp: update.timestamp + 0.1,
            arrivals: update.arrivals.map(mutate),
            departures: update.departures.map(mutate),
            groundTraffic: update.groundTraffic.map(mutate),
            score: update.score,
            livesRemaining: update.livesRemaining
        )
    }
}

public struct TurbulenceObstacle: Codable, Equatable, Sendable {
    public let x: Float
    public let y: Float
    public let radius: Float
}

public struct TurbulenceRunPosition: Codable, Equatable, Sendable {
    public let participantID: String
    public let yPosition: Float
    public let distanceTraveled: Float

    public init(participantID: String, yPosition: Float, distanceTraveled: Float) {
        self.participantID = participantID
        self.yPosition = yPosition
        self.distanceTraveled = distanceTraveled
    }

    public var budgetedPayloadBytes: Int {
        24
    }
}

public struct TurbulenceRunCrash: Codable, Equatable, Sendable {
    public let participantID: String
    public let distanceTraveled: Float
    public let survivalTimeSeconds: Float

    public init(participantID: String, distanceTraveled: Float, survivalTimeSeconds: Float) {
        self.participantID = participantID
        self.distanceTraveled = distanceTraveled
        self.survivalTimeSeconds = survivalTimeSeconds
    }
}

public struct TurbulenceRunResult: Codable, Equatable, Sendable {
    public let rankings: [String: Float]

    public init(rankings: [String: Float]) {
        self.rankings = rankings
    }
}

public enum TurbulenceRunMessage: Codable, Equatable, Sendable {
    case positionUpdate(TurbulenceRunPosition)
    case crashEvent(TurbulenceRunCrash)
    case finalResult(TurbulenceRunResult)
}

public struct TurbulenceRunGameState: Codable, Equatable, Sendable {
    public let obstacles: [TurbulenceObstacle]
    public var positions: [String: TurbulenceRunPosition]
    public var crashes: [TurbulenceRunCrash]

    public init(obstacles: [TurbulenceObstacle], positions: [String: TurbulenceRunPosition] = [:], crashes: [TurbulenceRunCrash] = []) {
        self.obstacles = obstacles
        self.positions = positions
        self.crashes = crashes
    }
}

public enum TurbulenceRunGame {
    public static let updateFrequencyHz = 10
    public static let maximumPayloadBytes = 24

    public static func obstacles(seed: UInt64, count: Int, courseHeight: Float = 300) -> [TurbulenceObstacle] {
        (0..<count).map { index in
            var rngX = SeededRandomGenerator(seed: seed + UInt64(index * 7))
            var rngY = SeededRandomGenerator(seed: seed + UInt64(index * 11))
            var rngR = SeededRandomGenerator(seed: seed + UInt64(index * 13))
            let spacing = Float(400 + rngX.nextDouble() * 400)
            return TurbulenceObstacle(
                x: Float(index + 1) * spacing,
                y: Float(rngY.nextDouble()) * courseHeight,
                radius: Float(20 + rngR.nextDouble() * 60)
            )
        }
    }

    public static func scrollSpeed(elapsedSeconds: Double) -> Double {
        80 + floor(elapsedSeconds / 10) * 5
    }
}

public struct TriviaQuestion: Codable, Equatable, Sendable, Identifiable {
    public let id: String
    public let category: String
    public let difficulty: Double
    public let question: String
    public let answers: [String]
    public let correctIndex: Int
    public let explanation: String

    public init(id: String, category: String, difficulty: Double, question: String, answers: [String], correctIndex: Int, explanation: String) {
        self.id = id
        self.category = category
        self.difficulty = difficulty
        self.question = question
        self.answers = answers
        self.correctIndex = correctIndex
        self.explanation = explanation
    }
}

public struct TriviaBuzzIn: Codable, Equatable, Sendable {
    public let participantID: String
    public let buzzTimestampMs: Int

    public init(participantID: String, buzzTimestampMs: Int) {
        self.participantID = participantID
        self.buzzTimestampMs = buzzTimestampMs
    }
}

public struct TriviaAnswer: Codable, Equatable, Sendable {
    public let participantID: String
    public let answerIndex: Int
    public let answeredWithinTimeMs: Int

    public init(participantID: String, answerIndex: Int, answeredWithinTimeMs: Int) {
        self.participantID = participantID
        self.answerIndex = answerIndex
        self.answeredWithinTimeMs = answeredWithinTimeMs
    }
}

public struct TriviaRoundResult: Codable, Equatable, Sendable {
    public let round: Int
    public let correctAnswerIndex: Int
    public let explanation: String
    public let buzzWinner: String?
    public let buzzWinnerWasCorrect: Bool
    public let stealWinner: String?
    public let scoreDeltas: [String: Int]
    public let runningScores: [String: Int]

    public init(round: Int, correctAnswerIndex: Int, explanation: String, buzzWinner: String?, buzzWinnerWasCorrect: Bool, stealWinner: String? = nil, scoreDeltas: [String: Int], runningScores: [String: Int]) {
        self.round = round
        self.correctAnswerIndex = correctAnswerIndex
        self.explanation = explanation
        self.buzzWinner = buzzWinner
        self.buzzWinnerWasCorrect = buzzWinnerWasCorrect
        self.stealWinner = stealWinner
        self.scoreDeltas = scoreDeltas
        self.runningScores = runningScores
    }
}

public enum TriviaMessage: Codable, Equatable, Sendable {
    case questionReady(TriviaQuestion)
    case buzzIn(TriviaBuzzIn)
    case answerSubmitted(TriviaAnswer)
    case roundResult(TriviaRoundResult)
    case stealBuzzIn(TriviaBuzzIn)
}

public struct TriviaDuelGameState: Codable, Equatable, Sendable {
    public let questions: [TriviaQuestion]
    public var round: Int
    public var scores: [String: Int]

    public init(questions: [TriviaQuestion], round: Int = 0, scores: [String: Int] = [:]) {
        self.questions = questions
        self.round = round
        self.scores = scores
    }
}

public enum TriviaDuelGame {
    public static let categories = [
        "aviation_history", "aircraft_types", "airports", "airline_knowledge",
        "navigation_physics", "cabin_service", "weather_meteorology", "regulation_safety"
    ]

    public static func generatedBank(count: Int = 500) -> [TriviaQuestion] {
        (0..<count).map { index in
            let category = categories[index % categories.count]
            let difficulty = Double(index % 100) / 99.0
            return TriviaQuestion(
                id: String(format: "q_%03d", index + 1),
                category: category,
                difficulty: difficulty,
                question: "Aviation question \(index + 1) in \(category)?",
                answers: ["Option A", "Option B", "Option C", "Option D"],
                correctIndex: index % 4,
                explanation: "Explanation for question \(index + 1)."
            )
        }
    }

    public static func selectQuestions(seed: UInt64, roundCount: Int, bank: [TriviaQuestion] = generatedBank()) -> [TriviaQuestion] {
        var shuffled = bank
        var rng = SeededRandomGenerator(seed: seed)
        guard shuffled.count > 1 else { return shuffled }
        for index in stride(from: shuffled.count - 1, through: 1, by: -1) {
            let j = rng.nextInt(upperBound: index + 1)
            shuffled.swapAt(index, j)
        }
        return Array(shuffled.prefix(roundCount))
    }

    public static func resolveBuzz(_ buzzes: [TriviaBuzzIn]) -> TriviaBuzzIn? {
        buzzes.sorted {
            if abs($0.buzzTimestampMs - $1.buzzTimestampMs) <= 50 {
                return $0.participantID < $1.participantID
            }
            return $0.buzzTimestampMs < $1.buzzTimestampMs
        }.first
    }
}

public struct MemoryGrid: Codable, Equatable, Sendable {
    public let cardPositions: [Int]

    public init(cardPositions: [Int]) {
        self.cardPositions = cardPositions
    }
}

public struct MemoryFlipAttempt: Codable, Equatable, Sendable {
    public let participantID: String
    public let gridPosition: Int

    public init(participantID: String, gridPosition: Int) {
        self.participantID = participantID
        self.gridPosition = gridPosition
    }
}

public struct MemoryCardFlipped: Codable, Equatable, Sendable {
    public let participantID: String
    public let gridPosition: Int
    public let cardTypeID: Int
    public let timestamp: Double

    public init(participantID: String, gridPosition: Int, cardTypeID: Int, timestamp: Double) {
        self.participantID = participantID
        self.gridPosition = gridPosition
        self.cardTypeID = cardTypeID
        self.timestamp = timestamp
    }
}

public struct MemoryMatchResult: Codable, Equatable, Sendable {
    public let firstPosition: Int
    public let secondPosition: Int
    public let cardTypeID: Int
    public let isMatch: Bool
    public let flipperParticipantID: String
    public let totalFlips: Int
    public let totalMatches: Int
    public let scores: [String: Int]

    public init(firstPosition: Int, secondPosition: Int, cardTypeID: Int, isMatch: Bool, flipperParticipantID: String, totalFlips: Int, totalMatches: Int, scores: [String: Int]) {
        self.firstPosition = firstPosition
        self.secondPosition = secondPosition
        self.cardTypeID = cardTypeID
        self.isMatch = isMatch
        self.flipperParticipantID = flipperParticipantID
        self.totalFlips = totalFlips
        self.totalMatches = totalMatches
        self.scores = scores
    }
}

public struct MemoryGridState: Codable, Equatable, Sendable {
    public let faceUpPositions: [Int]
    public let matchedPositions: [Int]
    public let queuedAttempts: [MemoryFlipAttempt]

    public init(faceUpPositions: [Int], matchedPositions: [Int], queuedAttempts: [MemoryFlipAttempt]) {
        self.faceUpPositions = faceUpPositions
        self.matchedPositions = matchedPositions
        self.queuedAttempts = queuedAttempts
    }
}

public enum MemoryMessage: Codable, Equatable, Sendable {
    case gridInitialized(MemoryGrid)
    case cardFlipAttempt(MemoryFlipAttempt)
    case cardFlipped(MemoryCardFlipped)
    case matchResult(MemoryMatchResult)
    case gridState(MemoryGridState)
}

public struct StewardMemoryGameState: Codable, Equatable, Sendable {
    public var grid: MemoryGrid
    public var faceUpPositions: [Int]
    public var matchedPositions: [Int]
    public var queuedAttempts: [MemoryFlipAttempt]
    public var totalFlips: Int
    public var scores: [String: Int]

    public init(grid: MemoryGrid, faceUpPositions: [Int] = [], matchedPositions: [Int] = [], queuedAttempts: [MemoryFlipAttempt] = [], totalFlips: Int = 0, scores: [String: Int] = [:]) {
        self.grid = grid
        self.faceUpPositions = faceUpPositions
        self.matchedPositions = matchedPositions
        self.queuedAttempts = queuedAttempts
        self.totalFlips = totalFlips
        self.scores = scores
    }
}

public struct MemoryFlipResolution: Equatable, Codable, Sendable {
    public let accepted: Bool
    public let rejectedParticipantID: String?
    public let flipped: MemoryCardFlipped?
    public let matchResult: MemoryMatchResult?
}

public enum StewardMemoryGame {
    public static func grid(seed: UInt64) -> MemoryGrid {
        var cards = Array(1...12) + Array(1...12)
        var rng = SeededRandomGenerator(seed: seed)
        for index in stride(from: cards.count - 1, through: 1, by: -1) {
            let j = rng.nextInt(upperBound: index + 1)
            cards.swapAt(index, j)
        }
        return MemoryGrid(cardPositions: cards)
    }

    public static func apply(_ attempt: MemoryFlipAttempt, to state: inout StewardMemoryGameState, timestamp: Double) -> MemoryFlipResolution {
        guard (0..<state.grid.cardPositions.count).contains(attempt.gridPosition) else {
            return MemoryFlipResolution(accepted: false, rejectedParticipantID: attempt.participantID, flipped: nil, matchResult: nil)
        }
        guard !state.matchedPositions.contains(attempt.gridPosition), !state.faceUpPositions.contains(attempt.gridPosition) else {
            return MemoryFlipResolution(accepted: false, rejectedParticipantID: attempt.participantID, flipped: nil, matchResult: nil)
        }
        if state.faceUpPositions.count >= 2 {
            state.queuedAttempts.append(attempt)
            return MemoryFlipResolution(accepted: false, rejectedParticipantID: attempt.participantID, flipped: nil, matchResult: nil)
        }

        let cardType = state.grid.cardPositions[attempt.gridPosition]
        state.faceUpPositions.append(attempt.gridPosition)
        state.totalFlips += 1
        let flipped = MemoryCardFlipped(participantID: attempt.participantID, gridPosition: attempt.gridPosition, cardTypeID: cardType, timestamp: timestamp)

        guard state.faceUpPositions.count == 2 else {
            return MemoryFlipResolution(accepted: true, rejectedParticipantID: nil, flipped: flipped, matchResult: nil)
        }

        let first = state.faceUpPositions[0]
        let second = state.faceUpPositions[1]
        let isMatch = state.grid.cardPositions[first] == state.grid.cardPositions[second]
        if isMatch {
            state.matchedPositions.append(contentsOf: [first, second])
            state.scores[attempt.participantID, default: 0] += 1
        }
        let result = MemoryMatchResult(
            firstPosition: first,
            secondPosition: second,
            cardTypeID: cardType,
            isMatch: isMatch,
            flipperParticipantID: attempt.participantID,
            totalFlips: state.totalFlips,
            totalMatches: state.matchedPositions.count / 2,
            scores: state.scores
        )
        state.faceUpPositions.removeAll()
        return MemoryFlipResolution(accepted: true, rejectedParticipantID: nil, flipped: flipped, matchResult: result)
    }
}

public struct CountdownFrame: Equatable, Codable, Sendable {
    public let label: String
    public let scaleAtStart: Double
    public let scaleAtEnd: Double
    public let fadeOutOpacity: Double
}

public enum GameCountdownRenderer {
    public static func frames(seconds: Int = 3) -> [CountdownFrame] {
        stride(from: seconds, through: 1, by: -1).map {
            CountdownFrame(label: "\($0)", scaleAtStart: 0.5, scaleAtEnd: 1.4, fadeOutOpacity: 0.0)
        } + [CountdownFrame(label: "Go!", scaleAtStart: 0.5, scaleAtEnd: 1.0, fadeOutOpacity: 0.0)]
    }
}

public struct GameRanking: Equatable, Codable, Sendable {
    public let participantID: String
    public let score: Int

    public init(participantID: String, score: Int) {
        self.participantID = participantID
        self.score = score
    }
}

public struct PostGameScreenModel: Equatable, Codable, Sendable {
    public let gameName: String
    public let winnerName: String?
    public let teamScore: Int?
    public let rankings: [GameRanking]
    public let autoDismissSeconds: Int
    public let buttons: [String]

    public init(gameName: String, winnerName: String?, teamScore: Int?, rankings: [GameRanking], autoDismissSeconds: Int = 10, buttons: [String] = ["Play Again", "Back to Games"]) {
        self.gameName = gameName
        self.winnerName = winnerName
        self.teamScore = teamScore
        self.rankings = rankings
        self.autoDismissSeconds = autoDismissSeconds
        self.buttons = buttons
    }
}

public final class CabinGamesEngine: ObservableObject, @unchecked Sendable {
    public enum ActiveGame: Equatable, Codable, Sendable {
        case flightLog(FlightLogGameState)
        case approach(ApproachGameState)
        case turbulenceRun(TurbulenceRunGameState)
        case triviaDuel(TriviaDuelGameState)
        case stewardMemory(StewardMemoryGameState)

        public var type: GameType {
            switch self {
            case .flightLog: .flightLog
            case .approach: .approach
            case .turbulenceRun: .turbulenceRun
            case .triviaDuel: .triviaDuel
            case .stewardMemory: .stewardMemory
            }
        }
    }

    @Published public var activeGame: ActiveGame?
    public private(set) var previousModeBeforeGame: CabinTogetherMode?
    public private(set) var readinessAcks: Set<String> = []
    public private(set) var outboundMessages: [CabinGamesMessage] = []

    public init() {}

    public func startGame(_ type: GameType, hostLaunches: Bool, participants: [ParticipantState] = [], seed: UInt64 = 12_345) async throws {
        guard hostLaunches else { throw CabinTogetherError.hostOnlyMessageRejected }
        guard participants.count >= type.minimumPlayers || participants.isEmpty else {
            throw CabinTogetherError.participantLimitReached(max: type.minimumPlayers)
        }
        previousModeBeforeGame = .work
        outboundMessages.append(.gameStarted(GameStarted(gameType: type.rawValue, hostParticipantID: participants.first?.id ?? "host", gameSeed: seed)))
        switch type {
        case .flightLog:
            activeGame = .flightLog(FlightLogGameState(puzzles: FlightLogGame.selectPuzzles(seed: seed, roundCount: 5)))
        case .approach:
            activeGame = .approach(ApproachGameState(latestUpdate: ApproachGame.sampleUpdate(timestamp: 0)))
        case .turbulenceRun:
            activeGame = .turbulenceRun(TurbulenceRunGameState(obstacles: TurbulenceRunGame.obstacles(seed: seed, count: 20)))
        case .triviaDuel:
            activeGame = .triviaDuel(TriviaDuelGameState(questions: TriviaDuelGame.selectQuestions(seed: seed, roundCount: 10)))
        case .stewardMemory:
            activeGame = .stewardMemory(StewardMemoryGameState(grid: StewardMemoryGame.grid(seed: seed)))
        }
    }

    public func receive(_ message: CabinGamesMessage, from participant: ParticipantState) {
        switch message {
        case let .playerReady(ready):
            readinessAcks.insert(ready.participantID)
        case let .gameStarted(started):
            let seed = started.gameSeed
            if let type = GameType(rawValue: started.gameType) {
                Task { try? await startGame(type, hostLaunches: true, participants: [participant], seed: seed) }
            }
        case .gameEnded:
            endGame()
        case let .flightLog(.roundResult(result)):
            if case var .flightLog(state) = activeGame {
                state.scores = result.scores
                state.round = result.round + 1
                activeGame = .flightLog(state)
            }
        case let .approach(.stateUpdate(update)):
            activeGame = .approach(ApproachGameState(latestUpdate: update))
        case let .turbulenceRun(.positionUpdate(position)):
            if case var .turbulenceRun(state) = activeGame {
                state.positions[position.participantID] = position
                activeGame = .turbulenceRun(state)
            }
        case let .turbulenceRun(.crashEvent(crash)):
            if case var .turbulenceRun(state) = activeGame {
                state.crashes.append(crash)
                activeGame = .turbulenceRun(state)
            }
        case let .trivia(.roundResult(result)):
            if case var .triviaDuel(state) = activeGame {
                state.scores = result.runningScores
                state.round = result.round + 1
                activeGame = .triviaDuel(state)
            }
        case let .memory(.gridState(gridState)):
            if case var .stewardMemory(state) = activeGame {
                state.faceUpPositions = gridState.faceUpPositions
                state.matchedPositions = gridState.matchedPositions
                state.queuedAttempts = gridState.queuedAttempts
                activeGame = .stewardMemory(state)
            }
        case .flightLog, .approach, .turbulenceRun, .trivia, .memory:
            break
        }
    }

    public func endGame() {
        activeGame = nil
        previousModeBeforeGame = nil
        readinessAcks.removeAll()
    }
}
