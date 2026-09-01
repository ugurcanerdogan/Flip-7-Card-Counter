# Install Flip7 Card Counter

Sideload only. Not on the Play Store. App name on the phone: **Flip7 Card Counter**.

## Friends: install from GitHub

1. Open the GitHub repo in a browser **on the phone**, or download on a computer and send the file (AirDrop, Drive, USB, WhatsApp).
2. Download **[releases/Flip7CardCounter.apk](releases/Flip7CardCounter.apk)** (GitHub: open the file → **Download raw file**).
3. On the phone: **Settings → Security** (or **Apps → Special app access → Install unknown apps**).
4. Allow install for **Files**, **Chrome**, or **Drive** — whichever opened the APK.
5. Tap the APK → **Install**.
6. If Play Protect warns, **Install anyway**.

To update later, download the new APK and install over the old one (same signing key). Uninstall first only if install is rejected.

USB from a computer (optional):

```bash
adb install -r releases/Flip7CardCounter.apk
```

## Developers: build from source

Needs Flutter and an Android SDK (`flutter doctor` should show a green Android toolchain).

```bash
git clone <this-repo-url>
cd flipseven
flutter pub get
flutter test
flutter build apk --release
```

Output:

```
build/app/outputs/flutter-apk/app-release.apk
```

Copy that over `releases/Flip7CardCounter.apk` before committing a new public build.

If Flutter cannot find the SDK:

```bash
export ANDROID_HOME=/opt/homebrew/share/android-commandlinetools
flutter config --android-sdk "$ANDROID_HOME"
flutter doctor --android-licenses
```

Try the UI on a computer:

```bash
flutter run -d chrome
```
