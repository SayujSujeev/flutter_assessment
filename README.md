## Flutter Assessment

Clean Architecture Flutter app with authentication, users list, and mocked video call using WebRTC-style APIs. Includes splash screen, app icons, and basic store-readiness.

### Build & Run
- Android (Debug):
  - Ensure Android emulator/device is connected.
  - `fvm flutter pub get`
  - `fvm flutter run -d android`
- iOS (Debug):
  - Open `ios/Runner.xcworkspace` in Xcode, set Team and run on a simulator/device; or:
  - `fvm flutter pub get`
  - `fvm flutter run -d ios`
- Web:
  - `fvm flutter run -d chrome`

Release builds:
- Android: `fvm flutter build apk --release` (uses debug signing per Gradle config for convenience)
- iOS: `fvm flutter build ios --release` then archive via Xcode

### SDK/Tooling Setup
- Flutter: Dart SDK >=3.8.1 compatible. Install Flutter and FVM.
- Android:
  - Android Studio + SDK, emulator image.
  - Gradle config uses namespace `com.sayujsujeev.flutter_assessment` and minSdk 21.
  - Permissions included: INTERNET, CAMERA, RECORD_AUDIO, POST_NOTIFICATIONS.
- iOS:
  - Xcode 14+.
  - Set Team in Xcode for code signing (Debug automatic). Bundle ID `com.sayujsujeev.flutterAssessment`.
  - `Info.plist` includes camera/microphone usage descriptions.

### Features
- Splash screen and generated app icons (`flutter_native_splash`, `flutter_launcher_icons`).
- Authentication flow with `flutter_bloc`.
- Users list feature with `UsersBloc`.
- Video call page scaffold with `VideoCallBloc` and repository abstraction.
- Mock incoming call notifications using `flutter_local_notifications` with tap-to-join.

### Running the Mock Call
- From the Users page, tap the bell icon to simulate an incoming call flow.
- Alternatively, post a local notification (sample in `CallNotificationService.showMockIncomingCall`). Tapping routes to `/videoCall`.

### Configuration
- Versioning: set `version: x.y.z+build` in `pubspec.yaml`.
- Splash/icon assets: configured to use `web/icons/Icon-512.png` and `web/icons/Icon-192.png`.
- Android signing: release temporarily uses debug signing (`build.gradle.kts`). Replace with your keystore for production.
- iOS signing: automatic; set a valid Team before archiving.

### Assumptions
- Only staging and production environments are needed; dev can reuse staging config.
- Mocked push notifications are sufficient for this assessment; no FCM/APNs integration.
- Video call uses a simplified repository; no real backend token exchange.

### Limitations
- No real push (FCM/APNs) for incoming calls; uses local notifications/navigation.
- Video call implementation is stubbed; production media handling, background modes, and callkit/connection service are not implemented.
- Minimal error handling and no offline caching.

### Scripts
- Generate icons: `fvm flutter pub run flutter_launcher_icons`
- Generate splash: `fvm flutter pub run flutter_native_splash:create`

### Project Structure
- `lib/core`: DI, errors, network, notifications.
- `lib/features/*`: clean architecture layers per feature.
