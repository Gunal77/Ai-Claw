# AI Claw — Flutter Voice Assistant App

A Flutter mobile app that gives you a **voice interface** to your
OpenClaw productivity assistant, plus a visual **architecture chart**.

---

## Features

| Screen | What it does |
|---|---|
| 🎙️ Voice | Tap mic → speak → OpenClaw processes → reply spoken aloud |
| 📊 Chart | Full architecture diagram of your assistant setup |
| ⚙️ Settings | Configure gateway IP, port, auth token |

---

## App structure

```
mobile_app/
├── pubspec.yaml                    # Dependencies
├── lib/
│   ├── main.dart                   # App entry, theme, bottom nav
│   ├── screens/
│   │   ├── home_screen.dart        # Voice assistant (mic + chat)
│   │   ├── chart_screen.dart       # Architecture chart
│   │   └── settings_screen.dart    # Gateway settings
│   ├── widgets/
│   │   ├── waveform_widget.dart    # Animated listening waveform
│   │   └── chat_bubble.dart        # User / assistant chat bubbles
│   └── services/
│       └── openclaw_service.dart   # HTTP calls to OpenClaw gateway
└── ANDROID_PERMISSIONS.txt         # Permissions to add to manifest
```

---

## How to run

### 1. Create the Flutter project scaffold
```bash
cd C:\projects-Learning\ai-claw\mobile_app
flutter create . --project-name ai_claw_assistant
```
This generates the android/ folder and boilerplate.

### 2. Add Android permissions
Open `android/app/src/main/AndroidManifest.xml` and add the permissions
listed in ANDROID_PERMISSIONS.txt

### 3. Install dependencies
```bash
flutter pub get
```

### 4. Configure gateway IP in the app
- Run the app on your Android phone
- Go to **Settings** tab
- Set Gateway Host to your **PC's local IP** (e.g. 192.168.1.x)
  Find it with: `ipconfig` on Windows → look for IPv4 Address
- Port: 18789
- Paste your token from the OpenClaw Web UI URL

### 5. Make sure OpenClaw gateway is running on your PC
```bash
openclaw status       # should say "running"
openclaw doctor       # should show no errors
```

### 6. Run the app
```bash
# On a connected Android phone (USB or wireless debug):
flutter run

# Build APK to install directly:
flutter build apk --release
# APK will be at: build/app/outputs/flutter-apk/app-release.apk
```

---

## Voice flow

```
You speak → Android STT (Google) → text
         → HTTP POST to OpenClaw gateway (your PC)
         → Claude AI processes it
         → OpenClaw returns reply text
         → Flutter TTS speaks the reply aloud
```

---

## Troubleshooting

**"Could not reach gateway"**
- Make sure phone and PC are on the same Wi-Fi network
- Check `openclaw status` is running on your PC
- Use your PC's local IP (192.168.x.x), not 127.0.0.1 (that's the phone itself)
- `android:usesCleartextTraffic="true"` must be in AndroidManifest.xml

**Mic not working**
- Grant microphone permission when the app asks
- Or go to Android Settings → Apps → AI Claw → Permissions → Microphone

**No speech recognition**
- Make sure Google app / Google Speech Services is installed on your Android
