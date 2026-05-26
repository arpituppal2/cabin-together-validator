@preconcurrency import Combine
import Foundation

public struct FlightSession: Codable, Equatable, Sendable {
    public let sessionID: String
    public let originIATA: String
    public let destinationIATA: String
    public let routeDistanceNm: Double
    public let departureDateUTC: Date
    public let elapsedSeconds: Double
    public let turbulenceSeed: UInt64?
    public let mealServiceTimingsMinutes: [Double]
    public let localSeat: SeatPosition
    public let cabinReadinessApproved: Bool

    public init(
        sessionID: String,
        originIATA: String,
        destinationIATA: String,
        routeDistanceNm: Double,
        departureDateUTC: Date,
        elapsedSeconds: Double = 0,
        turbulenceSeed: UInt64? = nil,
        mealServiceTimingsMinutes: [Double] = [],
        localSeat: SeatPosition = SeatPosition(column: "A", row: 1),
        cabinReadinessApproved: Bool = false
    ) {
        self.sessionID = sessionID
        self.originIATA = originIATA
        self.destinationIATA = destinationIATA
        self.routeDistanceNm = routeDistanceNm
        self.departureDateUTC = departureDateUTC
        self.elapsedSeconds = elapsedSeconds
        self.turbulenceSeed = turbulenceSeed
        self.mealServiceTimingsMinutes = mealServiceTimingsMinutes
        self.localSeat = localSeat
        self.cabinReadinessApproved = cabinReadinessApproved
    }
}

public struct SeatPosition: Hashable, Codable, Sendable, Comparable {
    public let column: String
    public let row: Int

    public init(column: String, row: Int) {
        self.column = column.uppercased()
        self.row = row
    }

    public var identifier: String {
        "\(row)\(column)"
    }

    public static func < (lhs: SeatPosition, rhs: SeatPosition) -> Bool {
        if lhs.row == rhs.row {
            return lhs.column < rhs.column
        }
        return lhs.row < rhs.row
    }
}

public enum CabinTogetherMode: String, Codable, CaseIterable, Sendable {
    case work
    case breakMode
    case zen

    public var displayName: String {
        switch self {
        case .work: "Work"
        case .breakMode: "Break"
        case .zen: "Zen"
        }
    }
}

public struct CabinTogetherActivity: Codable, Equatable, Sendable {
    public static let activityIdentifier = "com.cabin.together.inflight"

    public struct ContentType: Codable, Equatable, Sendable {
        public let originIATA: String
        public let destinationIATA: String
        public let routeDistanceNm: Double
        public let departureDateUTC: Date
        public let turbulenceSeed: UInt64
        public let mealServiceTimingsMinutes: [Double]
        public let maxParticipants: Int
        public let sessionVersion: Int
        public let inviteElapsedSeconds: Double

        public init(
            originIATA: String,
            destinationIATA: String,
            routeDistanceNm: Double,
            departureDateUTC: Date,
            turbulenceSeed: UInt64,
            mealServiceTimingsMinutes: [Double],
            maxParticipants: Int = 8,
            sessionVersion: Int = 1,
            inviteElapsedSeconds: Double = 0
        ) {
            self.originIATA = originIATA
            self.destinationIATA = destinationIATA
            self.routeDistanceNm = routeDistanceNm
            self.departureDateUTC = departureDateUTC
            self.turbulenceSeed = turbulenceSeed
            self.mealServiceTimingsMinutes = mealServiceTimingsMinutes
            self.maxParticipants = maxParticipants
            self.sessionVersion = sessionVersion
            self.inviteElapsedSeconds = inviteElapsedSeconds
        }
    }

    public let content: ContentType

    public init(content: ContentType) {
        self.content = content
    }

    public var title: String {
        "\(content.originIATA) -> \(content.destinationIATA) · Cabin Together"
    }

    public var subtitle: String {
        "A shared focus flight"
    }
}

public struct ParticipantState: Codable, Equatable, Sendable, Identifiable {
    public let id: String
    public var displayName: String
    public var seatPosition: SeatPosition
    public var avatarColorHex: String
    public var mode: CabinTogetherMode
    public var wellnessScore: Double?
    public var joinOrder: Int
    public var isHost: Bool
    public var isSpeaking: Bool
    public var isMuted: Bool

    public init(
        id: String,
        displayName: String,
        seatPosition: SeatPosition,
        avatarColorHex: String,
        mode: CabinTogetherMode = .work,
        wellnessScore: Double? = nil,
        joinOrder: Int,
        isHost: Bool = false,
        isSpeaking: Bool = false,
        isMuted: Bool = false
    ) {
        self.id = id
        self.displayName = displayName
        self.seatPosition = seatPosition
        self.avatarColorHex = avatarColorHex
        self.mode = mode
        self.wellnessScore = wellnessScore
        self.joinOrder = joinOrder
        self.isHost = isHost
        self.isSpeaking = isSpeaking
        self.isMuted = isMuted
    }
}

public struct CabinTogetherSession: Codable, Equatable, Sendable, Identifiable {
    public let id: String
    public var activity: CabinTogetherActivity
    public var localParticipantID: String
    public var hostParticipantID: String
    public var participants: [ParticipantState]
    public var startedAt: Date

