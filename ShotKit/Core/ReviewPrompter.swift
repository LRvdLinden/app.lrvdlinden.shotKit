import SwiftUI
import StoreKit

/// App Store review prompt: first 4 hours after first use on this Mac, then at most once a week,
/// and only a few seconds after a calm moment (never during the welcome screen).
enum ReviewPrompter {
    private static let firstUseKey = "review.firstUseDate"
    private static let lastAskKey = "review.lastRequestDate"
    static let firstDelay: TimeInterval = 4 * 60 * 60
    static let interval: TimeInterval = 7 * 24 * 60 * 60

    static func registerUse(now: Date = .now) {
        let d = UserDefaults.standard
        if d.object(forKey: firstUseKey) == nil { d.set(now, forKey: firstUseKey) }
    }

    static func isEligible(now: Date = .now) -> Bool {
        let d = UserDefaults.standard
        guard let first = d.object(forKey: firstUseKey) as? Date,
              now.timeIntervalSince(first) >= firstDelay else { return false }
        if let last = d.object(forKey: lastAskKey) as? Date,
           now.timeIntervalSince(last) < interval { return false }
        return true
    }

    static func markRequested(now: Date = .now) {
        UserDefaults.standard.set(now, forKey: lastAskKey)
    }
}

/// Attach to a root view: .reviewPrompt(isCalm: onboardingDone)
struct ReviewPromptModifier: ViewModifier {
    let isCalm: Bool
    @Environment(\.requestReview) private var requestReview
    @Environment(\.controlActiveState) private var activeState
    @State private var task: Task<Void, Never>?

    func body(content: Content) -> some View {
        content
            .onAppear { ReviewPrompter.registerUse() }
            .onChange(of: activeState) { _, state in
                if state == .key { schedule() } else { task?.cancel() }
            }
            .onChange(of: isCalm) { _, calm in
                if calm { schedule() } else { task?.cancel() }
            }
            .task { schedule() }
            .onDisappear { task?.cancel() }
    }

    private func schedule() {
        task?.cancel()
        guard isCalm, ReviewPrompter.isEligible() else { return }
        task = Task { @MainActor in
            try? await Task.sleep(for: .seconds(4))
            guard !Task.isCancelled, isCalm, ReviewPrompter.isEligible() else { return }
            ReviewPrompter.markRequested()
            requestReview()
        }
    }
}

extension View {
    func reviewPrompt(isCalm: Bool) -> some View {
        modifier(ReviewPromptModifier(isCalm: isCalm))
    }
}
