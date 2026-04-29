# Getting Started

<cite>
**Referenced Files in This Document**
- [README.md](file://README.md)
- [pubspec.yaml](file://pubspec.yaml)
- [analysis_options.yaml](file://analysis_options.yaml)
- [lib/main.dart](file://lib/main.dart)
- [lib/providers/app_controller.dart](file://lib/providers/app_controller.dart)
- [android/app/src/main/kotlin/com/amani/securitycoach/amani_security_coach/MainActivity.kt](file://android/app/src/main/kotlin/com/amani/securitycoach/amani_security_coach/MainActivity.kt)
- [android/app/build.gradle.kts](file://android/app/build.gradle.kts)
- [android/gradle.properties](file://android/gradle.properties)
- [android/build.gradle.kts](file://android/build.gradle.kts)
- [ios/Runner/AppDelegate.swift](file://ios/Runner/AppDelegate.swift)
- [ios/Runner/Info.plist](file://ios/Runner/Info.plist)
- [web/index.html](file://web/index.html)
- [web/manifest.json](file://web/manifest.json)
- [windows/CMakeLists.txt](file://windows/CMakeLists.txt)
</cite>

## Table of Contents
1. [Introduction](#introduction)
2. [Project Structure](#project-structure)
3. [Prerequisites](#prerequisites)
4. [Installation](#installation)
5. [Development Environment Setup](#development-environment-setup)
6. [Basic Workflow](#basic-workflow)
7. [Running the Application](#running-the-application)
8. [Verification Steps](#verification-steps)
9. [Troubleshooting Guide](#troubleshooting-guide)
10. [Architecture Overview](#architecture-overview)
11. [Conclusion](#conclusion)

## Introduction
AMANI Security Coach is an Arabic, offline-first Flutter application that presents security controls as cards, calculates a Security Score, provides smart recommendations, and supports filtering, themes, and assessment exclusions. It runs locally without backend or API dependencies and loads its primary dataset from a local JSON asset.

## Project Structure
The project follows a standard Flutter layout with platform-specific folders and a modular Dart codebase organized by features and concerns.

```mermaid
graph TB
Root["Project Root"]
Lib["lib/"]
Android["android/"]
IOS["ios/"]
Web["web/"]
Windows["windows/"]
Assets["assets/"]
Root --> Lib
Root --> Android
Root --> IOS
Root --> Web
Root --> Windows
Root --> Assets
Lib --> Providers["providers/"]
Lib --> Screens["screens/"]
Lib --> Widgets["widgets/"]
Lib --> Services["services/"]
Lib --> Models["models/"]
Lib --> Engine["engine/"]
Lib --> Utils["utils/"]
Lib --> Theme["theme/"]
Assets --> Data["data/"]
```

**Diagram sources**
- [lib/main.dart:1-60](file://lib/main.dart#L1-L60)
- [pubspec.yaml:23-27](file://pubspec.yaml#L23-L27)

**Section sources**
- [README.md:24-45](file://README.md#L24-L45)
- [pubspec.yaml:1-27](file://pubspec.yaml#L1-L27)

## Prerequisites
Before installing and running AMANI Security Coach, ensure your system meets the following requirements:

- Flutter SDK: Version must satisfy the environment constraint defined in the project.
- Dart SDK: Compatible with the Flutter SDK range.
- IDE: Recommended to use VS Code or Android Studio with Flutter and Dart plugins installed.
- Platform-specific toolchains:
  - Android: Android Studio with Android SDK and JDK 17 configured.
  - iOS: Xcode and iOS Simulator or device.
  - Web: Modern browser for testing.
  - Windows: Visual Studio 2022 or later with Desktop development with C++ workload.

These requirements are derived from the project configuration and platform-specific build files.

**Section sources**
- [pubspec.yaml:6-8](file://pubspec.yaml#L6-L8)
- [android/app/build.gradle.kts:13-20](file://android/app/build.gradle.kts#L13-L20)
- [windows/CMakeLists.txt:40-46](file://windows/CMakeLists.txt#L40-L46)

## Installation
Follow these steps to install and prepare the project:

1. Clone or download the repository to your machine.
2. Open a terminal in the project root directory.
3. Run the dependency resolution step to fetch Dart and Flutter packages.

```bash
flutter pub get
```

This command reads the dependencies declared in the project configuration and installs them locally.

4. Verify the project structure and assets:
   - Confirm the presence of the JSON asset referenced by the app.
   - Ensure the asset path matches the configuration.

**Section sources**
- [README.md:9-22](file://README.md#L9-L22)
- [pubspec.yaml:25-27](file://pubspec.yaml#L25-L27)

## Development Environment Setup
Configure your development environment per platform:

### Android
- Install Android Studio and configure the Android SDK.
- Ensure JDK 17 compatibility as required by the project.
- Enable developer options and USB debugging on your Android device, or start an emulator.

Key configuration references:
- Java/Kotlin compatibility and NDK versions are defined in the Android Gradle configuration.
- The application ID and minimum/target SDK versions are set in the app module configuration.

**Section sources**
- [android/app/build.gradle.kts:8-44](file://android/app/build.gradle.kts#L8-L44)
- [android/gradle.properties:1-4](file://android/gradle.properties#L1-L4)

### iOS
- Install Xcode and open the iOS workspace.
- Ensure the project’s Info.plist settings align with the app’s configuration.
- Use a simulator or a physical iOS device for testing.

Key configuration references:
- The iOS Info.plist defines bundle identifiers, supported orientations, and scene configuration.
- The AppDelegate integrates the Flutter engine and plugin registration.

**Section sources**
- [ios/Runner/Info.plist:1-71](file://ios/Runner/Info.plist#L1-L71)
- [ios/Runner/AppDelegate.swift:1-17](file://ios/Runner/AppDelegate.swift#L1-L17)

### Web
- The web platform is supported via Flutter’s web embedding.
- The web index HTML and manifest define PWA metadata and initialization behavior.

Key configuration references:
- The web index HTML includes a base href placeholder and Flutter bootstrap script.
- The web manifest defines app icons, display mode, and theme colors.

**Section sources**
- [web/index.html:1-47](file://web/index.html#L1-L47)
- [web/manifest.json:1-36](file://web/manifest.json#L1-L36)

### Windows
- Use Visual Studio 2022 or later with Desktop development with C++ workload.
- The Windows CMake configuration sets up build modes, compiler options, and installation rules.

Key configuration references:
- The top-level CMakeLists.txt configures build types, compiler features, and installation paths.

**Section sources**
- [windows/CMakeLists.txt:1-109](file://windows/CMakeLists.txt#L1-L109)

## Basic Workflow
From initial setup to running the application:

1. Install dependencies:
   ```bash
   flutter pub get
   ```

2. Verify code quality and tests:
   ```bash
   flutter analyze
   flutter test
   ```

3. Build the web version for testing:
   ```bash
   flutter build web --debug
   ```

4. Run the application on your chosen platform:
   - Android: Connect an Android device or start an emulator, then run:
     ```bash
     flutter run -d android
     ```
   - iOS: Connect an iOS device or start a simulator, then run:
     ```bash
     flutter run -d ios
     ```
   - Web: Start a local server and open the browser:
     ```bash
     flutter run -d chrome
     ```
   - Windows: Ensure Visual Studio is available, then run:
     ```bash
     flutter run -d windows
     ```

These commands are consistent with the project’s documented workflow and platform support.

**Section sources**
- [README.md:9-22](file://README.md#L9-L22)

## Running the Application
The application entry point initializes the app shell and global state provider. On startup, the main method configures system UI overlays, sets up localization, and launches the app with a dark theme and RTL directionality.

Key behaviors:
- The app loads initial data through the global controller, which merges static controls with local overrides and settings.
- The controller rebuilds derived data such as scores, progress, and recommendations after data loads.

```mermaid
sequenceDiagram
participant Flutter as "Flutter Engine"
participant Main as "main.dart"
participant Provider as "AppController"
participant UI as "ShellScreen"
Flutter->>Main : "Invoke main()"
Main->>Main : "Configure system UI overlays"
Main->>Provider : "Create AppController and load data"
Provider->>Provider : "Load app data, statuses, exclusions, settings"
Provider->>Provider : "Merge and normalize controls"
Provider->>Provider : "Rebuild derived metrics and recommendations"
Main->>UI : "Render app shell with theme and locale"
UI-->>Flutter : "Display UI"
```

**Diagram sources**
- [lib/main.dart:10-26](file://lib/main.dart#L10-L26)
- [lib/providers/app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)

**Section sources**
- [lib/main.dart:1-60](file://lib/main.dart#L1-L60)
- [lib/providers/app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)

## Verification Steps
After installation and setup, verify the installation with the following checks:

- Code analysis:
  ```bash
  flutter analyze
  ```
  This validates lint rules and static analysis configuration.

- Unit and widget tests:
  ```bash
  flutter test
  ```

- Web build verification:
  ```bash
  flutter build web --debug
  ```
  Confirm the build artifacts are generated and accessible.

- Asset availability:
  Ensure the JSON asset referenced by the app exists and is readable by the app at runtime.

These steps confirm that dependencies are resolved, code quality is maintained, and the app can be built and served across platforms.

**Section sources**
- [README.md:16-22](file://README.md#L16-L22)
- [analysis_options.yaml:8-10](file://analysis_options.yaml#L8-L10)

## Troubleshooting Guide
Common setup issues and resolutions:

- Flutter SDK version mismatch
  - Symptom: Build fails due to SDK constraints.
  - Resolution: Ensure your Flutter SDK satisfies the environment requirement defined in the project configuration.

- Android build failures (JDK or NDK issues)
  - Symptom: Build errors related to Java/Kotlin or NDK versions.
  - Resolution: Configure JDK 17 as required by the project and ensure NDK compatibility.

- iOS build failures (Xcode or provisioning)
  - Symptom: Build errors related to signing or device deployment.
  - Resolution: Open the iOS workspace in Xcode, select a valid signing team, and deploy to a simulator or device.

- Web platform issues (missing PWA metadata)
  - Symptom: Web app does not appear as a PWA or fails to initialize.
  - Resolution: Verify the web index HTML and manifest files are present and correctly configured.

- Windows build failures (Visual Studio or CMake)
  - Symptom: CMake configuration or compilation errors.
  - Resolution: Install Visual Studio 2022 with Desktop development with C++ workload and rerun the build.

- Localization and theme issues
  - Symptom: Incorrect language or theme rendering.
  - Resolution: Confirm the app locale and theme settings are correctly initialized at startup.

**Section sources**
- [pubspec.yaml:6-8](file://pubspec.yaml#L6-L8)
- [android/app/build.gradle.kts:13-20](file://android/app/build.gradle.kts#L13-L20)
- [ios/Runner/Info.plist:1-71](file://ios/Runner/Info.plist#L1-L71)
- [web/index.html:1-47](file://web/index.html#L1-L47)
- [windows/CMakeLists.txt:1-109](file://windows/CMakeLists.txt#L1-L109)

## Architecture Overview
The app architecture centers around a provider-driven state management pattern with a dedicated controller orchestrating data loading, filtering, scoring, and recommendations. The UI is built with Material Design and supports RTL layout.

```mermaid
graph TB
subgraph "App Layer"
Main["main.dart<br/>App bootstrap and theme"]
Shell["ShellScreen<br/>Root UI container"]
end
subgraph "State Management"
Provider["AppController<br/>Loads data, filters, scores, recommends"]
end
subgraph "Data Layer"
DataService["AppDataService<br/>Loads app data"]
Storage["LocalStorageService<br/>Persists statuses, exclusions, settings"]
end
subgraph "Engines"
Scoring["ScoringEngine<br/>Computes security score"]
Recommend["RecommendationEngine<br/>Generates recommendations"]
end
Main --> Provider
Shell --> Provider
Provider --> DataService
Provider --> Storage
Provider --> Scoring
Provider --> Recommend
```

**Diagram sources**
- [lib/main.dart:1-60](file://lib/main.dart#L1-L60)
- [lib/providers/app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)

**Section sources**
- [lib/main.dart:1-60](file://lib/main.dart#L1-L60)
- [lib/providers/app_controller.dart:1-481](file://lib/providers/app_controller.dart#L1-L481)

## Conclusion
You are now ready to develop and run AMANI Security Coach across Android, iOS, Web, and Windows platforms. Start with flutter pub get, then use flutter run for your target platform. Verify your setup with flutter analyze, flutter test, and a web build. If you encounter issues, consult the troubleshooting guide and ensure your environment matches the project’s platform and SDK requirements.