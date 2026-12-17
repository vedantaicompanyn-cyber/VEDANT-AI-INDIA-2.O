# VEDANT AI (JARVIS Assistant)

[![Build APK](https://github.com/vedantaicompanyn-cyber/VEDANT-AI-INDIAN-/actions/workflows/build.yml/badge.svg)](https://github.com/vedantaicompanyn-cyber/VEDANT-AI-INDIAN-/actions/workflows/build.yml)
![Flutter](https://img.shields.io/badge/Flutter-stable-02569B?logo=flutter)
![Platform](https://img.shields.io/badge/Platform-Android-3DDC84?logo=android)
![AI](https://img.shields.io/badge/AI-Gemini-8E75B2)

A futuristic, voice-first AI assistant for Android, built with Flutter and powered by the Google Gemini API. The app ships with six distinct AI agents. Each agent has its own animated Orb, color theme, personality, voice speed and pitch. Tap the Orb (or the center mic button) and talk. The assistant listens, thinks and answers out loud, in Hindi, English or Hinglish.

> **Hinglish quick note:** Yeh app ek Iron Man jaisa AI assistant hai. Mic dabao, bolo, aur agent jawab bolkar sunayega. Neeche APK banane ka poora tarika (GitHub Actions se, bina PC ke) diya hai.

---

## Table of Contents

1. [Features](#features)
2. [AI Agents](#ai-agents)
3. [App Navigation](#app-navigation)
4. [Tech Stack](#tech-stack)
5. [Project Structure](#project-structure)
6. [Architecture](#architecture)
7. [Getting Started](#getting-started)
8. [Build the APK with GitHub Actions](#build-the-apk-with-github-actions)
9. [Build Locally](#build-locally)
10. [Configuration](#configuration)
11. [Permissions](#permissions)
12. [Troubleshooting](#troubleshooting)
13. [Security Notes](#security-notes)
14. [Known Limitations](#known-limitations)
15. [Roadmap](#roadmap)
16. [Contributing](#contributing)
17. [License](#license)

---

## Features

**Voice assistant**
- Tap the Orb or the center mic button to start listening on the Home screen. There is no separate mic screen.
- Live transcript while you speak, then a spoken reply.
- Orb states: idle, listening, thinking and speaking, each with its own animation.
- Silent or empty input gets no reply.
- Tap again at any time to interrupt and stop.

**Six AI agents**
- Per-agent personality (system prompt), Orb style, colors, voice speed and pitch.
- Switch agents from the Home screen, the Chat screen or Settings.

**Chat**
- Text chat powered by Gemini with the last 20 messages as context.
- Agent chips, typing indicator and a mic that opens an Orb overlay.
- Voice and text conversations share the same history.

**Tools**
- Animated tool cards, each with its own motion graphic.
- **App Builder:** describe an app and get Flutter code (copy button).
- **Website Builder:** describe a site and get a single HTML file, with a live in-app preview.
- **Open Apps / Messages:** launch WhatsApp, Instagram, YouTube, Maps, Dialer and SMS.
- **Smart Memory** and **Theme & Agent** shortcuts.

**History and memory**
- **App History:** every chat is saved on the device. Tap to read it and swipe to delete.
- **Smart Memory:** say "yaad rakh meri car red hai" (or "remember that ...") and the agent remembers it. Memories are added to every future prompt and can be edited or cleared.

**Settings**
- Agent picker with live Orb previews.
- Per-agent voice speed and pitch.
- Reply length (short, normal, detailed).
- Listening language (Hindi/Hinglish or English).
- Premium test toggle and history cleanup.

**Premium (demo)**
- VEDANT and JARVIS are free. FRIDAY, VISION, ULTRON, KAREN, App Builder, Website Builder and Camera Vision are locked behind a premium sheet.
- The "Upgrade" button is currently a **test unlock**. Real billing is not implemented yet.

---

## AI Agents

| Agent | Short name | Style | Orb | Tier |
|---|---|---|---|---|
| VEDANT (default) | VEDA | Calm, wise, warm companion | Rotating petals (gold and cyan) | Free |
| JARVIS | J.A.R.V.I.S. | Witty, polished, calls you "Boss" | Arc-reactor rings (cyan) | Free |
| FRIDAY | F.R.I.D.A.Y. | Friendly, upbeat, fast | Radial waveform bars (orange and pink) | Premium |
| VISION | V.I.S.I.O.N. | Gentle, thoughtful, philosophical | Rotating hexagon gem (gold and green) | Premium |
| ULTRON | U.L.T.R.O.N. | Dramatic, sarcastic, still helpful | Spiked ring (red) | Premium |
| KAREN | K.A.R.E.N. | Cheerful, short status-style answers | Scanning sphere (mint) | Premium |

---

## App Navigation

Five-position bottom bar:

```
[ Home ]  [ Chat ]  [ MIC ]  [ Tools ]  [ History ]
```

- **Home:** large Orb, agent name, live transcript, quick agent switcher, settings and new-chat buttons.
- **Chat:** text conversation with agent chips.
- **Center mic:** jumps to Home and starts or stops the Orb.
- **Tools:** animated tool grid.
- **History:** two tabs, App History and Smart Memory.
- **Settings:** opened from the gear icon on Home, or from the Theme & Agent tool.

---

## Tech Stack

| Area | Package or service |
|---|---|
| Framework | Flutter (stable channel), Dart 3 |
| State management | `provider` |
| AI | Google Gemini API (REST via `http`) |
| Speech to text | `speech_to_text` |
| Text to speech | `flutter_tts` |
| Local storage | `shared_preferences` |
| App launching | `url_launcher` |
| Website preview | `webview_flutter` |
| Fonts | `google_fonts` |
| CI/CD | GitHub Actions |

---

## Project Structure

```
.
├── .github/workflows/build.yml     # CI: builds the release APK
├── pubspec.yaml
├── README.md
└── lib/
    ├── main.dart                   # App entry, providers
    ├── theme.dart                  # Colors and dark theme
    ├── app_shell.dart              # 5-position bottom bar + mic button
    ├── models/
    │   ├── agents.dart             # The 6 agents (prompt, colors, voice)
    │   └── message.dart            # ChatMessage, ChatSession (JSON)
    ├── services/
    │   ├── gemini_service.dart     # Gemini REST client
    │   └── voice_service.dart      # STT + TTS wrapper
    ├── state/
    │   ├── assistant_state.dart    # Orb state machine (listen, think, speak)
    │   └── chat_state.dart         # Chat, memory, history, settings, persistence
    ├── widgets/
    │   ├── orb.dart                # 6 animated Orb painters
    │   └── premium_sheet.dart      # Upgrade bottom sheet
    └── screens/
        ├── home_screen.dart
        ├── chat_screen.dart
        ├── tools_screen.dart       # Tool grid + animated tool icons
        ├── builder_screen.dart     # App and Website builder
        ├── history_screen.dart     # App History + Smart Memory
        ├── settings_screen.dart
        └── open_apps_screen.dart
```

---

## Architecture

```
 Mic tap ──► AssistantState.toggleMic()
                │
                ├─ VoiceService.listen()      (speech_to_text)  → Orb: listening
                ├─ ChatState.sendMessage()    (Gemini REST)     → Orb: thinking
                │       └─ agent prompt + reply length + memories + last 20 messages
                └─ VoiceService.speak()       (flutter_tts)     → Orb: speaking
                         └─ per-agent rate and pitch
```

- `ChatState` owns messages, saved sessions, memories, selected agent, premium flag, reply style, locale and per-agent voice settings. All of it is persisted with `shared_preferences`.
- `AssistantState` is a small state machine that drives the Orb and talks to `VoiceService` and `ChatState`.
- Every agent's Orb is drawn with a single `CustomPainter` that switches on the agent's `OrbStyle`.

---

## Getting Started

### Prerequisites

- A [Google AI Studio](https://aistudio.google.com) account and a **Gemini API key**
- A GitHub account (for the no-PC build), or Flutter (stable) with the Android SDK for local builds
- An Android phone (Android 7.0 or newer recommended)

### Clone

```bash
git clone https://github.com/vedantaicompanyn-cyber/VEDANT-AI-INDIAN-.git
cd VEDANT-AI-INDIAN-
```

---

## Build the APK with GitHub Actions

No computer setup is needed. GitHub builds the APK for you.

1. Open **Settings → Secrets and variables → Actions** in your repository.
2. Click **New repository secret**, set the name to `GEMINI_API_KEY` and paste your key.
3. Open the **Actions** tab, choose **Build APK**, click **Run workflow** and select the `main` branch.
4. Wait 5 to 10 minutes. When the run shows a green check, open it and download `jarvis-apk-<run number>` from **Artifacts**.
5. Unzip the download and install `app-release.apk` on your phone. You may need to allow **Install unknown apps**.

The workflow:
- Sets up Java 17 and the stable Flutter SDK.
- Generates the Android platform files with `flutter create`.
- Injects the required permissions into `AndroidManifest.xml`.
- Builds a release APK with your key passed through `--dart-define`.
- Uploads the APK as a build artifact.

---

## Build Locally

```bash
flutter create --platforms=android --project-name jarvis_app .
flutter pub get
flutter run --dart-define=GEMINI_API_KEY=YOUR_KEY
```

Release build:

```bash
flutter build apk --release --dart-define=GEMINI_API_KEY=YOUR_KEY
```

You must add the permissions listed in the next section to `android/app/src/main/AndroidManifest.xml`. The CI workflow does this automatically.

---

## Configuration

| Setting | Where | Notes |
|---|---|---|
| Gemini API key | GitHub secret `GEMINI_API_KEY`, or `--dart-define` | Required for chat, voice and builders |
| Gemini model | `GeminiService.model` in `lib/services/gemini_service.dart` | Change it to any model your key can use |
| Agent prompts, colors, voice defaults | `lib/models/agents.dart` | Add or edit agents here |
| Listening language | Settings → Sunne ki bhasha | `hi_IN` (default) or `en_IN` |

---

## Permissions

The CI workflow adds these automatically.

| Permission or query | Why |
|---|---|
| `INTERNET` | Gemini API calls and the website preview |
| `RECORD_AUDIO` | Speech recognition |
| `BLUETOOTH`, `BLUETOOTH_ADMIN` | Bluetooth headset support for voice |
| `queries`: `RecognitionService`, `TTS_SERVICE` | Required on Android 11+ to find the speech and TTS engines |
| `queries`: `https`, `whatsapp`, `instagram`, `geo`, `tel`, `sms` | Required on Android 11+ to open other apps |

---

## Troubleshooting

| Problem | Fix |
|---|---|
| Build fails in `actions/checkout` with `couldn't find remote ref` | The run points to a commit that no longer exists. Do not use "Re-run jobs". Start a fresh run with **Run workflow**, or make a new commit. |
| Build fails at `flutter pub get` | `pubspec.yaml` is missing or has an indentation error. Check that every dependency is aligned under `dependencies:`. |
| Build fails at `APK build` with a Dart error | Open the failed step, find the first red `Error:` line (file name and line number) and fix that file. |
| Workflow does not start on push | The workflow triggers on branch `main`. If your default branch has another name, update `branches: [main]` in `build.yml`. |
| App says "API key set nahi hai" | The `GEMINI_API_KEY` secret is missing or misspelled. Add it and build again. |
| Error 404 or "model not found" | Update `GeminiService.model` to a model available to your key. |
| Mic does nothing | Allow the microphone permission. Make sure Google's speech service is installed and enabled. |
| No spoken reply | Install or enable a text-to-speech engine (Google Speech Services) and download the Hindi voice data. |
| Website preview is blank | Wait for the code to finish generating, then open the **Preview** tab. |

---

## Security Notes

- A key embedded in an APK can be extracted. Use this build only for personal testing.
- Before publishing on the Play Store, move Gemini calls behind your own backend (or use Firebase AI Logic) so the key never ships inside the app.
- Never commit your API key to the repository. Keep it only in GitHub Secrets.
- Add API key restrictions and quotas in Google AI Studio.

---

## Known Limitations

- **Listening language:** speech recognition works in one language at a time (Hindi/Hinglish or English, selectable in Settings). Spoken replies pick Hindi or English automatically from the reply text.
- **Offline use:** speech recognition can work offline only if the offline language pack is installed on the phone. Gemini replies always need internet.
- **Speaker verification and wake word:** "respond only to my voice" and a "Hey VEDA" wake word are not implemented.
- **Phone Control, Media Control and Camera Vision:** the tool cards exist but show a "coming soon" screen. They need native Android integration (Accessibility service, media session, camera plus multimodal Gemini).
- **Messages:** the app opens WhatsApp, Instagram and SMS but does not send messages automatically.
- **Premium:** the upgrade is a local test unlock. There is no real payment.
- **Platform:** only Android is configured.

---

## Roadmap

- [ ] Camera Vision with Gemini multimodal input
- [ ] Phone Control (Wi-Fi, brightness, Do Not Disturb) through an Accessibility service
- [ ] Media control (play, pause, next, volume)
- [ ] Wake word ("Hey VEDA") and speaker verification
- [ ] Voice-driven theme switching
- [ ] Real Premium billing (Google Play Billing)
- [ ] Backend proxy for the Gemini key
- [ ] Light theme
- [ ] Streaming responses
- [ ] Export and backup of memory and history

---

## Contributing

1. Fork the repository.
2. Create a branch: `git checkout -b feature/your-feature`.
3. Commit your changes: `git commit -m "Add your feature"`.
4. Push the branch and open a Pull Request.

Please keep new code null-safe, and run `flutter analyze` before opening a PR.

---

## License

No license has been chosen yet. Add a `LICENSE` file (for example MIT) to state how others may use this project. Until then, all rights are reserved by the author.

---

Built with Flutter and Gemini.
