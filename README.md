# LifeDrop

A Blood Donation and Emergency Blood Request App.

## Versioning Strategy

This project follows Semantic Versioning (SemVer) for the `major.minor.patch+build` format:
- **Major**: Breaking changes.
- **Minor**: New features, backwards compatible.
- **Patch**: Bug fixes, backwards compatible.
- **Build**: Increment this number for every new build/release (e.g., `+1`, `+2`).

Current Version: `1.0.0+1`

See [CHANGELOG.md](CHANGELOG.md) for a history of changes.

---

## Getting Started

### Prerequisites
- Flutter SDK 3.19.0 or higher
- Android Studio/VS Code with Flutter extensions
- Firebase project configured with:
  - Authentication enabled (Email/Password, Google Sign-In)
  - Firestore Database
  - Cloud Functions
  - App Check (Play Integrity)
  - Cloud Messaging

### Installation

1. Clone the repository
   ```bash
   git clone <repository-url>
   cd lifedrop
   ```

2. Install dependencies
   ```bash
   flutter pub get
   ```

3. Configure Firebase
   - Replace `google-services.json` in `android/app/` with your Firebase config
   - Replace `GoogleService-Info.plist` in `ios/` with your Firebase config
   - Run `flutterfire configure` if not already configured

4. Update `lib/firebase_options.dart` with your project's configuration

5. Build and run
   ```bash
   flutter run
   ```

### Building Release Versions

To build a release APK or App Bundle:
```bash
# Release APK
flutter build apk --release

# App Bundle (for Play Store)
flutter build appbundle --release
```

### Versioning

Current version is defined in `pubspec.yaml`:
```yaml
version: 1.0.0+1
```

- Format: `<major>.<minor>.<patch>+<build_number>`
- Increment the build number for each new release: `+2`, `+3`, etc.

---

## Project Structure

```
lifedrop/
├── lib/
│   ├── main.dart                    # App entry point
│   ├── screens/                     # UI screens
│   │   ├── login_screen.dart
│   │   ├── blood_search_screen.dart
│   │   └── ...
│   ├── services/                    # Business logic
│   │   ├── auth_service.dart
│   │   └── settings_service.dart
│   ├── providers/                   # State management
│   ├── widgets/                     # Reusable UI components
│   └── theme/                       # App theming
├── functions/                       # Firebase Cloud Functions
├── android/                         # Android project files
├── ios/                             # iOS project files
├── test/                            # Unit tests
└── pubspec.yaml                     # Dependencies
```

---

## Contributing

1. Create a feature branch
2. Make your changes
3. Update CHANGELOG.md with your changes
4. Submit a pull request

---

## License

This project is licensed under the MIT License.