import AppKit
import Carbon.HIToolbox
import SwiftUI

/// Global shortcuts: ⌥⇧ plus a key. Carbon hot keys work inside the App Sandbox.
enum HotKeyAction: UInt32, CaseIterable, Identifiable {
    case region = 1, lastRegion, window, fullScreen, scrolling, delayed, clipboard, ocr, record

    var id: UInt32 { rawValue }

    var keyCode: UInt32 {
        switch self {
        case .region: UInt32(kVK_ANSI_4)
        case .lastRegion: UInt32(kVK_ANSI_R)
        case .window: UInt32(kVK_ANSI_W)
        case .fullScreen: UInt32(kVK_ANSI_3)
        case .scrolling: UInt32(kVK_ANSI_S)
        case .delayed: UInt32(kVK_ANSI_D)
        case .clipboard: UInt32(kVK_ANSI_V)
        case .ocr: UInt32(kVK_ANSI_T)
        case .record: UInt32(kVK_ANSI_5)
        }
    }

    var key: Character {
        switch self {
        case .region: "4"
        case .lastRegion: "r"
        case .window: "w"
        case .fullScreen: "3"
        case .scrolling: "s"
        case .delayed: "d"
        case .clipboard: "v"
        case .ocr: "t"
        case .record: "5"
        }
    }

    var keyEquivalent: KeyEquivalent { KeyEquivalent(key) }
    var display: String { "⌥⇧" + String(key).uppercased() }

    var title: String {
        switch self {
        case .region: String(localized: "Capture area")
        case .lastRegion: String(localized: "Capture last area again")
        case .window: String(localized: "Capture window")
        case .fullScreen: String(localized: "Capture full screen")
        case .scrolling: String(localized: "Scrolling capture")
        case .delayed: String(localized: "Capture with delay")
        case .clipboard: String(localized: "Open from clipboard")
        case .ocr: String(localized: "Copy text from screen")
        case .record: String(localized: "Record screen")
        }
    }
}

final class HotKeyManager {
    static let shared = HotKeyManager()
    var onAction: ((HotKeyAction) -> Void)?

    private var refs: [EventHotKeyRef] = []
    private var handler: EventHandlerRef?

    func install() {
        if handler == nil {
            var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
            InstallEventHandler(GetApplicationEventTarget(), { _, event, _ -> OSStatus in
                var hotKeyID = EventHotKeyID()
                let status = GetEventParameter(event, EventParamName(kEventParamDirectObject), EventParamType(typeEventHotKeyID),
                                               nil, MemoryLayout<EventHotKeyID>.size, nil, &hotKeyID)
                if status == noErr, let action = HotKeyAction(rawValue: hotKeyID.id) {
                    Task { @MainActor in HotKeyManager.shared.onAction?(action) }
                }
                return noErr
            }, 1, &spec, nil, &handler)
        }
        reload()
    }

    func reload() {
        for ref in refs { UnregisterEventHotKey(ref) }
        refs.removeAll()
        guard Prefs.hotKeysEnabled else { return }
        for action in HotKeyAction.allCases {
            var ref: EventHotKeyRef?
            let id = EventHotKeyID(signature: OSType(0x5348_4B54), id: action.rawValue) // "SHKT"
            let status = RegisterEventHotKey(action.keyCode, UInt32(optionKey | shiftKey), id, GetApplicationEventTarget(), 0, &ref)
            if status == noErr, let ref { refs.append(ref) }
        }
    }
}
