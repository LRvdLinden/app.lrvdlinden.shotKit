import SwiftUI
import Combine
import AppKit

/// Welcome: what ShotKit does, screen-recording permission, the shortcuts.
struct OnboardingView: View {
    var onDone: () -> Void
    @State private var page = 0
    @State private var hasPermission = Capturer.hasPermission
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 0) {
            Group {
                switch page {
                case 0: welcome
                case 1: permission
                default: shortcuts
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(32)

            Divider()
            HStack {
                HStack(spacing: 6) {
                    ForEach(0..<3) { i in
                        Circle()
                            .fill(i == page ? Theme.accent : Color.secondary.opacity(0.3))
                            .frame(width: 7, height: 7)
                    }
                }
                .accessibilityHidden(true)
                Spacer()
                if page > 0 {
                    Button("Back") { page -= 1 }
                }
                if page < 2 {
                    Button("Next") { page += 1 }
                        .buttonStyle(.borderedProminent)
                        .keyboardShortcut(.defaultAction)
                } else {
                    Button("Get started") { onDone() }
                        .buttonStyle(.borderedProminent)
                        .keyboardShortcut(.defaultAction)
                }
            }
            .padding(16)
        }
        .frame(width: 560, height: 460)
        .onReceive(timer) { _ in hasPermission = Capturer.hasPermission }
    }

    private var welcome: some View {
        VStack(spacing: 16) {
            Image(nsImage: NSApplication.shared.applicationIconImage)
                .resizable()
                .frame(width: 112, height: 112)
                .accessibilityHidden(true)
            Text("Welcome to ShotKit")
                .font(.largeTitle.bold())
            Text("Capture any part of your screen, mark it up and share it. ShotKit lives in the menu bar.")
                .font(.title3)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var permission: some View {
        VStack(spacing: 16) {
            Image(systemName: hasPermission ? "checkmark.seal.fill" : "lock.shield")
                .font(.system(size: 56))
                .foregroundStyle(hasPermission ? .green : Theme.accent)
                .accessibilityHidden(true)
            Text("Allow screen recording")
                .font(.title.bold())
            Text("macOS asks for permission before an app can see the screen. ShotKit only looks at the screen when you take a screenshot or start a recording, and everything stays on your Mac.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            if hasPermission {
                Label("Permission granted", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            } else {
                HStack {
                    Button("Allow access") { Capturer.requestPermission() }
                        .buttonStyle(.borderedProminent)
                    Button("Open System Settings") { Capturer.openPermissionSettings() }
                }
                Text("After you allow access, macOS may ask you to quit and reopen ShotKit.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private var shortcuts: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Shortcuts that work everywhere")
                .font(.title.bold())
                .frame(maxWidth: .infinity)
            Grid(alignment: .leading, horizontalSpacing: 18, verticalSpacing: 8) {
                ForEach([HotKeyAction.region, .window, .fullScreen, .scrolling, .ocr, .record]) { a in
                    GridRow {
                        Text(verbatim: a.display)
                            .font(.body.monospaced().weight(.semibold))
                            .foregroundStyle(Theme.accent)
                        Text(verbatim: a.title)
                    }
                }
            }
            .frame(maxWidth: .infinity)
            Text("You will find everything else under the ShotKit icon in the menu bar.")
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)
        }
    }
}
