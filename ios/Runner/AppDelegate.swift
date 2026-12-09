import AVFoundation
import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, AVSpeechSynthesizerDelegate {
  private let speechSynthesizer = AVSpeechSynthesizer()
  private var speechChannel: FlutterMethodChannel?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    speechSynthesizer.delegate = self
    UNUserNotificationCenter.current().delegate = self
    GeneratedPluginRegistrant.register(with: self)
    if let registrar = registrar(forPlugin: "WordlySpeech") {
      let channel = FlutterMethodChannel(name: "wordly/speech", binaryMessenger: registrar.messenger())
      speechChannel = channel
      channel.setMethodCallHandler { [weak self] call, result in
        guard call.method == "speak" else { result(FlutterMethodNotImplemented); return }
        guard let self = self, let args = call.arguments as? [String: Any],
              let text = args["text"] as? String, !text.isEmpty else {
          result(FlutterError(code: "invalid_word", message: "A word is required", details: nil)); return
        }
        do {
          try AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
          try AVAudioSession.sharedInstance().setActive(true)
          self.speechSynthesizer.stopSpeaking(at: .immediate)
          let utterance = AVSpeechUtterance(string: text)
          utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
          utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.85
          self.speechSynthesizer.speak(utterance)
          result(nil)
        } catch {
          result(FlutterError(code: "speech_failed", message: "Unable to play pronunciation", details: nil))
        }
      }
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
    releaseAudioSession(synthesizer)
  }

  func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
    releaseAudioSession(synthesizer)
  }

  private func releaseAudioSession(_ synthesizer: AVSpeechSynthesizer) {
    if !synthesizer.isSpeaking {
      try? AVAudioSession.sharedInstance().setActive(false, options: [.notifyOthersOnDeactivation])
    }
  }
}
