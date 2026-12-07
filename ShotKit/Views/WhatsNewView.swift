import SwiftUI

struct WhatsNewView: View {
    @Environment(\.dismiss) private var dismiss

    private let items: [(String, String)] = [
        ("viewfinder", String(localized: "Capture an area, a window or the full screen")),
        ("arrow.down.doc", String(localized: "Scrolling capture for long pages and chats")),
        ("pencil.tip.crop.circle", String(localized: "Editor with arrows, shapes, text, counters, highlight and blur")),
        ("text.viewfinder", String(localized: "Copy text from any part of the screen")),
        ("pin", String(localized: "Pin screenshots on top of other windows")),
        ("record.circle", String(localized: "Record the screen as video or GIF")),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Text("What's new")
                    .font(.title2.bold())
                Spacer()
                Text(verbatim: "1.0.0")
                    .font(.callout.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            ForEach(items.indices, id: \.self) { i in
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: items[i].0)
                        .font(.title3)
                        .foregroundStyle(Theme.accent)
                        .frame(width: 28)
                    Text(verbatim: items[i].1)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            HStack {
                Spacer()
                Button("Done") { dismiss() }
                    .keyboardShortcut(.defaultAction)
            }
        }
        .padding(24)
        .frame(width: 440)
    }
}
