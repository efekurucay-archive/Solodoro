import XCTest
@testable import Solodoro

final class EngineTests: XCTestCase {

    private let arms = [15, 20, 25, 30, 35, 40, 45]

    // MARK: - Helper

    private func makeSession(
        planned: Int,
        hourBucket: Int = 0,
        dayOfWeek: Int = 2,
        sessionsToday: Int = 1,
        completed: Bool = true,
        actual: Int? = nil,
        energy: Int? = 3,
        interruptions: Int = 0
    ) -> FocusSession {
        let ctx = FocusContext(
            hourBucket: hourBucket,
            dayOfWeek: dayOfWeek,
            sessionsToday: sessionsToday,
            minutesSinceLastSession: nil
        )
        let session = FocusSession(plannedDuration: planned, context: ctx)
        session.completed = completed
        session.actualDuration = actual ?? planned
        session.energyReport = energy
        session.interruptions = interruptions
        session.endedAt = Date()
        return session
    }

    // MARK: - Cold Start Tests (< 1 session)

    func testColdStartReturns25WithZeroSessions() {
        let ctx = FocusContext(hourBucket: 0, dayOfWeek: 1, sessionsToday: 1, minutesSinceLastSession: nil)
        let engine = AdaptiveEngine(sessions: [], context: ctx)
        let rec = engine.recommendDuration()
        XCTAssertEqual(rec.duration, 25)
        XCTAssertEqual(rec.phase, .coldStart)
    }

    // MARK: - Exploration Phase Tests (1-19 sessions)

    func testExplorationPhaseAt1Session() {
        let sessions = [makeSession(planned: 25)]
        let ctx = FocusContext(hourBucket: 0, dayOfWeek: 1, sessionsToday: 2, minutesSinceLastSession: 5)
        let engine = AdaptiveEngine(sessions: sessions, context: ctx)
        let rec = engine.recommendDuration()
        XCTAssertEqual(rec.phase, .exploration)
    }

    func testExplorationTriesUntriedArm() {
        let sessions = (0..<2).map { _ in makeSession(planned: 25) }
        let ctx = FocusContext(hourBucket: 0, dayOfWeek: 1, sessionsToday: 3, minutesSinceLastSession: 5)
        let engine = AdaptiveEngine(sessions: sessions, context: ctx)
        let rec = engine.recommendDuration()
        XCTAssertNotEqual(rec.duration, 25, "UCB should try untried arm first")
        XCTAssertTrue(arms.contains(rec.duration))
    }

    func testUCBEnsuresEachArmTriedAtLeastOnce() {
        var sessions: [FocusSession] = []
        for arm in arms {
            sessions.append(makeSession(planned: arm))
        }
        for _ in 0..<3 {
            sessions.append(makeSession(planned: 25))
        }

        let ctx = FocusContext(hourBucket: 0, dayOfWeek: 1, sessionsToday: 11, minutesSinceLastSession: 5)
        let engine = AdaptiveEngine(sessions: sessions, context: ctx)
        let rec = engine.recommendDuration()
        XCTAssertEqual(rec.phase, .exploration)
        XCTAssertTrue(arms.contains(rec.duration))
    }

    func testUCBPrefersHighRewardArm() {
        var sessions: [FocusSession] = []
        for arm in arms {
            for _ in 0..<2 {
                if arm == 30 {
                    sessions.append(makeSession(planned: arm, completed: true, energy: 4, interruptions: 0))
                } else {
                    sessions.append(makeSession(planned: arm, completed: false, actual: 5, energy: 1, interruptions: 4))
                }
            }
        }

        let ucb = UCBSampler(arms: arms, sessions: sessions.filter { $0.endedAt != nil })
        let picked = ucb.pickArm()
        XCTAssertEqual(picked, 30, "UCB should prefer arm with highest reward")
    }

    // MARK: - Personalization Phase Tests (20+ sessions)

    func testPersonalizationPhaseAt20Sessions() {
        var sessions: [FocusSession] = []
        for i in 0..<20 {
            sessions.append(makeSession(planned: arms[i % arms.count]))
        }
        let ctx = FocusContext(hourBucket: 0, dayOfWeek: 1, sessionsToday: 21, minutesSinceLastSession: 5)
        let engine = AdaptiveEngine(sessions: sessions, context: ctx)
        let rec = engine.recommendDuration()
        XCTAssertEqual(rec.phase, .personalization)
        XCTAssertTrue(arms.contains(rec.duration))
    }

