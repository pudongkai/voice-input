import AVFoundation
import Cocoa
import Speech

enum Permissions {
    static var microphoneGranted: Bool {
        AVCaptureDevice.authorizationStatus(for: .audio) == .authorized
    }

    static var speechGranted: Bool {
        SFSpeechRecognizer.authorizationStatus() == .authorized
    }

    static var accessibilityGranted: Bool {
        AXIsProcessTrusted()
    }

    /// macOS 27 起，系统设置把原「辅助功能」授权列表改名为「系统与 App 保护覆盖」，
    /// 新的「无障碍」页只收录无障碍类 App；底层仍是同一项 TCC 权限，提示文字按系统版本取对应名称。
    static var accessibilityName: String {
        if #available(macOS 27, *) {
            return L("系统与 App 保护覆盖", "System & App Protection Override")
        }
        return L("辅助功能", "Accessibility")
    }

    /// 在设置页里找到 VoiceInput 的说明。macOS 27 的列表里可以按 App 限定可控制的范围，
    /// 而本 App 要往任意前台窗口输入文字，所以需要「控制整台 Mac 和所有 App」。
    static var accessibilityGrantHint: String {
        if #available(macOS 27, *) {
            return L("在「隐私与安全性 → 系统与 App 保护覆盖」中打开 VoiceInput，并选择「控制整台 Mac 和所有 App」",
                     "In Privacy & Security → System & App Protection Override, turn on VoiceInput and choose “Control Your Entire Mac and All Apps”")
        }
        return L("在「隐私与安全性 → 辅助功能」中打开 VoiceInput", "In Privacy & Security → Accessibility, turn on VoiceInput")
    }

    static func requestMicrophone() {
        guard AVCaptureDevice.authorizationStatus(for: .audio) == .notDetermined else { return }
        AVCaptureDevice.requestAccess(for: .audio) { granted in
            Log.write("microphone access granted=\(granted)")
        }
    }

    static func requestSpeech() {
        guard SFSpeechRecognizer.authorizationStatus() == .notDetermined else { return }
        SFSpeechRecognizer.requestAuthorization { status in
            Log.write("speech authorization status=\(status.rawValue)")
        }
    }

    static func promptAccessibility() {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        AXIsProcessTrustedWithOptions(options)
    }

    static func openMicrophoneSettings() {
        open("x-apple.systempreferences:com.apple.preference.security?Privacy_Microphone")
    }

    static func openSpeechSettings() {
        open("x-apple.systempreferences:com.apple.preference.security?Privacy_SpeechRecognition")
    }

    /// macOS 27 上这个锚点会打开「系统与 App 保护覆盖」页。
    static func openAccessibilitySettings() {
        open("x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")
    }

    /// 语音识别要求系统的「听写」或「Siri」至少开启一个，两者的开关都记在这个偏好域里。
    static var dictationEnabled: Bool {
        let defaults = UserDefaults(suiteName: "com.apple.assistant.support")
        return defaults?.bool(forKey: "Dictation Enabled") == true
            || defaults?.bool(forKey: "Assistant Enabled") == true
    }

    /// 系统设置 → 键盘，「听写」开关在这一页。
    static func openDictationSettings() {
        open("x-apple.systempreferences:com.apple.Keyboard-Settings.extension")
    }

    /// 系统「Siri」和「听写」都关闭时，语音识别会直接拒绝请求。
    static func isDictationDisabledError(_ error: Error) -> Bool {
        let nsError = error as NSError
        if nsError.domain == "kLSRErrorDomain" && nsError.code == 201 { return true }
        return nsError.localizedDescription.contains("Dictation are disabled")
    }

    private static func open(_ string: String) {
        guard let url = URL(string: string) else { return }
        NSWorkspace.shared.open(url)
    }
}
