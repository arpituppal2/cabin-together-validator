import Foundation
import Testing
@testable import CabinTogether

@Test func seatPositionNormalizesColumnAndSortsByRowThenColumn() {
    let lower = SeatPosition(column: "b", row: 2)
    let earlier = SeatPosition(column: "A", row: 2)
    let firstRow = SeatPosition(column: "Z", row: 1)

    #expect(lower.column == "B")
    #expect(lower.identifier == "2B")
    #expect(firstRow < earlier)
    #expect(earlier < lower)
}

@Test func gamesSectionRequiresActiveSessionAndPlayerCounts() {
    let inactive = GamesSectionModel.model(isSessionActive: false, participantCount: 2)
    #expect(inactive.visible == false)
    #expect(inactive.cards.isEmpty)

    let active = GamesSectionModel.model(isSessionActive: true, participantCount: 2)
    #expect(active.visible == true)
    #expect(active.cards.count == GameType.allCases.count)
    let allActiveCardsAreEnabled = active.cards.allSatisfy { $0.enabled }
    #expect(allActiveCardsAreEnabled)

    let solo = GamesSectionModel.model(isSessionActive: true, participantCount: 1)
    let allSoloCardsAreDisabled = solo.cards.allSatisfy { $0.enabled == false }
    #expect(allSoloCardsAreDisabled)
}

@Test func seededRandomGeneratorIsDeterministic() {
    var first = SeededRandomGenerator(seed: 42)
    var second = SeededRandomGenerator(seed: 42)

    let firstValues = (0..<8).map { _ in first.nextUInt64() }
    let secondValues = (0..<8).map { _ in second.nextUInt64() }

    #expect(firstValues == secondValues)
}