    func testThompsonSamplerReturnsValidArm() {
        var sessions: [FocusSession] = []
        for i in 0..<20 {
            sessions.append(makeSession(planned: arms[i % arms.count]))
        }
        let ctx = FocusContext(hourBucket: 0, dayOfWeek: 1, sessionsToday: 21, minutesSinceLastSession: 5)
        let ts = ThompsonSampler(arms: arms, sessions: sessions, context: ctx)

        for _ in 0..<100 {
            let arm = ts.pickArm()
            XCTAssertTrue(arms.contains(arm))
        }
    }

    // MARK: - RandomSampling Tests

    func testBetaSamplingRange() {
        for _ in 0..<1000 {
            let sample = RandomSampling.beta(alpha: 1.0, beta: 1.0)
            XCTAssertGreaterThanOrEqual(sample, 0.0)
            XCTAssertLessThanOrEqual(sample, 1.0)
        }
    }

    func testBetaSamplingHighAlpha() {
        var sum = 0.0
        let n = 1000
        for _ in 0..<n {
            sum += RandomSampling.beta(alpha: 50.0, beta: 2.0)
        }
        let mean = sum / Double(n)
        XCTAssertGreaterThan(mean, 0.9)
        XCTAssertLessThan(mean, 1.0)
    }

    func testBetaSamplingLowAlpha() {
        var sum = 0.0
        let n = 1000
        for _ in 0..<n {
            sum += RandomSampling.beta(alpha: 2.0, beta: 50.0)
        }
        let mean = sum / Double(n)
        XCTAssertGreaterThan(mean, 0.0)
        XCTAssertLessThan(mean, 0.1)
    }

    func testGammaPositive() {
        for _ in 0..<500 {
            let g = RandomSampling.gamma(shape: 2.0)
            XCTAssertGreaterThan(g, 0.0)
        }
    }

    func testGammaSmallShape() {
        for _ in 0..<500 {
            let g = RandomSampling.gamma(shape: 0.5)
            XCTAssertGreaterThan(g, 0.0)
        }
    }

    func testStandardNormalDistribution() {
        var sum = 0.0
        let n = 10000
        for _ in 0..<n {
            sum += RandomSampling.standardNormal()
        }
        let mean = sum / Double(n)
        XCTAssertEqual(mean, 0.0, accuracy: 0.1)
    }

    // MARK: - Phase Transition Tests

    func testPhaseTransitions() {
        let ctx = FocusContext(hourBucket: 1, dayOfWeek: 3, sessionsToday: 1, minutesSinceLastSession: nil)

        let engine0 = AdaptiveEngine(sessions: [], context: ctx)
        XCTAssertEqual(engine0.recommendDuration().phase, .coldStart)

        let sessions1 = [makeSession(planned: 25)]
        let engine1 = AdaptiveEngine(sessions: sessions1, context: ctx)
        XCTAssertEqual(engine1.recommendDuration().phase, .exploration)

        let sessions19 = (0..<19).map { i in makeSession(planned: arms[i % arms.count]) }
        let engine19 = AdaptiveEngine(sessions: sessions19, context: ctx)
        XCTAssertEqual(engine19.recommendDuration().phase, .exploration)

        let sessions20 = (0..<20).map { i in makeSession(planned: arms[i % arms.count]) }
        let engine20 = AdaptiveEngine(sessions: sessions20, context: ctx)
        XCTAssertEqual(engine20.recommendDuration().phase, .personalization)
    }

    // MARK: - Convergence Simulation