    public init(
        id: String,
        activity: CabinTogetherActivity,
        localParticipantID: String,
        hostParticipantID: String,
        participants: [ParticipantState],
        startedAt: Date = Date()
    ) {
        self.id = id
        self.activity = activity
        self.localParticipantID = localParticipantID
        self.hostParticipantID = hostParticipantID
        self.participants = participants
        self.startedAt = startedAt
    }
}

public enum CabinTogetherError: Error, Equatable, Sendable {
    case groupSessionUnavailable
    case participantLimitReached(max: Int)
    case seatAlreadyOccupied(SeatPosition)
    case sessionNotActive
    case microphonePermissionDenied
    case messageTooLong(limit: Int)
    case emptyMessage
    case hostOnlyMessageRejected
    case readinessGateNotApproved
}

public struct HostHeartbeat: Codable, Equatable, Sendable {
    public let elapsedSeconds: Double
    public let flightPhase: String
    public let currentAltitudeFeet: Int
    public let turbulenceIntensityNow: Int
    public let timestamp: Date

    public init(elapsedSeconds: Double, flightPhase: String, currentAltitudeFeet: Int, turbulenceIntensityNow: Int, timestamp: Date) {
        self.elapsedSeconds = elapsedSeconds
        self.flightPhase = flightPhase
        self.currentAltitudeFeet = currentAltitudeFeet
        self.turbulenceIntensityNow = turbulenceIntensityNow
        self.timestamp = timestamp
    }
}

public struct ParticipantJoined: Codable, Equatable, Sendable {
    public let participantID: String
    public let displayName: String
    public let seatColumn: String
    public let seatRow: Int
    public let avatarColorHex: String
    public let turnCredentials: TURNCredentials?

    public init(participantID: String, displayName: String, seatColumn: String, seatRow: Int, avatarColorHex: String, turnCredentials: TURNCredentials? = nil) {
        self.participantID = participantID
        self.displayName = displayName
        self.seatColumn = seatColumn
        self.seatRow = seatRow
        self.avatarColorHex = avatarColorHex
        self.turnCredentials = turnCredentials
    }
}

public struct ParticipantLeft: Codable, Equatable, Sendable {
    public let participantID: String

    public init(participantID: String) {
        self.participantID = participantID
    }
}

public struct SeatClaimed: Codable, Equatable, Sendable {
    public let participantID: String
    public let seatColumn: String
    public let seatRow: Int

    public init(participantID: String, seatColumn: String, seatRow: Int) {
        self.participantID = participantID
        self.seatColumn = seatColumn
        self.seatRow = seatRow
    }
}

public struct ModeChanged: Codable, Equatable, Sendable {
    public let participantID: String
    public let newMode: String
    public let timestamp: Date

    public init(participantID: String, newMode: String, timestamp: Date) {
        self.participantID = participantID
        self.newMode = newMode
        self.timestamp = timestamp
    }
}

public struct TurbulenceEvent: Codable, Equatable, Sendable {
    public let intensity: Int
    public let durationSeconds: Double
    public let elapsedSecondsAtStart: Double

    public init(intensity: Int, durationSeconds: Double, elapsedSecondsAtStart: Double) {
        self.intensity = intensity
        self.durationSeconds = durationSeconds
        self.elapsedSecondsAtStart = elapsedSecondsAtStart
    }
}

public struct GoAroundEvent: Codable, Equatable, Sendable {
    public let elapsedSecondsAtStart: Double
    public let reason: String

    public init(elapsedSecondsAtStart: Double, reason: String) {
        self.elapsedSecondsAtStart = elapsedSecondsAtStart
        self.reason = reason
    }
}

public struct MealServiceEvent: Codable, Equatable, Sendable {
    public let courseIndex: Int
    public let courseName: String
    public let elapsedSecondsAtStart: Double

    public init(courseIndex: Int, courseName: String, elapsedSecondsAtStart: Double) {
        self.courseIndex = courseIndex
        self.courseName = courseName
        self.elapsedSecondsAtStart = elapsedSecondsAtStart
    }
}

public struct WellnessUpdate: Codable, Equatable, Sendable {
    public let participantID: String
    public let wellnessScore: Double

    public init(participantID: String, wellnessScore: Double) {
        self.participantID = participantID
        self.wellnessScore = wellnessScore
    }
}

public struct BreakSuggestionAck: Codable, Equatable, Sendable {
    public let participantID: String
    public let suggestionID: String
    public let accepted: Bool

    public init(participantID: String, suggestionID: String, accepted: Bool) {
        self.participantID = participantID
        self.suggestionID = suggestionID
        self.accepted = accepted
    }
}

public struct TypingIndicator: Codable, Equatable, Sendable {
    public let participantID: String
    public let seatIdentifier: String
    public let timestamp: Date

    public init(participantID: String, seatIdentifier: String, timestamp: Date) {
        self.participantID = participantID
        self.seatIdentifier = seatIdentifier
        self.timestamp = timestamp
    }
}

public struct WebRTCSignaling: Codable, Equatable, Sendable {
    public enum SignalingType: String, Codable, Sendable {
        case offer
        case answer
        case iceCandidate
    }

    public let type: SignalingType
    public let fromParticipantID: String
    public let toParticipantID: String
    public let payload: String

    public init(type: SignalingType, fromParticipantID: String, toParticipantID: String, payload: String) {
        self.type = type
        self.fromParticipantID = fromParticipantID
        self.toParticipantID = toParticipantID
        self.payload = payload
    }
}

public struct TURNCredentials: Codable, Equatable, Sendable {
    public let username: String
    public let password: String
    public let serverURL: String
    public let expiresAt: Date

