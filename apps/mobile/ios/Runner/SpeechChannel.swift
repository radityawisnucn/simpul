import AVFoundation
import Flutter
import Speech

/// Apple's recogniser behind the same channel as on Android (ADR-0031,
/// ADR-0071). The app gets the words and keeps no audio.
final class SpeechChannel {
  private let channel: FlutterMethodChannel
  private let engine = AVAudioEngine()
  private var request: SFSpeechAudioBufferRecognitionRequest?
  private var task: SFSpeechRecognitionTask?
  private var result: FlutterResult?
  private var heard = ""
  private var quiet: Timer?

  /// Counts the times it listened: an answer to an older one is not wanted.
  private var turn = 0

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "id.simpul.simpul/speech", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else { return result(nil) }
      switch call.method {
      case "available":
        result(!SFSpeechRecognizer.supportedLocales().isEmpty)
      case "listen":
        self.listen(call.arguments as? String ?? "id-ID", result)
      case "finish":
        self.finish()
        result(nil)
      case "stop":
        self.end(nil)
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func listen(_ language: String, _ result: @escaping FlutterResult) {
    guard self.result == nil else {
      return result(FlutterError(code: "busy", message: nil, details: nil))
    }
    self.result = result
    heard = ""
    turn += 1
    let turn = self.turn
    SFSpeechRecognizer.requestAuthorization { status in
      AVAudioSession.sharedInstance().requestRecordPermission { allowed in
        DispatchQueue.main.async {
          // Closed while the system was asking.
          guard turn == self.turn, self.result != nil else { return }
          guard status == .authorized, allowed else { return self.fail("denied") }
          self.start(language, turn)
        }
      }
    }
  }

  private func start(_ language: String, _ turn: Int) {
    guard let recogniser = SFSpeechRecognizer(locale: Locale(identifier: language)),
      recogniser.isAvailable
    else { return fail("unavailable") }
    let request = SFSpeechAudioBufferRecognitionRequest()
    request.shouldReportPartialResults = true
    // Stays on the phone where the phone can do it.
    request.requiresOnDeviceRecognition = recogniser.supportsOnDeviceRecognition
    self.request = request
    do {
      let session = AVAudioSession.sharedInstance()
      try session.setCategory(.record, mode: .measurement, options: .duckOthers)
      try session.setActive(true, options: .notifyOthersOnDeactivation)
      let input = engine.inputNode
      let format = input.outputFormat(forBus: 0)
      guard format.sampleRate > 0, format.channelCount > 0 else { return fail("microphone") }
      input.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
        request.append(buffer)
      }
      engine.prepare()
      try engine.start()
    } catch {
      return fail("microphone")
    }
    wait(8)
    task = recogniser.recognitionTask(with: request) { [weak self] found, error in
      DispatchQueue.main.async {
        guard let self = self, turn == self.turn, self.result != nil else { return }
        if let found = found {
          self.heard = found.bestTranscription.formattedString
          self.channel.invokeMethod("heard", arguments: self.heard)
          if found.isFinal { return self.end(self.heard) }
          self.wait(2)
        }
        // Nothing said ends in an error too; so does a finish after the words.
        if error != nil { self.end(self.heard) }
      }
    }
  }

  /// Done once nothing new was heard for [seconds].
  private func wait(_ seconds: TimeInterval) {
    quiet?.invalidate()
    quiet = Timer.scheduledTimer(withTimeInterval: seconds, repeats: false) { [weak self] _ in
      self?.finish()
    }
  }

  /// No more sound; the last words are still being read.
  private func finish() {
    guard result != nil else { return }
    silence()
    let turn = self.turn
    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
      guard let self = self, turn == self.turn, self.result != nil else { return }
      self.end(self.heard)
    }
  }

  private func silence() {
    quiet?.invalidate()
    quiet = nil
    engine.inputNode.removeTap(onBus: 0)
    engine.stop()
    request?.endAudio()
  }

  private func end(_ words: String?) {
    close()?(words?.isEmpty == true ? nil : words)
  }

  private func fail(_ code: String) {
    close()?(FlutterError(code: code, message: nil, details: nil))
  }

  private func close() -> FlutterResult? {
    guard let result = result else { return nil }
    self.result = nil
    turn += 1
    if request != nil { silence() }
    task?.cancel()
    task = nil
    request = nil
    try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    return result
  }
}
