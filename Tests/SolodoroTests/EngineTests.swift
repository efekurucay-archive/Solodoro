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

    // MARK: - Cold Start Tests

    func testColdStartReturns25WithZeroSessions() {
        let ctx = FocusContext(hourBucket: 0, dayOfWeek: 1, sessionsToday: 1, minutesSinceLastSession: nil)
        let engine = AdaptiveEngine(sessions: [], context: ctx)
        let rec = engine.recommendDuration()
        XCTAssertEqual(rec.duration, 25)
        XCTAssertEqual(rec.phase, .coldStart)
    }

    func testColdStartWith5Sessions() {
        let sessions = (0..<5).map { _ in makeSession(planned: 25) }
        let ctx = FocusContext(hourBucket: 0, dayOfWeek: 1, sessionsToday: 6, minutesSinceLastSession: 5)
        let engine = AdaptiveEngine(sessions: sessions, context: ctx)
        let rec = engine.recommendDuration()
        XCTAssertEqual(rec.duration, 25)
        XCTAssertEqual(rec.phase, .coldStart)
    }

    func testColdStartWith9Sessions() {
        let sessions = (0..<9).map { _ in makeSession(planned: 25) }
        let ctx = FocusContext(hourBucket: 0, dayOfWeek: 1, sessionsToday: 10, minutesSinceLastSession: 5)
        let engine = AdaptiveEngine(sessions: sessions, context: ctx)
        let rec = engine.recommendDuration()
        XCTAssertEqual(rec.duration, 25)
        XCTAssertEqual(rec.phase, .coldStart)
    }

    // MARK: - Exploration Phase Tests

    func testExplorationPhaseAt10Sessions() {
        let sessions = (0..<10).map { _ in makeSession(planned: 25) }
        let ctx = FocusContext(hourBucket: 0, dayOfWeek: 1, sessionsToday: 11, minutesSinceLastSession: 5)
        let engine = AdaptiveEngine(sessions: sessions, context: ctx)
        let rec = engine.recommendDuration()
        XCTAssertEqual(rec.phase, .exploration)
    }

    func testExplorationTriesUntriedArm() {
        let sessions = (0..<10).map { _ in makeSession(planned: 25) }
        let ctx = FocusContext(hourBucket: 0, dayOfWeek: 1, sessionsToday: 11, minutesSinceLastSession: 5)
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
            for _ in 0..<3 {
                if arm == 30 {
                    sessions.append(makeSession(planned: arm, completed: true, energy: 4, interruptions: 0))
                } else {
                    sessions.append(makeSession(planned: arm, completed: false, actual: 5, energy: 1, interruptions: 4))
                }
            }
        }

        let ctx = FocusContext(hourBucket: 0, dayOfWeek: 1, sessionsToday: 22, minutesSinceLastSession: 5)
        let ucb = UCBSampler(arms: arms, sessions: sessions.filter { $0.endedAt != nil })
        let picked = ucb.pickArm()
        XCTAssertEqual(picked, 30, "UCB should prefer arm with highest reward")
    }

    // MARK: - Personalization Phase Tests

    func testPersonalizationPhaseAt50Sessions() {
        var sessions: [FocusSession] = []
        for i in 0..<50 {
            sessions.append(makeSession(planned: arms[i % arms.count]))
        }
        let ctx = FocusContext(hourBucket: 0, dayOfWeek: 1, sessionsToday: 51, minutesSinceLastSession: 5)
        let engine = AdaptiveEngine(sessions: sessions, context: ctx)
        let rec = engine.recommendDuration()
        XCTAssertEqual(rec.phase, .personalization)
        XCTAssertTrue(arms.contains(rec.duration))
    }

    func testThompsonSamplerReturnsValidArm() {
        var sessions: [FocusSession] = []
        for i in 0..<50 {
            sessions.append(makeSession(planned: arms[i % arms.count]))
        }
        let ctx = FocusContext(hourBucket: 0, dayOfWeek: 1, sessionsToday: 51, minutesSinceLastSession: 5)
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
        // Expected mean: alpha/(alpha+beta) = 50/52 ≈ 0.96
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
        // Expected mean: 2/52 ≈ 0.04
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

        let sessions9 = (0..<9).map { _ in makeSession(planned: 25) }
        let engine9 = AdaptiveEngine(sessions: sessions9, context: ctx)
        XCTAssertEqual(engine9.recommendDuration().phase, .coldStart)

        let sessions10 = (0..<10).map { _ in makeSession(planned: 25) }
        let engine10 = AdaptiveEngine(sessions: sessions10, context: ctx)
        XCTAssertEqual(engine10.recommendDuration().phase, .exploration)

        let sessions49 = (0..<49).map { i in makeSession(planned: arms[i % arms.count]) }
        let engine49 = AdaptiveEngine(sessions: sessions49, context: ctx)
        XCTAssertEqual(engine49.recommendDuration().phase, .exploration)

        let sessions50 = (0..<50).map { i in makeSession(planned: arms[i % arms.count]) }
        let engine50 = AdaptiveEngine(sessions: sessions50, context: ctx)
        XCTAssertEqual(engine50.recommendDuration().phase, .personalization)
    }

    // MARK: - Convergence Simulation (CRITICAL)

    func testConvergenceSimulation() {
        // Simulated user: best at 30min morning, best at 20min evening
        // After 100 sessions, algorithm should converge to recommending these

        var sessions: [FocusSession] = []

        // Simulate 100 sessions
        for i in 0..<100 {
            let isMorning = i % 2 == 0
            let bucket = isMorning ? 0 : 3

            let ctx = FocusContext(
                hourBucket: bucket,
                dayOfWeek: (i % 7) + 1,
                sessionsToday: (i % 5) + 1,
                minutesSinceLastSession: 30
            )

            // Engine recommends
            let engine = AdaptiveEngine(sessions: sessions, context: ctx)
            let rec = engine.recommendDuration()
            let planned = rec.duration

            // Simulate outcome based on user's "true" preferences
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

        // After 100 sessions, test convergence
        let morningCtx = FocusContext(hourBucket: 0, dayOfWeek: 2, sessionsToday: 1, minutesSinceLastSession: nil)
        let eveningCtx = FocusContext(hourBucket: 3, dayOfWeek: 2, sessionsToday: 3, minutesSinceLastSession: 30)

        // Run multiple samples to check statistical convergence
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

        // Morning: 30min should be recommended most often (or close neighbor 25/35)
        let morningTop = morningRecommendations.max(by: { $0.value < $1.value })!.key
        let morningNearOptimal = abs(morningTop - 30) <= 5
        XCTAssertTrue(morningNearOptimal, "Morning convergence failed: top=\(morningTop), expected ~30. Distribution: \(morningRecommendations)")

        // Evening: 20min should be recommended most often (or close neighbor 15/25)
        let eveningTop = eveningRecommendations.max(by: { $0.value < $1.value })!.key
        let eveningNearOptimal = abs(eveningTop - 20) <= 5
        XCTAssertTrue(eveningNearOptimal, "Evening convergence failed: top=\(eveningTop), expected ~20. Distribution: \(eveningRecommendations)")
    }

    func testConvergenceSpeed() {
        // Track how many sessions until algorithm starts recommending optimal
        var sessions: [FocusSession] = []
        let optimalDuration = 35
        var firstCorrectRecommendation: Int?

        for i in 0..<80 {
            let ctx = FocusContext(
                hourBucket: 1,
                dayOfWeek: 2,
                sessionsToday: (i % 4) + 1,
                minutesSinceLastSession: 25
            )

            let engine = AdaptiveEngine(sessions: sessions, context: ctx)
            let rec = engine.recommendDuration()

            if rec.duration == optimalDuration && firstCorrectRecommendation == nil && i >= 10 {
                firstCorrectRecommendation = i
            }

            let session = FocusSession(plannedDuration: rec.duration, context: ctx)
            if rec.duration == optimalDuration {
                session.completed = true
                session.actualDuration = rec.duration
                session.energyReport = 4
                session.interruptions = 0
            } else {
                session.completed = rec.duration <= optimalDuration + 5
                session.actualDuration = session.completed ? rec.duration : rec.duration / 2
                session.energyReport = max(1, 4 - abs(rec.duration - optimalDuration) / 5)
                session.interruptions = min(5, abs(rec.duration - optimalDuration) / 5)
            }
            session.endedAt = Date()
            sessions.append(session)
        }

        // Algorithm should start finding optimal within exploration phase (10-49)
        if let first = firstCorrectRecommendation {
            XCTAssertLessThan(first, 50, "Should find optimal during exploration, first found at session \(first)")
        }
    }

    // MARK: - Edge Cases

    func testSessionsWithoutEndDateFiltered() {
        var sessions = (0..<10).map { _ in makeSession(planned: 25) }
        // Add 5 sessions without endDate (incomplete)
        for _ in 0..<5 {
            let ctx = FocusContext(hourBucket: 0, dayOfWeek: 1, sessionsToday: 1, minutesSinceLastSession: nil)
            let s = FocusSession(plannedDuration: 25, context: ctx)
            sessions.append(s)
        }

        let ctx = FocusContext(hourBucket: 0, dayOfWeek: 1, sessionsToday: 16, minutesSinceLastSession: 5)
        let engine = AdaptiveEngine(sessions: sessions, context: ctx)
        let rec = engine.recommendDuration()
        // Only 10 completed sessions → exploration phase, not 15
        XCTAssertEqual(rec.phase, .exploration)
    }

    func testAllArmsTestedDuringExploration() {
        var sessions: [FocusSession] = []
        var triedArms = Set<Int>()

        for i in 0..<30 {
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

        // All 7 arms should be tried across cold start + exploration
        // Cold start uses 25, UCB tries remaining 6 untried arms first
        for arm in arms {
            XCTAssertTrue(triedArms.contains(arm), "Arm \(arm) was never tried")
        }
    }
}