    public init(username: String, password: String, serverURL: String, expiresAt: Date) {
        self.username = username
        self.password = password
        self.serverURL = serverURL
        self.expiresAt = expiresAt
    }
}

public struct IFETextMessageBroadcast: Codable, Equatable, Sendable {
    public let messageID: String
    public let senderParticipantID: String
    public let senderDisplayName: String
    public let senderSeatIdentifier: String
    public let text: String
    public let timestamp: Date
    public let isSystemMessage: Bool
    public let replyToMessageID: String?

    public init(messageID: String, senderParticipantID: String, senderDisplayName: String, senderSeatIdentifier: String, text: String, timestamp: Date, isSystemMessage: Bool, replyToMessageID: String? = nil) {
        self.messageID = messageID
        self.senderParticipantID = senderParticipantID
        self.senderDisplayName = senderDisplayName
        self.senderSeatIdentifier = senderSeatIdentifier
        self.text = text
        self.timestamp = timestamp
        self.isSystemMessage = isSystemMessage
        self.replyToMessageID = replyToMessageID
    }
}

public enum CabinTogetherMessage: Codable, Equatable, Sendable {
    case hostHeartbeat(HostHeartbeat)
    case participantJoined(ParticipantJoined)
    case participantLeft(ParticipantLeft)
    case seatClaimed(SeatClaimed)
    case modeChanged(ModeChanged)
    case turbulenceEvent(TurbulenceEvent)
    case goAroundEvent(GoAroundEvent)
    case mealServiceEvent(MealServiceEvent)
    case wellnessScoreUpdate(WellnessUpdate)
    case breakSuggestionAck(BreakSuggestionAck)
    case typingIndicator(TypingIndicator)
    case webRTCSignaling(WebRTCSignaling)
    case iFETextMessage(IFETextMessageBroadcast)
    case participantRemoved(participantID: String)
    case speakingState(participantID: String, isSpeaking: Bool)
}

public enum CabinTogetherMessageReliability: String, Codable, Sendable {
    case reliable
    case unreliable
}

public extension CabinTogetherMessage {
    var reliability: CabinTogetherMessageReliability {
        switch self {
        case .wellnessScoreUpdate, .typingIndicator:
            .unreliable
        case .hostHeartbeat, .participantJoined, .participantLeft, .seatClaimed, .modeChanged, .turbulenceEvent, .goAroundEvent, .mealServiceEvent, .breakSuggestionAck, .webRTCSignaling, .iFETextMessage, .participantRemoved, .speakingState:
            .reliable
        }
    }

    var isHostOnly: Bool {
        switch self {
        case .turbulenceEvent, .goAroundEvent, .mealServiceEvent:
            true
        case .hostHeartbeat, .participantJoined, .participantLeft, .seatClaimed, .modeChanged, .wellnessScoreUpdate, .breakSuggestionAck, .typingIndicator, .webRTCSignaling, .iFETextMessage, .participantRemoved, .speakingState:
            false
        }
    }
}

public struct TimerSyncCorrection: Equatable, Codable, Sendable {
    public enum Strategy: String, Codable, Sendable {
        case none
        case runAtOnePointOne
        case jumpWithBadge
    }

    public let deltaSeconds: Double
    public let strategy: Strategy
    public let playbackRate: Double
    public let badgeText: String?

    public init(deltaSeconds: Double, strategy: Strategy, playbackRate: Double, badgeText: String?) {
        self.deltaSeconds = deltaSeconds
        self.strategy = strategy
        self.playbackRate = playbackRate
        self.badgeText = badgeText
    }
}

public enum HostTimerSynchronizer {
    public static func correction(localElapsedSeconds: Double, hostElapsedSeconds: Double) -> TimerSyncCorrection {
        let delta = hostElapsedSeconds - localElapsedSeconds
        let absolute = abs(delta)
        if absolute < 5 {
            return TimerSyncCorrection(deltaSeconds: delta, strategy: .none, playbackRate: 1.0, badgeText: nil)
        }
        if absolute <= 30 {
            return TimerSyncCorrection(deltaSeconds: delta, strategy: .runAtOnePointOne, playbackRate: delta > 0 ? 1.1 : 0.9, badgeText: nil)
        }
        return TimerSyncCorrection(deltaSeconds: delta, strategy: .jumpWithBadge, playbackRate: 1.0, badgeText: "Syncing...")
    }
}

public struct FastJoinScreenModel: Equatable, Codable, Sendable {
    public let hostDisplayName: String
    public let route: String
    public let elapsedTimeLabel: String
    public let selectableSeatColumns: [String]
    public let unavailableSeats: [SeatPosition]

    public init(hostDisplayName: String, route: String, elapsedTimeLabel: String, selectableSeatColumns: [String], unavailableSeats: [SeatPosition]) {
        self.hostDisplayName = hostDisplayName
        self.route = route
        self.elapsedTimeLabel = elapsedTimeLabel
        self.selectableSeatColumns = selectableSeatColumns
        self.unavailableSeats = unavailableSeats
    }
}

public struct FastJoinCatchUpPlan: Equatable, Codable, Sendable {
    public let boardingPlaybackRate: Double
    public let acceleratedBoardingDurationSeconds: Double
    public let initialElapsedSeconds: Double
    public let turbulenceSeed: UInt64
    public let mealServiceTimingsMinutes: [Double]
}

