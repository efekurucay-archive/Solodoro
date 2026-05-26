import XCTest
@testable import Solodoro

final class RewardCalculatorTests: XCTestCase {

    func testPerfectSession() {
        let r = RewardCalculator.compute(
            completed: true,
            plannedDuration: 25,
            actualDuration: 25,
            energyReport: 4,
            interruptions: 0
        )
        XCTAssertEqual(r, 1.0, accuracy: 0.001)
    }

    func testWorstSession() {
        let r = RewardCalculator.compute(
            completed: false,
            plannedDuration: 25,
            actualDuration: 0,
            energyReport: 1,
            interruptions: 5
        )
        // completion: 0, energy: 0.25, interruption: 0
        // 0.5*0 + 0.3*0.25 + 0.2*0 = 0.075
        XCTAssertEqual(r, 0.075, accuracy: 0.001)
    }

    func testHalfwayFailed() {
        let r = RewardCalculator.compute(
            completed: false,
            plannedDuration: 25,
            actualDuration: 10,
            energyReport: 1,
            interruptions: 3
        )
        // completion: (10/25)*0.5 = 0.2, energy: 0.25, interruption: 1-(3/5)=0.4
        // 0.5*0.2 + 0.3*0.25 + 0.2*0.4 = 0.1 + 0.075 + 0.08 = 0.255
        XCTAssertEqual(r, 0.255, accuracy: 0.01)
    }

    func testNilEnergy() {
        let r = RewardCalculator.compute(
            completed: true,
            plannedDuration: 25,
            actualDuration: 25,
            energyReport: nil,
            interruptions: 0
        )
        // completion: 1.0, energy: 2/4=0.5 (default), interruption: 1.0
        // 0.5*1.0 + 0.3*0.5 + 0.2*1.0 = 0.5 + 0.15 + 0.2 = 0.85
        XCTAssertEqual(r, 0.85, accuracy: 0.001)
    }

    func testZeroPlannedDuration() {
        let r = RewardCalculator.compute(
            completed: false,
            plannedDuration: 0,
            actualDuration: 0,
            energyReport: 2,
            interruptions: 0
        )
        // completion: 0, energy: 0.5, interruption: 1.0
        // 0.5*0 + 0.3*0.5 + 0.2*1.0 = 0.35
        XCTAssertEqual(r, 0.35, accuracy: 0.001)
    }

    func testCompletedCapsActualDuration() {
        let r = RewardCalculator.compute(
            completed: false,
            plannedDuration: 25,
            actualDuration: 30,
            energyReport: 3,
            interruptions: 0
        )
        // completion: min(30/25,1.0)*0.5 = 0.5, energy: 0.75, interruption: 1.0
        // 0.5*0.5 + 0.3*0.75 + 0.2*1.0 = 0.25+0.225+0.2 = 0.675
        XCTAssertEqual(r, 0.675, accuracy: 0.001)
    }

    func testInterruptionsCappedAt5() {
        let r = RewardCalculator.compute(
            completed: true,
            plannedDuration: 25,
            actualDuration: 25,
            energyReport: 4,
            interruptions: 10
        )
        // completion: 1.0, energy: 1.0, interruption: 1-(5/5)=0
        // 0.5*1.0 + 0.3*1.0 + 0.2*0 = 0.8
        XCTAssertEqual(r, 0.8, accuracy: 0.001)
    }

    func testRewardAlwaysBetween0And1() {
        let energyValues: [Int?] = [nil, 1, 2, 3, 4]
        let interruptionValues = [0, 1, 2, 3, 4, 5, 10]

        for completed in [true, false] {
            for planned in [15, 20, 25, 30, 35, 40, 45] {
                for actual in [0, 5, 10, planned, planned + 5] {
                    for energy in energyValues {
                        for interruptions in interruptionValues {
                            let r = RewardCalculator.compute(
                                completed: completed,
                                plannedDuration: planned,
                                actualDuration: actual,
                                energyReport: energy,
                                interruptions: interruptions
                            )
                            XCTAssertGreaterThanOrEqual(r, 0.0)
                            XCTAssertLessThanOrEqual(r, 1.0)
                        }
                    }
                }
            }
        }
    }
}
