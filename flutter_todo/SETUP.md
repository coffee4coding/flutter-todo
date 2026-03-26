# Flutter To-Do App — Setup Guide

A simple local To-Do app for Android. No internet required. Data saved locally on device.

---

## Prerequisites by OS

### Windows

1. **Flutter SDK**
   - Download from: https://docs.flutter.dev/get-started/install/windows
   - Extract to `C:\flutter`
   - Add `C:\flutter\bin` to your PATH environment variable

2. **Android Studio**
   - Download from: https://developer.android.com/studio
   - During install, include: Android SDK, Android SDK Platform, Android Virtual Device

3. **Java (JDK 17)**
   - Bundled with Android Studio, or download from: https://adoptium.net/

4. **Git**
   - Download from: https://git-scm.com/download/win

5. **Verify setup:**
   ```
   flutter doctor
   ```

---

### macOS

1. **Flutter SDK**
   - Download from: https://docs.flutter.dev/get-started/install/macos
   - Extract and add to PATH in `~/.zshrc`:
     ```
     export PATH="$PATH:/path/to/flutter/bin"
     ```

2. **Xcode** (optional, only if you also want iOS)
   - App Store → Xcode

3. **Android Studio**
   - Download from: https://developer.android.com/studio
   - Open → More Actions → SDK Manager → install Android SDK

4. **Java (JDK 17)**
   - Install via Homebrew:
     ```
     brew install --cask temurin@17
     ```

5. **Verify setup:**
   ```
   flutter doctor
   ```

---

### Linux (Ubuntu / Debian)

1. **Dependencies**
   ```bash
   sudo apt update
   sudo apt install -y curl git unzip xz-utils zip libglu1-mesa clang cmake ninja-build pkg-config libgtk-3-dev
   ```

2. **Flutter SDK**
   ```bash
   cd ~
   git clone https://github.com/flutter/flutter.git -b stable
   echo 'export PATH="$PATH:$HOME/flutter/bin"' >> ~/.bashrc
   source ~/.bashrc
   ```

3. **Android Studio**
   - Download from: https://developer.android.com/studio
   - Or install via snap:
     ```bash
     sudo snap install android-studio --classic
     ```

4. **Java (JDK 17)**
   ```bash
   sudo apt install -y openjdk-17-jdk
   ```

5. **Verify setup:**
   ```bash
   flutter doctor
   ```

---

## Run the App

### Step 1 — Get into the project folder
```bash
cd flutter_todo
```

### Step 2 — Install Flutter packages
```bash
flutter pub get
```

### Step 3 — Connect an Android device OR start an emulator

**Option A — Physical Android device:**
- Enable Developer Options on your phone (tap "Build number" 7 times in Settings → About)
- Enable USB Debugging
- Connect via USB cable
- Run: `flutter devices` — your phone should appear

**Option B — Android Emulator:**
- Open Android Studio → Device Manager → Create Device
- Pick any phone (e.g. Pixel 6) → select a system image (API 33+) → Finish
- Start the emulator

### Step 4 — Run the app
```bash
flutter run
```

---

## Build a Release APK (to install on any Android device)

```bash
flutter build apk --release
```

The APK will be at:
```
build/app/outputs/flutter-apk/app-release.apk
```

Transfer this APK to your Android device and install it.

---

## Project Structure

```
flutter_todo/
├── lib/
│   ├── main.dart                  # App entry point
│   ├── models/
│   │   └── todo.dart              # Todo data model
│   ├── screens/
│   │   └── home_screen.dart       # Main screen
│   ├── services/
│   │   └── storage_service.dart   # Local storage (SharedPreferences)
│   └── widgets/
│       ├── todo_tile.dart         # Task list item
│       └── add_todo_sheet.dart    # Add/Edit bottom sheet
├── android/                       # Android native config
└── pubspec.yaml                   # Dependencies
```

---

## Dependencies Used

| Package              | Version  | Purpose                        |
|----------------------|----------|--------------------------------|
| shared_preferences   | ^2.2.2   | Save todos locally on device   |
| uuid                 | ^4.3.3   | Generate unique IDs for todos  |
| intl                 | ^0.19.0  | Date formatting                |

All data is stored **locally on the device** — no internet, no server, no accounts needed.

---

## Features

- ✅ Add tasks with title, note, and priority (Low / Medium / High)
- ✅ Mark tasks as done
- ✅ Edit tasks by tapping them
- ✅ Delete by swiping left or tapping the delete icon
- ✅ Filter tasks: All / Active / Done
- ✅ Clear all completed tasks at once
- ✅ Data persists across app restarts
- ✅ Light & Dark mode (follows system theme)