public enum FastJoinCoordinator {
    public static func screenModel(activity: CabinTogetherActivity, hostDisplayName: String, occupiedSeats: [SeatPosition]) -> FastJoinScreenModel {
        FastJoinScreenModel(
            hostDisplayName: hostDisplayName,
            route: "\(activity.content.originIATA) -> \(activity.content.destinationIATA)",
            elapsedTimeLabel: Self.format(seconds: activity.content.inviteElapsedSeconds),
            selectableSeatColumns: ["A", "D", "G", "K"],
            unavailableSeats: occupiedSeats.sorted()
        )
    }

    public static func catchUpPlan(activity: CabinTogetherActivity, acceptedAfterSeconds: Double) -> FastJoinCatchUpPlan {
        let acceleratedBoarding = 8.0
        return FastJoinCatchUpPlan(
            boardingPlaybackRate: 4.0,
            acceleratedBoardingDurationSeconds: acceleratedBoarding,
            initialElapsedSeconds: activity.content.inviteElapsedSeconds + acceptedAfterSeconds + acceleratedBoarding,
            turbulenceSeed: activity.content.turbulenceSeed,
            mealServiceTimingsMinutes: activity.content.mealServiceTimingsMinutes
        )
    }

    private static func format(seconds: Double) -> String {
        let total = Int(seconds)
        return "\(total / 60)m \(total % 60)s in"
    }
}

public struct SeatGlowRenderPlan: Equatable, Codable, Sendable {
    public let seat: SeatPosition
    public let participantID: String
    public let glowColorHex: String
    public let emissionMinimum: Double
    public let emissionMaximum: Double
    public let pulseDurationSeconds: Double
    public let nameplateText: String
    public let nameplateFadeSeconds: Double
    public let modeBadge: String?
    public let opacity: Double
}

public enum SeatPresenceRenderer {
    public static let participantGlowColors: [String] = [
        "4A8FA3",
        "D18F3D",
        "85C773",
        "AD73D1",
        "D16666",
        "6699D1",
        "D1B852"
    ]

    public static func glowColor(joinOrder: Int, localAccentHex: String = "01696F") -> String {
        if joinOrder == 0 {
            return localAccentHex
        }
        return participantGlowColors[(joinOrder - 1) % participantGlowColors.count]
    }

    public static func plans(for participants: [ParticipantState]) -> [SeatGlowRenderPlan] {
        participants.sorted { $0.joinOrder < $1.joinOrder }.map { participant in
            let modeBadge: String?
            let opacity: Double
            let color: String
            switch participant.mode {
            case .work:
                modeBadge = nil
                opacity = 1.0
                color = participant.avatarColorHex
            case .breakMode:
                modeBadge = "teacup"
                opacity = 1.0
                color = "F4A34A"
            case .zen:
                modeBadge = "zen"
                opacity = 0.30
                color = participant.avatarColorHex
            }
            return SeatGlowRenderPlan(
                seat: participant.seatPosition,
                participantID: participant.id,
                glowColorHex: color,
                emissionMinimum: 0.6,
                emissionMaximum: 1.0,
                pulseDurationSeconds: 2.0,
                nameplateText: participant.displayName,
                nameplateFadeSeconds: 10.0,
                modeBadge: modeBadge,
                opacity: opacity
            )
        }
    }
}

public struct SynchronizedEventPlan: Equatable, Codable, Sendable {
    public let eventName: String
    public let startsAtElapsedSeconds: Double
    public let localStartDelaySeconds: Double
    public let ifeHeaderText: String?
    public let cabinShakeAmplitudeCentimeters: Double
    public let systemTextMessage: String?
}

public enum SynchronizedEventCoordinator {
    public static func turbulencePlan(_ event: TurbulenceEvent, localElapsedSeconds: Double) -> SynchronizedEventPlan {
        let amplitudes = [0.0, 0.15, 0.40, 0.90, 1.80, 3.50, 5.00]
        let index = max(0, min(event.intensity, amplitudes.count - 1))
        return SynchronizedEventPlan(
            eventName: "turbulence",
            startsAtElapsedSeconds: event.elapsedSecondsAtStart,
            localStartDelaySeconds: max(0, event.elapsedSecondsAtStart - localElapsedSeconds),
            ifeHeaderText: event.intensity >= 5 ? "FASTEN SEAT BELT" : nil,
            cabinShakeAmplitudeCentimeters: amplitudes[index],
            systemTextMessage: nil
        )
    }

    public static func goAroundPlan(_ event: GoAroundEvent, localElapsedSeconds: Double) -> SynchronizedEventPlan {
        SynchronizedEventPlan(
            eventName: "go_around",
            startsAtElapsedSeconds: event.elapsedSecondsAtStart,
            localStartDelaySeconds: max(0, event.elapsedSecondsAtStart - localElapsedSeconds),
            ifeHeaderText: "GO AROUND - CLIMB INITIATED",
            cabinShakeAmplitudeCentimeters: 0,
            systemTextMessage: "[SYSTEM] Go-around initiated. Second approach in approximately 15 minutes."
        )
    }

    public static func mealServicePlan(_ event: MealServiceEvent, localElapsedSeconds: Double, messageLeadSeconds: Double = 3.0) -> SynchronizedEventPlan {
        SynchronizedEventPlan(
            eventName: "meal_service",
            startsAtElapsedSeconds: event.elapsedSecondsAtStart,
            localStartDelaySeconds: max(0, event.elapsedSecondsAtStart - localElapsedSeconds - messageLeadSeconds),
            ifeHeaderText: "MEAL SERVICE",
            cabinShakeAmplitudeCentimeters: 0,
            systemTextMessage: "[SYSTEM] \(event.courseName) service beginning."
        )
    }
}

