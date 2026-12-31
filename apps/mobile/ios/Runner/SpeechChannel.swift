import AVFoundation
import Flutter
import Speech

/// Apple's recogniser behind the same channel as on Android (ADR-0031,
/// ADR-0071). The app gets the words. The sound stays in memory until it was
/// read in every language asked for, and is dropped then (ADR-0076).
final class SpeechChannel {
  private let channel: FlutterMethodChannel
  private let engine = AVAudioEngine()
  private var request: SFSpeechAudioBufferRecognitionRequest?
  private var task: SFSpeechRecognitionTask?
  private var result: FlutterResult?
  private var quiet: Timer?

  private var languages: [String] = []
  private var names: [String] = []

  /// Every reading so far, and the best of the language being read.
  private var readings: [String] = []
  private var heard: [String] = []

  /// A language could not be read, which is not the same as silence.
  private var broke = false

  /// What was recorded, for the languages after the first.
  private let sound = Recording()

  /// The microphone is on. Not `engine.isRunning`: a phone call stops the
  /// engine and leaves the tap, and a second one would crash.
  private var tapped = false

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
        let asked = call.arguments as? [String: Any]
        self.languages = asked?["languages"] as? [String] ?? ["id-ID"]
        self.names = asked?["names"] as? [String] ?? []
        self.listen(result)
      case "finish":
        self.finish()
        result(nil)
      case "stop":
        self.end([])
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func listen(_ result: @escaping FlutterResult) {
    guard self.result == nil else {
      return result(FlutterError(code: "busy", message: nil, details: nil))
    }
    self.result = result
    readings = []
    heard = []
    broke = false
    sound.clear()
    turn += 1
    let turn = self.turn
    SFSpeechRecognizer.requestAuthorization { status in
      AVAudioSession.sharedInstance().requestRecordPermission { allowed in
        DispatchQueue.main.async {
          // Closed while the system was asking.
          guard turn == self.turn, self.result != nil else { return }
          guard status == .authorized, allowed else { return self.fail("denied") }
          self.start(turn)
        }
      }
    }
  }

  private func recogniser(_ language: String) -> SFSpeechRecognizer? {
    guard let found = SFSpeechRecognizer(locale: Locale(identifier: language)), found.isAvailable
    else { return nil }
    return found
  }

  private func ask(_ recogniser: SFSpeechRecognizer) -> SFSpeechAudioBufferRecognitionRequest {
    let request = SFSpeechAudioBufferRecognitionRequest()
    request.contextualStrings = names
    // Stays on the phone where the phone can do it.
    request.requiresOnDeviceRecognition = recogniser.supportsOnDeviceRecognition
    return request
  }

