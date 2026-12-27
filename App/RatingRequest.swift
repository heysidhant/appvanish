#if APP_STORE
import StoreKit
import SwiftUI

/// Decides when to ask for an App Store rating: after a cleanup that worked, then rarely.
/// Most people clean up only now and then, so one good cleanup is enough.
struct RatingSchedule {
    static let daysBetween = 120
    static let page = URL(string: "https://apps.apple.com/app/id6831544178?action=write-review")!

    private static let askedKey = "rating.asked"
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func isDue(moved: Int, failed: Int, now: Date = Date()) -> Bool {
        guard moved > 0, failed == 0 else { return false }
        guard let asked = defaults.object(forKey: Self.askedKey) as? Date else { return true }
        return now.timeIntervalSince(asked) >= TimeInterval(Self.daysBetween) * 24 * 3600
    }

    func markAsked(now: Date = Date()) {
        defaults.set(now, forKey: Self.askedKey)
    }
}

/// macOS decides whether its own rating window appears, at most three times a year, and doesn't say if it did.
struct AsksForRating: ViewModifier {
    let model: LeftoversModel
    @Environment(\.requestReview) private var requestReview

    func body(content: Content) -> some View {
        content.onChange(of: model.phase) { _, phase in
            guard phase == .finished else { return }
            Task {
                // Let the result appear first.
                try? await Task.sleep(for: .seconds(2))
                let schedule = RatingSchedule()
                guard NSApp.isActive, model.phase == .finished,
                      schedule.isDue(moved: model.movedCount, failed: model.failures.count) else { return }
                schedule.markAsked()
                requestReview()
            }
        }
    }
}
#endif
