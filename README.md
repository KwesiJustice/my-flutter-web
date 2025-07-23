# pos
 
A Flutter-based Point of Sale (POS) system.

This project is a starting point for a feature-rich POS application using Firebase for backend services.

## Features

- **Authentication**: User sign-up and sign-in with email/password and Google.
- **Role-Based Access Control**: Differentiated access levels for Admins, Cashiers, and Customers.
- **Firestore Backend**: Secure and scalable data storage for users, products, and transactions.

## Getting Started

### Prerequisites

- Flutter SDK (version >=3.1.3)
- A configured Firebase project

### Installation & Setup

1.  Clone the repository: `git clone <repository-url>`
2.  Configure your Firebase project for Android, iOS/macOS, and Web.
3.  Install dependencies: `flutter pub get`
4.  For macOS, initialize pods: `cd macos && pod install`
5.  Run the app: `flutter run`

## Production Build & Distribution

### Android
- For a production-ready build, ensure you have a keystore and update `android/app/build.gradle`:
  - Enable `minifyEnabled` and `shrinkResources` for release.
  - Add a `proguard-rules.pro` file for code obfuscation.
  - Uncomment and configure the `signingConfig` for release builds.
- Build a release APK or App Bundle:
  ```sh
  flutter build apk --release --obfuscate --split-debug-info=/<project-root>/debug-info
  flutter build appbundle --release --obfuscate --split-debug-info=/<project-root>/debug-info
  ```

### iOS
- Set up code signing in Xcode (Certificates, Provisioning Profiles).
- Archive and distribute via Xcode or use `flutter build ios --release`.

### Web
- Build for production:
  ```sh
  flutter build web --release
  ```
- Deploy to Firebase Hosting or your preferred provider.

### General
- Test on all target platforms and devices.
- Review analytics and crash reporting setup.
- Harden all API keys and secrets.
- Use separate Firebase projects for dev/staging/prod.

---
# my-flutter-web
# my-flutter-web