public struct Audio3DPoint: Equatable, Codable, Sendable {
    public let x: Float
    public let y: Float
    public let z: Float

    public init(x: Float, y: Float, z: Float) {
        self.x = x
        self.y = y
        self.z = z
    }
}

public struct SpatialAudioParticipantPlan: Equatable, Codable, Sendable {
    public let participantID: String
    public let position: Audio3DPoint
    public let maximumDistance: Float
    public let referenceDistance: Float
    public let rolloffFactor: Float
    public let reverbLevelDecibels: Float
    public let reverbFilterFrequencyHz: Float
    public let perceivedPan: String
}

public enum SpatialVoicePositioner {
    public static let columnOffsets: [String: Float] = ["A": -3.0, "D": -1.0, "G": 1.0, "K": 3.0]
    public static let polarisPitchMeters: Float = 2.032

    public static func point(for remoteSeat: SeatPosition, relativeTo localSeat: SeatPosition) -> Audio3DPoint {
        let dx = (columnOffsets[remoteSeat.column] ?? 0) - (columnOffsets[localSeat.column] ?? 0)
        let dz = Float(remoteSeat.row - localSeat.row) * polarisPitchMeters
        return Audio3DPoint(x: dx, y: 0, z: dz)
    }

    public static func plan(participantID: String, remoteSeat: SeatPosition, localSeat: SeatPosition) -> SpatialAudioParticipantPlan {
        let position = point(for: remoteSeat, relativeTo: localSeat)
        let pan: String
        if position.x < -0.5 {
            pan = "left"
        } else if position.x > 0.5 {
            pan = "right"
        } else {
            pan = "center"
        }
        return SpatialAudioParticipantPlan(
            participantID: participantID,
            position: position,
            maximumDistance: 30.0,
            referenceDistance: 2.0,
            rolloffFactor: 0.8,
            reverbLevelDecibels: -12.0,
            reverbFilterFrequencyHz: 800.0,
            perceivedPan: pan
        )
    }
}

public enum VoiceMode: String, Codable, Sendable {
    case pushToTalk
    case openMic
    case muted
}

public struct VoiceState: Equatable, Codable, Sendable {
    public let participantID: String
    public var mode: VoiceMode
    public var pttActive: Bool
    public var microphonePermissionGranted: Bool
    public var speakingParticipantIDs: [String]

    public init(participantID: String, mode: VoiceMode = .pushToTalk, pttActive: Bool = false, microphonePermissionGranted: Bool = true, speakingParticipantIDs: [String] = []) {
        self.participantID = participantID
        self.mode = mode
        self.pttActive = pttActive
        self.microphonePermissionGranted = microphonePermissionGranted
        self.speakingParticipantIDs = speakingParticipantIDs
    }
}

public struct SpeakingRingPlan: Equatable, Codable, Sendable {
    public let participantID: String
    public let seat: SeatPosition
    public let visible: Bool
    public let torusInnerRadiusMeters: Double
    public let torusRingRadiusMeters: Double
    public let heightMeters: Double
    public let colorHex: String
    public let disappearWithinMilliseconds: Int
}

public final class WebRTCAudioController: @unchecked Sendable {
    public private(set) var voiceState: VoiceState
    public private(set) var peerParticipantIDs: [String] = []
    public let codec = "Opus"
    public let bitrateKbps = 24
    public let sampleRateHz = 48_000
    public let topology = "full-mesh"
    public let stunServers = ["stun:stun.l.google.com:19302"]
    public private(set) var isDeallocatedForIsolation = false

    public init(localParticipantID: String) {
        self.voiceState = VoiceState(participantID: localParticipantID)
    }

    public func addParticipant(_ id: String) {
        if !peerParticipantIDs.contains(id) {
            peerParticipantIDs.append(id)
        }
    }

    public func setMuted(_ muted: Bool) {
        voiceState.mode = muted ? .muted : .pushToTalk
        voiceState.pttActive = false
    }

    public func setPTTActive(_ active: Bool) throws {
        guard voiceState.microphonePermissionGranted else {
            throw CabinTogetherError.microphonePermissionDenied
        }
        voiceState.mode = .pushToTalk
        voiceState.pttActive = active
    }

    public func setOpenMic(_ active: Bool) throws {
        guard voiceState.microphonePermissionGranted else {
            throw CabinTogetherError.microphonePermissionDenied
        }
        voiceState.mode = active ? .openMic : .pushToTalk
        voiceState.pttActive = false
    }

    public func speakingRing(participant: ParticipantState) -> SpeakingRingPlan {
        SpeakingRingPlan(
            participantID: participant.id,
            seat: participant.seatPosition,
            visible: participant.isSpeaking,
            torusInnerRadiusMeters: 0.15,
            torusRingRadiusMeters: 0.02,
            heightMeters: 0.3,
            colorHex: participant.avatarColorHex,
            disappearWithinMilliseconds: 500
        )
    }

    public func tearDownForSinglePlayer() {
        peerParticipantIDs.removeAll()
        voiceState.speakingParticipantIDs.removeAll()
        voiceState.pttActive = false
        voiceState.mode = .muted
        isDeallocatedForIsolation = true
    }
}

