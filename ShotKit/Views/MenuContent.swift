import SwiftUI

/// The menu under the ShotKit icon in the menu bar.
struct MenuContent: View {
    @ObservedObject var controller: AppController
    @AppStorage(PrefKey.afterOpenEditor) private var openEditor = true
    @AppStorage(PrefKey.afterCopy) private var copyAfter = true
    @AppStorage(PrefKey.afterSave) private var saveAfter = false
    @AppStorage(PrefKey.delaySeconds) private var delay = 5

    var body: some View {
        if controller.isRecording {
            Button("Stop recording") { controller.stopRecording() }
                .keyboardShortcut(HotKeyAction.record.keyEquivalent, modifiers: [.option, .shift])
            Divider()
        }

        item(.region) { controller.captureRegion() }
        item(.lastRegion) { controller.captureLastRegion() }
            .disabled(!controller.hasLastRegion)
        item(.window) { controller.captureWindow() }
        item(.fullScreen) { controller.captureFullScreen() }
        item(.scrolling) { controller.captureScrolling() }
        Button(HotKeyAction.delayed.title + " (\(delay) s)") { controller.captureDelayed() }
            .keyboardShortcut(HotKeyAction.delayed.keyEquivalent, modifiers: [.option, .shift])

        Divider()

        item(.ocr) { controller.recognizeText() }
        Button("Pin an area to the screen") { controller.pinRegion() }
        if !controller.isRecording {
            item(.record) { controller.startRecording(gif: false) }
            Button("Record GIF") { controller.startRecording(gif: true) }
        }

        Divider()

        item(.clipboard) { controller.openClipboard() }
        Button("Open image…") { controller.openFile() }
        Menu("Recent") {
            let recent = controller.recent
            if recent.isEmpty {
                Text("No recent captures")
            } else {
                ForEach(recent, id: \.self) { url in
                    Button(FileStore.historyTitle(for: url)) { controller.openRecent(url) }
                }
            }
        }

        Divider()

        Menu("After capturing") {
            Toggle("Open the editor", isOn: $openEditor)
            Toggle("Copy to clipboard", isOn: $copyAfter)
            Toggle("Save straight away", isOn: $saveAfter)
        }
        if controller.pinCount > 0 {
            Button("Close all pinned screenshots") { PinController.closeAll() }
        }

        Divider()

        SettingsLink { Text("Settings…") }
            .keyboardShortcut(",")
        Button("Quit ShotKit") { NSApp.terminate(nil) }
            .keyboardShortcut("q")
    }

    private func item(_ action: HotKeyAction, perform: @escaping () -> Void) -> some View {
        Button(action.title, action: perform)
            .keyboardShortcut(action.keyEquivalent, modifiers: [.option, .shift])
    }
}
