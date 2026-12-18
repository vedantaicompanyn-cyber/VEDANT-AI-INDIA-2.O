# VEDANT AI

Ek premium Flutter AI assistant app. Dark glassmorphism design, animated Orb, Gemini se jawab, voice me baat, aur alag-alag AI agents.

## Features

- **Home:** animated Orb. Tap karo aur bolo. 5 agents: Vedant, Jarvis, Friday, Vision, Ultron.
- **Voice:** awaaz se sawal poochho aur jawab sunो. Hands-free mode aur wake word (jarvis, friday, vedant).
- **Chat:** Gemini se text chat, search, copy, bol ke sunao, dobara jawab.
- **Camera Vision:** photo kheencho ya gallery se chuno aur uske bare me poochho.
- **Commands:** "WhatsApp kholo" jaise app-open commands, WhatsApp/SMS draft.
- **Tools, History, Settings:** naye design ke saath.
- **Theme aur Voice Studio:** agent ke hisaab se rang aur awaaz.
- **Aurora background:** agent badalne par background ka rang smooth badalta hai.

## Project structure

```
lib/
  main.dart
  app_shell.dart          # 4 tabs + mic overlay
  theme.dart
  models/                 # agents, voice_profiles, message
  state/                  # chat_state, assistant_state, theme_state,
                          # voice_studio, nav_state
  services/               # Gemini, voice_service, command_service
  screens/                # home, chat, tools, history, settings, vision
  widgets/                # glass, orb, aurora_nav_bar, listening_overlay
tools/
  patch_manifest.py       # build ke time Android Manifest me permissions jodta hai
.github/workflows/        # APK build
```

## Setup

### 1. Gemini API key

[Google AI Studio](https://aistudio.google.com/) se API key banao.

GitHub repo me: **Settings → Secrets and variables → Actions → New repository secret**

- Name: `GEMINI_API_KEY`
- Value: tumhari key

Local run ke liye:

```bash
flutter run --dart-define=GEMINI_API_KEY=tumhari_key
```

### 2. Dependencies

```bash
flutter pub get
```

Zaroori packages: `provider`, `shared_preferences`, `speech_to_text`, `flutter_tts`, `http`, `image_picker`.

### 3. Android permissions

Ye permissions chahiye:

- `RECORD_AUDIO` (mic)
- `INTERNET`
- `BLUETOOTH`
- `CAMERA` (Vision ke liye)
- `<queries>` me `android.speech.RecognitionService`

Agar `android/` folder repo me nahi hai, to workflow `flutter create` se banata hai, aur `tools/patch_manifest.py` ye cheezein Manifest me jodti hai.

## APK banana (GitHub Actions)

1. Code push karo.
2. Repo ke **Actions** tab me latest run kholo.
3. Run hara ✅ hone par neeche **Artifacts** se APK download karo.
4. Pehle purani app uninstall karo, phir naya APK install karo.

## Troubleshooting

| Problem | Kya karein |
|---|---|
| Mic "SUN RAHA HU" dikhata hai par jawab nahi aata | Manifest me `RECORD_AUDIO` aur `<queries>` check karo. Phone me Google app aur Speech Services update karo. |
| Permission popup nahi aata | Naya APK install karne se pehle purani app uninstall karo. |
| "API key set nahi hai" | GitHub secret `GEMINI_API_KEY` check karo. |
| Background me dane dikhte hain | `lib/widgets/glass.dart` ka naya version use karo (grain hata hua). |
| Build fail | Actions log me `Error:` wali line dhundho. |

## Roadmap

- [ ] Phone Control (torch, volume)
- [ ] Media Control
- [ ] History aur Smart Memory ka naya design
- [ ] Mic ka asli level waveform

## License

Private project. Sab haq surakshit.
