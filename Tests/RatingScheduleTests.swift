#if APP_STORE
import XCTest
@testable import AppVanish

final class RatingScheduleTests: XCTestCase {
    private let start = Date(timeIntervalSince1970: 1_800_000_000)
    private let day: TimeInterval = 24 * 3600
    private var defaults: UserDefaults!

    override func setUp() {
        defaults = UserDefaults(suiteName: "rating-tests")
        defaults.removePersistentDomain(forName: "rating-tests")
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: "rating-tests")
    }

    func testAsksAfterACleanupThatWorked() {
        let schedule = RatingSchedule(defaults: defaults)
        XCTAssertTrue(schedule.isDue(moved: 3, failed: 0, now: start))
        XCTAssertFalse(schedule.isDue(moved: 3, failed: 1, now: start))
        XCTAssertFalse(schedule.isDue(moved: 0, failed: 0, now: start))
    }

    func testLeaves120DaysBetweenRequests() {
        RatingSchedule(defaults: defaults).markAsked(now: start)
        let relaunched = RatingSchedule(defaults: defaults)
        XCTAssertFalse(relaunched.isDue(moved: 3, failed: 0, now: start.addingTimeInterval(119 * day)))
        XCTAssertTrue(relaunched.isDue(moved: 3, failed: 0, now: start.addingTimeInterval(120 * day)))
    }
}
#endif
