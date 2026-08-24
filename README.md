# TradeDesk

A Flutter trading dashboard with a local mock market feed.

No backend or credentials required. Prices are generated locally every 900ms.

## Features

- Live overview for all 10 NSE instruments
- Multiple persisted watchlists with create, rename, add, reorder, and swipe-to-remove
- Buy and sell ticket with live LTP, quantity validation, balance and holding checks
- Persisted holdings, wallet balance, and order execution confirmation
- Live portfolio P&L with sorting by P&L, symbol, or current value

State is stored locally with `shared_preferences` — watchlists, holdings, and wallet balance survive app restarts.

## Run on a New Windows Device

### Prerequisites

1. **Install Git** — https://git-scm.com/download/win
2. **Install Flutter SDK** — https://docs.flutter.dev/get-started/install/windows
   - Extract to a path with no spaces, e.g. `C:\flutter`
   - Add `C:\flutter\bin` to your system `PATH`
   - Verify: `flutter --version`
3. **Install Android Studio** (for Android emulator or USB device) — https://developer.android.com/studio
   - During setup, install the Android SDK and create a virtual device (AVD)
   - Or connect a physical Android device with USB debugging enabled
4. Run `flutter doctor` and resolve any issues it reports

### Clone and Run

```bash
git clone https://github.com/ankush10abc/matchinetaskmumbai.git
cd matchinetaskmumbai
flutter pub get
flutter run
```

To target a specific device when multiple are connected:

```bash
flutter devices          # list available devices
flutter run -d <device-id>
```

### Build a Release APK

```bash
flutter build apk --release
```

Output: `build\app\outputs\flutter-apk\app-release.apk`