    func testConvergenceSimulation() {
        var sessions: [FocusSession] = []

        for i in 0..<60 {
            let isMorning = i % 2 == 0
            let bucket = isMorning ? 0 : 3

            let ctx = FocusContext(
                hourBucket: bucket,
                dayOfWeek: (i % 7) + 1,
                sessionsToday: (i % 5) + 1,
                minutesSinceLastSession: 30
            )

            let engine = AdaptiveEngine(sessions: sessions, context: ctx)
            let rec = engine.recommendDuration()
            let planned = rec.duration

            let optimalDuration = isMorning ? 30 : 20
            let session = FocusSession(plannedDuration: planned, context: ctx)

            if planned == optimalDuration {
                session.completed = true
                session.actualDuration = planned
                session.energyReport = 4
                session.interruptions = 0
            } else if abs(planned - optimalDuration) <= 5 {
                session.completed = true
                session.actualDuration = planned
                session.energyReport = 3
                session.interruptions = 1
            } else if abs(planned - optimalDuration) <= 10 {
                let completionChance = Double.random(in: 0..<1)
                session.completed = completionChance > 0.3
                session.actualDuration = session.completed ? planned : planned * 2 / 3
                session.energyReport = 2
                session.interruptions = 2
            } else {
                session.completed = false
                session.actualDuration = planned / 2
                session.energyReport = 1
                session.interruptions = 3
            }

            session.endedAt = Date()
            sessions.append(session)
        }

        let morningCtx = FocusContext(hourBucket: 0, dayOfWeek: 2, sessionsToday: 1, minutesSinceLastSession: nil)
        let eveningCtx = FocusContext(hourBucket: 3, dayOfWeek: 2, sessionsToday: 3, minutesSinceLastSession: 30)

        var morningRecommendations: [Int: Int] = [:]
        var eveningRecommendations: [Int: Int] = [:]

        for _ in 0..<50 {
            let morningEngine = AdaptiveEngine(sessions: sessions, context: morningCtx)
            let morningRec = morningEngine.recommendDuration()
            morningRecommendations[morningRec.duration, default: 0] += 1

            let eveningEngine = AdaptiveEngine(sessions: sessions, context: eveningCtx)
            let eveningRec = eveningEngine.recommendDuration()
            eveningRecommendations[eveningRec.duration, default: 0] += 1
        }

        let morningTop = morningRecommendations.max(by: { $0.value < $1.value })!.key
        let morningNearOptimal = abs(morningTop - 30) <= 5
        XCTAssertTrue(morningNearOptimal, "Morning convergence failed: top=\(morningTop), expected ~30. Distribution: \(morningRecommendations)")

        let eveningTop = eveningRecommendations.max(by: { $0.value < $1.value })!.key
        let eveningNearOptimal = abs(eveningTop - 20) <= 5
        XCTAssertTrue(eveningNearOptimal, "Evening convergence failed: top=\(eveningTop), expected ~20. Distribution: \(eveningRecommendations)")
    }

    // MARK: - Edge Cases

    func testSessionsWithoutEndDateFiltered() {
        var sessions = (0..<5).map { _ in makeSession(planned: 25) }
        for _ in 0..<5 {
            let ctx = FocusContext(hourBucket: 0, dayOfWeek: 1, sessionsToday: 1, minutesSinceLastSession: nil)
            let s = FocusSession(plannedDuration: 25, context: ctx)
            sessions.append(s)
        }

        let ctx = FocusContext(hourBucket: 0, dayOfWeek: 1, sessionsToday: 11, minutesSinceLastSession: 5)
        let engine = AdaptiveEngine(sessions: sessions, context: ctx)
        let rec = engine.recommendDuration()
        XCTAssertEqual(rec.phase, .exploration)
    }

    func testAllArmsTestedDuringExploration() {
        var sessions: [FocusSession] = []
        var triedArms = Set<Int>()

        for i in 0..<15 {
            let ctx = FocusContext(
                hourBucket: 0,
                dayOfWeek: 2,
                sessionsToday: (i % 5) + 1,
                minutesSinceLastSession: i == 0 ? nil : 25
            )
            let engine = AdaptiveEngine(sessions: sessions, context: ctx)
            let rec = engine.recommendDuration()
            triedArms.insert(rec.duration)

            let session = FocusSession(plannedDuration: rec.duration, context: ctx)
            session.completed = true
            session.actualDuration = rec.duration
            session.energyReport = 3
            session.interruptions = 0
            session.endedAt = Date()
            sessions.append(session)
        }

        for arm in arms {
            XCTAssertTrue(triedArms.contains(arm), "Arm \(arm) was never tried")
        }
    }
}
