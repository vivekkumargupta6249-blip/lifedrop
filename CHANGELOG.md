# Changelog

All notable changes to the LifeDrop Blood Donation app will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-12-18

### Added
- Initial release of LifeDrop app
- Blood donation and emergency blood request functionality
- User authentication (Email/Password and Google Sign-In)
- Blood group search with donor filtering
- Nearby donors map with location-based markers
- Push notifications for emergency blood requests
- Profile management for donors
- Settings for privacy controls (location sharing toggle)
- Dark/Light mode support
- Multi-language support
- PDF generation for donation history reports
- Rate limiting to prevent abuse

### Security
- Firebase App Check integration for backend protection
- Immutable user ID in Firestore (IDOR prevention)
- PII protection (phone numbers hidden in search results)
- Default `isLocationVisible: false` for privacy
- Generic error messages to prevent information leakage
- Firestore security rules for data protection

### Changed
- Fixed broken icons by enabling Material Design in pubspec.yaml
- Fixed Google Sign-In compatibility (downgraded to v6.3.0)
- Removed phone numbers from blood search results for privacy
- Blood search now properly filters by visible location status
- Location updates happen silently during login (non-blocking)

### Dependencies
- firebase_core: ^5.3.0
- firebase_auth: ^7.2.0
- google_sign_in: ^6.3.0 (pinned for stability)
- cloud_firestore: ^7.3.0
- firebase_messaging: ^17.2.0
- firebase_app_check: ^0.5.3
- cloud_functions: ^7.2.0
- flutter_local_notifications: ^23.2.0
- google_maps_flutter: ^2.12.2
- geolocator: ^14.0.1
- provider: ^6.1.5

### Planned for Future Releases
- [ ] Blood bank inventory management
- [ ] Hospital registration for blood requests
- [ ] Donor rating/review system
- [ ] Appointment booking for donations
- [ ] Analytics dashboard for administrators
- [ ] Emergency contact integration
- [ ] Blood donation history certificates

---