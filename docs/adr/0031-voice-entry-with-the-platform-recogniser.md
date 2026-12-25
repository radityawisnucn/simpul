# ADR-0031: Voice entry uses the platform's speech recogniser

Date: 2026-12-25. Status: Accepted (owner asked for voice entry in chat on 2026-12-25; no dependency added).

## Decision
- Android: `RecognizerIntent.ACTION_RECOGNIZE_SPEECH` over a method channel. The system shows its own dialog and records, so the app asks for no microphone permission.
- Web: the browser's `SpeechRecognition` where it exists. Where neither exists, the Voice row is not shown.
- The transcript goes into the quick add line and is read by the same parser (BR-47). Nothing is saved until the user confirms.

## Consequences
- The audio is handled by the phone's or browser's speech service, which may send it to its vendor. Simpul never receives or stores audio; the voice sheet says so.
- Firefox and some Android phones have no recogniser.

## Alternatives
- The `speech_to_text` package: a dependency and a microphone permission for the same system service.
- Our own transcription: cost, and audio on our server.
