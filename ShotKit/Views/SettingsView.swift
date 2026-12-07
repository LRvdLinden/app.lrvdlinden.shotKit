import SwiftUI
import ServiceManagement

enum Links {
    static let privacy = URL(string: "https://shotkit.lrvdlinden.app/privacy.html")!
    static let support = URL(string: "https://shotkit.lrvdlinden.app/support.html")!
    static let donate = URL(string: "https://lrvdlinden.app/donate")!
}

struct SettingsView: View {
    var body: some View {
        TabView {
            GeneralSettings()
                .tabItem { Label("General", systemImage: "gearshape") }
            ShortcutSettings()
                .tabItem { Label("Shortcuts", systemImage: "keyboard") }
            AboutSettings()
                .tabItem { Label("About", systemImage: "info.circle") }
        }
        .frame(width: 560, height: 600)
        .onAppear { NSApp.activate(ignoringOtherApps: true) }
    }
}

private struct GeneralSettings: View {
    @AppStorage(PrefKey.playSound) private var playSound = true
    @AppStorage(PrefKey.showCursor) private var showCursor = false
    @AppStorage(PrefKey.delaySeconds) private var delay = 5
    @AppStorage(PrefKey.afterOpenEditor) private var openEditor = true
    @AppStorage(PrefKey.afterCopy) private var copyAfter = true
    @AppStorage(PrefKey.afterSave) private var saveAfter = false
    @AppStorage(PrefKey.fileFormat) private var format = FileFormat.png.rawValue
    @AppStorage(PrefKey.appearance) private var appearance = AppearanceSetting.system.rawValue
    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled
    @State private var folder = FileStore.folderDisplayPath

    var body: some View {
        Form {
            Section("Capture") {
                Toggle("Open at login", isOn: $launchAtLogin)
                    .onChange(of: launchAtLogin) { _, on in
                        do {
                            if on { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
                        } catch {
                            launchAtLogin = SMAppService.mainApp.status == .enabled
                        }
                    }
                Toggle("Play shutter sound", isOn: $playSound)
                Toggle("Include the mouse pointer", isOn: $showCursor)
                Stepper(value: $delay, in: 1...30) {
                    HStack {
                        Text("Delay")
                        Spacer()
                        Text(verbatim: "\(delay) s").monospacedDigit().foregroundStyle(.secondary)
                    }
                }
            }

            Section("After capturing") {
                Toggle("Open the editor", isOn: $openEditor)
                Toggle("Copy to clipboard", isOn: $copyAfter)
                Toggle("Save straight away", isOn: $saveAfter)
            }

            Section("Saving") {
                Picker("File format", selection: $format) {
                    ForEach(FileFormat.allCases) { f in Text(verbatim: f.label).tag(f.rawValue) }
                }
                LabeledContent("Folder") {
                    HStack {
                        Text(verbatim: folder)
                            .lineLimit(1)
                            .truncationMode(.middle)
                            .foregroundStyle(.secondary)
                        Button("Change…") { chooseFolder() }
                        Button("Default") {
                            FileStore.resetFolder()
                            folder = FileStore.folderDisplayPath
                        }
                    }
                }
            }

            Section("Appearance") {
                Picker("Appearance", selection: $appearance) {
                    ForEach(AppearanceSetting.allCases) { a in Text(a.label).tag(a.rawValue) }
                }
                .pickerStyle(.segmented)
                .onChange(of: appearance) { _, _ in AppearanceSetting.apply() }
            }
        }
        .formStyle(.grouped)
    }

    private func chooseFolder() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.canCreateDirectories = true
        panel.prompt = String(localized: "Choose")
        guard panel.runModal() == .OK, let url = panel.url else { return }
        FileStore.setCustomFolder(url)
        folder = FileStore.folderDisplayPath
    }
}

private struct ShortcutSettings: View {
    @AppStorage(PrefKey.hotKeysEnabled) private var enabled = true

    var body: some View {
        Form {
            Section {
                Toggle("Use global shortcuts", isOn: $enabled)
                    .onChange(of: enabled) { _, _ in HotKeyManager.shared.reload() }
            } footer: {
                Text("The shortcuts work in every app, as long as ShotKit is running.")
                    .foregroundStyle(.secondary)
            }
            Section {
                ForEach(HotKeyAction.allCases) { a in
                    LabeledContent {
                        Text(verbatim: a.display)
                            .font(.body.monospaced().weight(.semibold))
                            .foregroundStyle(enabled ? Theme.accent : .secondary)
                    } label: {
                        Text(verbatim: a.title)
                    }
                }
            }
        }
        .formStyle(.grouped)
    }
}

private struct AboutSettings: View {
    @AppStorage(PrefKey.onboardingDone) private var onboardingDone = false
    @State private var showWhatsNew = false

    var body: some View {
        Form {
            Section {
                Link(destination: Links.privacy) { Label("Privacy policy", systemImage: "hand.raised") }
                Link(destination: Links.support) { Label("Support and contact", systemImage: "questionmark.circle") }
                Button { showWhatsNew = true } label: { Label("What's new", systemImage: "sparkles") }
                    .buttonStyle(.link)
                Link(destination: Links.donate) { Label("Donate", systemImage: "heart") }
                Button {
                    AppController.shared.showOnboarding()
                } label: { Label("Show the welcome screen", systemImage: "hand.wave") }
                    .buttonStyle(.link)
                Button {
                    AppController.shared.clearHistory()
                } label: { Label("Clear recent captures", systemImage: "clock.arrow.circlepath") }
                    .buttonStyle(.link)
            }

            Section {
                MoreAppsCard()
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
            } header: {
                Text(verbatim: MoreAppsText.current.section)
            }

            Section {
                AppInfoFooter()
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
            }
        }
        .formStyle(.grouped)
        .sheet(isPresented: $showWhatsNew) { WhatsNewView() }
    }
}
