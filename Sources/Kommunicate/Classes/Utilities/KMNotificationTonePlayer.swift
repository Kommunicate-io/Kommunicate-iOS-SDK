//
//  KMNotificationTonePlayer.swift
//  Kommunicate
//

import AudioToolbox
import Foundation
import KommunicateCore_iOS_SDK

final class KMNotificationTonePlayer {
    static let shared = KMNotificationTonePlayer()

    enum Tone: String, CaseIterable {
        case eventually
        case subtle
        case intuition
        case light
        case openEnded = "open_ended"

        var fileName: String {
            return "km_notification_\(rawValue)"
        }

        init(dashboardValue: String?) {
            let value = dashboardValue?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() ?? ""
            switch value {
            case "default":
                self = .eventually
            case "choose_me":
                self = .subtle
            default:
                self = Tone(rawValue: value) ?? .subtle
            }
        }
    }

    private var soundIds: [Tone: SystemSoundID] = [:]
    private let queue = DispatchQueue(label: "io.kommunicate.notificationTone")

    private init() {}

    func playNewMessageTone() {
        let mode = Int(KMCoreUserDefaultsHandler.getNotificationMode())
        guard mode != Int(AL_NOTIFICATION_DISABLE_SOUND.rawValue),
              mode != Int(AL_NOTIFICATION_DISABLE.rawValue)
        else { return }

        let defaults = KMAppUserDefaultHandler.shared
        guard defaults.notificationVolume > 0 else { return }

        let tone = Tone(dashboardValue: defaults.notificationTone)
        queue.async { [weak self] in
            guard let soundId = self?.soundId(for: tone) else { return }
            AudioServicesPlaySystemSound(soundId)
        }
    }

    private func soundId(for tone: Tone) -> SystemSoundID? {
        if let soundId = soundIds[tone] {
            return soundId
        }
        guard let url = Bundle.kommunicate.url(forResource: tone.fileName, withExtension: "caf") else {
            print("Kommunicate: notification tone file \(tone.fileName).caf not found")
            return nil
        }
        var soundId: SystemSoundID = 0
        guard AudioServicesCreateSystemSoundID(url as CFURL, &soundId) == kAudioServicesNoError else {
            return nil
        }
        soundIds[tone] = soundId
        return soundId
    }
}