public struct IFETextMessage: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let sessionID: String
    public let senderParticipantID: String
    public let senderDisplayName: String
    public let senderSeatIdentifier: String
    public let text: String
    public let timestamp: Date
    public let isSystemMessage: Bool
    public let replyToMessageID: String?
    public let expiresAt: Date

    public init(id: String, sessionID: String, senderParticipantID: String, senderDisplayName: String, senderSeatIdentifier: String, text: String, timestamp: Date, isSystemMessage: Bool = false, replyToMessageID: String? = nil, expiresAt: Date? = nil) {
        self.id = id
        self.sessionID = sessionID
        self.senderParticipantID = senderParticipantID
        self.senderDisplayName = senderDisplayName
        self.senderSeatIdentifier = senderSeatIdentifier
        self.text = text
        self.timestamp = timestamp
        self.isSystemMessage = isSystemMessage
        self.replyToMessageID = replyToMessageID
        self.expiresAt = expiresAt ?? timestamp.addingTimeInterval(48 * 3_600)
    }
}

public struct TextCompositionState: Equatable, Codable, Sendable {
    public let acceptedText: String
    public let remainingCharacters: Int
    public let characterCountColor: String
    public let blockedExtraCharacters: Bool
}

public final class IFETextChannelStore: @unchecked Sendable {
    public static let characterLimit = 160
    public private(set) var messages: [IFETextMessage] = []
    public private(set) var cloudKitRecords: [IFETextMessage] = []
    public private(set) var realtimeBroadcasts: [IFETextMessageBroadcast] = []

    public init() {}

    public func compose(_ text: String) -> TextCompositionState {
        let limited = String(text.prefix(Self.characterLimit))
        let remaining = Self.characterLimit - limited.count
        let color: String
        if remaining == 0 {
            color = "red"
        } else if remaining <= 10 {
            color = "amber"
        } else {
            color = "muted"
        }
        return TextCompositionState(
            acceptedText: limited,
            remainingCharacters: remaining,
            characterCountColor: color,
            blockedExtraCharacters: text.count > Self.characterLimit
        )
    }

    @discardableResult
    public func send(
        text: String,
        sessionID: String,
        sender: ParticipantState,
        now: Date = Date(),
        replyToMessageID: String? = nil,
        isSystemMessage: Bool = false
    ) throws -> IFETextMessage {
        guard !text.isEmpty else { throw CabinTogetherError.emptyMessage }
        guard text.count <= Self.characterLimit else { throw CabinTogetherError.messageTooLong(limit: Self.characterLimit) }
        let message = IFETextMessage(
            id: "msg_\(messages.count + 1)",
            sessionID: sessionID,
            senderParticipantID: sender.id,
            senderDisplayName: sender.displayName,
            senderSeatIdentifier: sender.seatPosition.identifier,
            text: text,
            timestamp: now,
            isSystemMessage: isSystemMessage,
            replyToMessageID: replyToMessageID
        )
        messages.append(message)
        cloudKitRecords.append(message)
        realtimeBroadcasts.append(IFETextMessageBroadcast(
            messageID: message.id,
            senderParticipantID: sender.id,
            senderDisplayName: sender.displayName,
            senderSeatIdentifier: sender.seatPosition.identifier,
            text: message.text,
            timestamp: now,
            isSystemMessage: isSystemMessage,
            replyToMessageID: replyToMessageID
        ))
        return message
    }

    public func receive(_ broadcast: IFETextMessageBroadcast, sessionID: String) {
        guard !messages.contains(where: { $0.id == broadcast.messageID }) else { return }
        messages.append(IFETextMessage(
            id: broadcast.messageID,
            sessionID: sessionID,
            senderParticipantID: broadcast.senderParticipantID,
            senderDisplayName: broadcast.senderDisplayName,
            senderSeatIdentifier: broadcast.senderSeatIdentifier,
            text: broadcast.text,
            timestamp: broadcast.timestamp,
            isSystemMessage: broadcast.isSystemMessage,
            replyToMessageID: broadcast.replyToMessageID
        ))
    }

    public func insertCloudKitRecordForTesting(_ message: IFETextMessage) {
        cloudKitRecords.append(message)
    }

    public func sweepExpired(now: Date) -> (before: Int, after: Int) {
        let before = cloudKitRecords.count
        cloudKitRecords.removeAll { $0.expiresAt < now }
        return (before, cloudKitRecords.count)
    }
}

public enum TogetherTabSection: String, Codable, CaseIterable, Sendable {
    case passengers = "Passengers"
    case cabin = "Cabin"
    case voice = "Voice"
    case games = "Games"
}

public struct TogetherPassengerRow: Equatable, Codable, Sendable {
    public let displayName: String
    public let seatIdentifier: String
    public let glowColorHex: String
    public let modeBadge: String
    public let wellnessScore: Double?
}

public struct TogetherTabModel: Equatable, Codable, Sendable {
    public let visible: Bool
    public let sections: [TogetherTabSection]
    public let participantRows: [TogetherPassengerRow]
    public let summary: String
    public let inviteButtonVisible: Bool
}

public enum IFETogetherTabInjector {
    public static let singlePlayerTabs = ["Wellness", "Map", "Meal", "Music"]

    public static func tabs(isSessionActive: Bool) -> [String] {
        isSessionActive ? singlePlayerTabs + ["Together"] : singlePlayerTabs
    }