  private func start(_ turn: Int) {
    // The first language there is a recogniser for is the one to follow live.
    while let language = languages.first, recogniser(language) == nil { languages.removeFirst() }
    guard let language = languages.first, let recogniser = recogniser(language) else {
      return fail("unavailable")
    }
    languages.removeFirst()
    let request = ask(recogniser)
    request.shouldReportPartialResults = true
    self.request = request
    do {
      let session = AVAudioSession.sharedInstance()
      try session.setCategory(.record, mode: .measurement, options: .duckOthers)
      try session.setActive(true, options: .notifyOthersOnDeactivation)
      let input = engine.inputNode
      let format = input.outputFormat(forBus: 0)
      guard format.sampleRate > 0, format.channelCount > 0 else { return fail("microphone") }
      let keeps = !languages.isEmpty
      input.installTap(onBus: 0, bufferSize: 1024, format: format) { [sound] buffer, _ in
        request.append(buffer)
        if keeps { sound.add(buffer) }
      }
      tapped = true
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
          self.heard = Self.all(found)
          self.channel.invokeMethod("heard", arguments: self.heard.first ?? "")
          if found.isFinal { return self.next() }
          self.wait(2)
        }
        // Nothing said ends in an error too; so does a finish after the words.
        if let error = error as NSError? {
          // 1110: Apple's "no speech detected".
          self.broke = self.heard.isEmpty && error.code != 1110
          self.next()
        }
      }
    }
  }

  /// The best reading first, then what else it may have been.
  private static func all(_ found: SFSpeechRecognitionResult) -> [String] {
    var out = [found.bestTranscription.formattedString]
    for other in found.transcriptions.prefix(4) where !out.contains(other.formattedString) {
      out.append(other.formattedString)
    }
    return out.filter { !$0.isEmpty }
  }

  /// Reads what was recorded again in the next language, or is done.
  private func next() {
    silence()
    task?.cancel()
    task = nil
    request = nil
    readings += heard.filter { !readings.contains($0) }
    heard = []
    turn += 1
    let turn = self.turn
    // Nothing was said in the first: nothing to read again.
    guard !readings.isEmpty || broke, !languages.isEmpty else {
      return readings.isEmpty && broke ? fail("unread") : end(readings)
    }
    guard let recogniser = recogniser(languages.removeFirst()) else { return next() }
    let request = ask(recogniser)
    request.shouldReportPartialResults = false
    self.request = request
    sound.buffers.forEach(request.append)
    request.endAudio()
    task = recogniser.recognitionTask(with: request) { [weak self] found, error in
      DispatchQueue.main.async {
        guard let self = self, turn == self.turn, self.result != nil else { return }
        if let found = found { self.heard = Self.all(found) }
        if error != nil || found?.isFinal == true { self.next() }
      }
    }
    // A slow second reading is not worth waiting for.
    DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) { [weak self] in
      guard let self = self, turn == self.turn, self.result != nil else { return }
      self.next()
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
    guard result != nil, tapped else { return }
    silence()
    let turn = self.turn
    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
      guard let self = self, turn == self.turn, self.result != nil else { return }
      self.next()
    }
  }

  private func silence() {
    quiet?.invalidate()
    quiet = nil
    guard tapped else { return }
    tapped = false
    engine.inputNode.removeTap(onBus: 0)
    engine.stop()
    request?.endAudio()
  }

  private func end(_ words: [String]) {
    close()?(words)
  }

  private func fail(_ code: String) {
    close()?(FlutterError(code: code, message: nil, details: nil))
  }

  private func close() -> FlutterResult? {
    guard let result = result else { return nil }
    self.result = nil
    turn += 1
    silence()
    task?.cancel()
    task = nil
    request = nil
    sound.clear()
    try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    return result
  }
}

/// Copies of the sound: the engine reuses its own buffers. It is filled on the
/// audio thread and read on the main one.
private final class Recording {
  private let lock = NSLock()
  private var kept: [AVAudioPCMBuffer] = []
  private var seconds = 0.0

  /// As long as Apple's recogniser takes.
  private static let most = 55.0

  var buffers: [AVAudioPCMBuffer] {
    lock.lock()
    defer { lock.unlock() }
    return kept
  }

  func clear() {
    lock.lock()
    defer { lock.unlock() }
    kept = []
    seconds = 0
  }

  func add(_ buffer: AVAudioPCMBuffer) {
    guard let copy = AVAudioPCMBuffer(pcmFormat: buffer.format, frameCapacity: buffer.frameLength)
    else { return }
    copy.frameLength = buffer.frameLength
    let from = UnsafeMutableAudioBufferListPointer(buffer.mutableAudioBufferList)
    let to = UnsafeMutableAudioBufferListPointer(copy.mutableAudioBufferList)
    for (a, b) in zip(from, to) {
      if let source = a.mData, let target = b.mData {
        memcpy(target, source, Int(min(a.mDataByteSize, b.mDataByteSize)))
      }
    }
    lock.lock()
    defer { lock.unlock() }
    guard seconds < Self.most else { return }
    seconds += Double(buffer.frameLength) / buffer.format.sampleRate
    kept.append(copy)
  }
}
