import XCTest
@testable import Solodoro

final class ContextBuilderTests: XCTestCase {

    func testHourBucketMorning() {
        let calendar = Calendar.current
        let morning = calendar.date(bySettingHour: 8, minute: 0, second: 0, of: Date())!
        XCTAssertEqual(morning.hourBucket, 0)
    }

    func testHourBucketMidday() {
        let calendar = Calendar.current
        let midday = calendar.date(bySettingHour: 12, minute: 0, second: 0, of: Date())!
        XCTAssertEqual(midday.hourBucket, 1)
    }

    func testHourBucketAfternoon() {
        let calendar = Calendar.current
        let afternoon = calendar.date(bySettingHour: 16, minute: 0, second: 0, of: Date())!
        XCTAssertEqual(afternoon.hourBucket, 2)
    }

    func testHourBucketEvening() {
        let calendar = Calendar.current
        let evening = calendar.date(bySettingHour: 21, minute: 0, second: 0, of: Date())!
        XCTAssertEqual(evening.hourBucket, 3)
    }

    func testHourBucketLateNight() {
        let calendar = Calendar.current
        let lateNight = calendar.date(bySettingHour: 3, minute: 0, second: 0, of: Date())!
        XCTAssertEqual(lateNight.hourBucket, 3)
    }

    func testHourBucketBoundary6AM() {
        let calendar = Calendar.current
        let sixAM = calendar.date(bySettingHour: 6, minute: 0, second: 0, of: Date())!
        XCTAssertEqual(sixAM.hourBucket, 0)
    }

    func testHourBucketBoundary11AM() {
        let calendar = Calendar.current
        let elevenAM = calendar.date(bySettingHour: 11, minute: 0, second: 0, of: Date())!
        XCTAssertEqual(elevenAM.hourBucket, 1)
    }

    func testContextCurrentNoSessions() {
        let ctx = FocusContext.current(allSessions: [])
        XCTAssertEqual(ctx.sessionsToday, 1)
        XCTAssertNil(ctx.minutesSinceLastSession)
        XCTAssertTrue((0...3).contains(ctx.hourBucket))
        XCTAssertTrue((1...7).contains(ctx.dayOfWeek))
    }
}