    public static func model(isSessionActive: Bool, participants: [ParticipantState]) -> TogetherTabModel {
        guard isSessionActive else {
            return TogetherTabModel(visible: false, sections: [], participantRows: [], summary: "", inviteButtonVisible: false)
        }
        let rows = participants.sorted { $0.joinOrder < $1.joinOrder }.map {
            TogetherPassengerRow(
                displayName: $0.displayName,
                seatIdentifier: $0.seatPosition.identifier,
                glowColorHex: $0.avatarColorHex,
                modeBadge: $0.mode.displayName,
                wellnessScore: $0.wellnessScore
            )
        }
        let work = participants.filter { $0.mode == .work }.count
        let breaks = participants.filter { $0.mode == .breakMode }.count
        return TogetherTabModel(
            visible: true,
            sections: TogetherTabSection.allCases,
            participantRows: rows,
            summary: "\(participants.count) on this flight · \(work) in Work · \(breaks) on break",
            inviteButtonVisible: true
        )
    }
}

public struct PrivacyDisclosure: Equatable, Codable, Sendable {
    public let shared: [String]
    public let neverShared: [String]
    public let disclosureText: String

    public static let cabinTogether = PrivacyDisclosure(
        shared: ["display name", "seat choice", "current mode", "aggregate wellness score", "voice audio", "text messages", "typing indicator"],
        neverShared: ["detailed focus scores", "ML model", "training data", "wellness sub-scores", "route preferences", "SessionHistoryStore"],
        disclosureText: "Cabin Together shares your display name, seat, current mode, and aggregate wellness score with other passengers on this flight. Voice is end-to-end peer-to-peer. Text messages are stored for 48 hours."
    )
}

public struct SinglePlayerIsolationState: Equatable, Codable, Sendable {
    public let seatGlowEffects: Int
    public let togetherTabVisible: Bool
    public let voiceControllerAllocated: Bool
    public let cloudKitWritesPerMinute: Int
    public let networkConnectionsOpen: Int

    public init(
        seatGlowEffects: Int,
        togetherTabVisible: Bool,
        voiceControllerAllocated: Bool,
        cloudKitWritesPerMinute: Int,
        networkConnectionsOpen: Int
    ) {
        self.seatGlowEffects = seatGlowEffects
        self.togetherTabVisible = togetherTabVisible
        self.voiceControllerAllocated = voiceControllerAllocated
        self.cloudKitWritesPerMinute = cloudKitWritesPerMinute
        self.networkConnectionsOpen = networkConnectionsOpen
    }

    public var isIsolated: Bool {
        seatGlowEffects == 0 && !togetherTabVisible && !voiceControllerAllocated && cloudKitWritesPerMinute == 0 && networkConnectionsOpen == 0
    }
}

@MainActor
public final class CabinTogetherCoordinator: ObservableObject {
    @Published public var session: CabinTogetherSession?
    @Published public var isSessionActive: Bool = false
    @Published public var occupiedSeats: [SeatPosition: ParticipantState] = [:]
    @Published public var incomingTextMessages: [IFETextMessage] = []

    public private(set) var networkConnectionsOpen = 0
    public private(set) var cloudKitWritesPerMinute = 0
    public private(set) var voiceController: WebRTCAudioController?
    public private(set) var gamesEngine: CabinGamesEngine?

    public init() {}

    public func startSession(flightSession: FlightSession) async throws {
        guard flightSession.cabinReadinessApproved else {
            throw CabinTogetherError.readinessGateNotApproved
        }
        let seed = flightSession.turbulenceSeed ?? UInt64(abs(flightSession.sessionID.hashValue))
        let activity = CabinTogetherActivity(content: CabinTogetherActivity.ContentType(
            originIATA: flightSession.originIATA,
            destinationIATA: flightSession.destinationIATA,
            routeDistanceNm: flightSession.routeDistanceNm,
            departureDateUTC: flightSession.departureDateUTC,
            turbulenceSeed: seed,
            mealServiceTimingsMinutes: flightSession.mealServiceTimingsMinutes,
            maxParticipants: 8,
            sessionVersion: 1,
            inviteElapsedSeconds: flightSession.elapsedSeconds
        ))
        let host = ParticipantState(
            id: "host",
            displayName: "Host",
            seatPosition: flightSession.localSeat,
            avatarColorHex: SeatPresenceRenderer.glowColor(joinOrder: 0),
            joinOrder: 0,
            isHost: true
        )
        session = CabinTogetherSession(id: flightSession.sessionID, activity: activity, localParticipantID: host.id, hostParticipantID: host.id, participants: [host])
        isSessionActive = true
        occupiedSeats = [host.seatPosition: host]
        voiceController = WebRTCAudioController(localParticipantID: host.id)
        gamesEngine = CabinGamesEngine()
        networkConnectionsOpen = 1
    }

    public func joinSession(activity: CabinTogetherActivity) async throws {
        let participant = ParticipantState(
            id: "participant-\(UUID().uuidString.prefix(8))",
            displayName: "Passenger",
            seatPosition: SeatPosition(column: "D", row: 1),
            avatarColorHex: SeatPresenceRenderer.glowColor(joinOrder: 1),
            joinOrder: 1
        )
        session = CabinTogetherSession(id: "joined-\(activity.content.turbulenceSeed)", activity: activity, localParticipantID: participant.id, hostParticipantID: "host", participants: [participant])
        isSessionActive = true
        occupiedSeats = [participant.seatPosition: participant]
        voiceController = WebRTCAudioController(localParticipantID: participant.id)
        gamesEngine = CabinGamesEngine()
        networkConnectionsOpen = 1
    }

    public func leaveSession() async {
        session = nil
        isSessionActive = false
        occupiedSeats.removeAll()
        incomingTextMessages.removeAll()
        voiceController?.tearDownForSinglePlayer()
        voiceController = nil
        gamesEngine = nil
        networkConnectionsOpen = 0
        cloudKitWritesPerMinute = 0
    }

    public func claimSeat(participant: ParticipantState) throws {
        guard isSessionActive, var activeSession = session else { throw CabinTogetherError.sessionNotActive }
        guard activeSession.participants.count < activeSession.activity.content.maxParticipants else {
            throw CabinTogetherError.participantLimitReached(max: activeSession.activity.content.maxParticipants)
        }
        guard occupiedSeats[participant.seatPosition] == nil else {
            throw CabinTogetherError.seatAlreadyOccupied(participant.seatPosition)
        }
        activeSession.participants.append(participant)
        session = activeSession
        occupiedSeats[participant.seatPosition] = participant
        voiceController?.addParticipant(participant.id)
        networkConnectionsOpen += 1
    }

    public func receive(_ message: CabinTogetherMessage, from participantID: String, hostParticipantID: String) throws {
        if message.isHostOnly && participantID != hostParticipantID {
            throw CabinTogetherError.hostOnlyMessageRejected
        }
        switch message {
        case let .participantJoined(joined):
            let participant = ParticipantState(
                id: joined.participantID,
                displayName: joined.displayName,
                seatPosition: SeatPosition(column: joined.seatColumn, row: joined.seatRow),
                avatarColorHex: joined.avatarColorHex,
                joinOrder: (session?.participants.count ?? 0)
            )
            try claimSeat(participant: participant)
        case let .participantLeft(left):
            removeParticipant(id: left.participantID)
        case let .seatClaimed(claim):
            if var participant = session?.participants.first(where: { $0.id == claim.participantID }) {
                occupiedSeats.removeValue(forKey: participant.seatPosition)
                participant.seatPosition = SeatPosition(column: claim.seatColumn, row: claim.seatRow)
                occupiedSeats[participant.seatPosition] = participant
            }
        case let .modeChanged(mode):
            updateParticipant(id: mode.participantID) { participant in
                participant.mode = CabinTogetherMode(rawValue: mode.newMode) ?? .work
            }
        case let .wellnessScoreUpdate(update):
            updateParticipant(id: update.participantID) { participant in
                participant.wellnessScore = update.wellnessScore
            }
        case let .iFETextMessage(broadcast):
            incomingTextMessages.append(IFETextMessage(
                id: broadcast.messageID,
                sessionID: session?.id ?? "",
                senderParticipantID: broadcast.senderParticipantID,
                senderDisplayName: broadcast.senderDisplayName,
                senderSeatIdentifier: broadcast.senderSeatIdentifier,
                text: broadcast.text,
                timestamp: broadcast.timestamp,
                isSystemMessage: broadcast.isSystemMessage,
                replyToMessageID: broadcast.replyToMessageID
            ))
        case let .speakingState(id, speaking):
            updateParticipant(id: id) { participant in
                participant.isSpeaking = speaking
            }
        case let .participantRemoved(id):
            removeParticipant(id: id)
        case .hostHeartbeat, .turbulenceEvent, .goAroundEvent, .mealServiceEvent, .breakSuggestionAck, .typingIndicator, .webRTCSignaling:
            break
        }
    }

    public func migrateHostAfterDeparture() {
        guard var activeSession = session else { return }
        let next = activeSession.participants.sorted { $0.joinOrder < $1.joinOrder }.first
        guard let next else { return }
        activeSession.hostParticipantID = next.id
        for index in activeSession.participants.indices {
            activeSession.participants[index].isHost = activeSession.participants[index].id == next.id
        }
        session = activeSession
        occupiedSeats = Dictionary(uniqueKeysWithValues: activeSession.participants.map { ($0.seatPosition, $0) })
    }

    public func isolationState() -> SinglePlayerIsolationState {
        SinglePlayerIsolationState(
            seatGlowEffects: occupiedSeats.count,
            togetherTabVisible: IFETogetherTabInjector.tabs(isSessionActive: isSessionActive).contains("Together"),
            voiceControllerAllocated: voiceController != nil || gamesEngine != nil,
            cloudKitWritesPerMinute: cloudKitWritesPerMinute,
            networkConnectionsOpen: networkConnectionsOpen
        )
    }

    private func removeParticipant(id: String) {
        guard var activeSession = session else { return }
        activeSession.participants.removeAll { $0.id == id }
        session = activeSession
        occupiedSeats = Dictionary(uniqueKeysWithValues: activeSession.participants.map { ($0.seatPosition, $0) })
    }

    private func updateParticipant(id: String, transform: (inout ParticipantState) -> Void) {
        guard var activeSession = session else { return }
        for index in activeSession.participants.indices where activeSession.participants[index].id == id {
            var participant = activeSession.participants[index]
            occupiedSeats.removeValue(forKey: participant.seatPosition)
            transform(&participant)
            activeSession.participants[index] = participant
            occupiedSeats[participant.seatPosition] = participant
        }
        session = activeSession
    }
}
