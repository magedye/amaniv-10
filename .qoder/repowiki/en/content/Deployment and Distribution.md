# Deployment and Distribution

<cite>
**Referenced Files in This Document**
- [pubspec.yaml](file://pubspec.yaml)
- [android/app/build.gradle.kts](file://android/app/build.gradle.kts)
- [android/gradle.properties](file://android/gradle.properties)
- [android/settings.gradle.kts](file://android/settings.gradle.kts)
- [android/app/src/main/AndroidManifest.xml](file://android/app/src/main/AndroidManifest.xml)
- [ios/Runner/AppDelegate.swift](file://ios/Runner/AppDelegate.swift)
- [ios/Runner/Info.plist](file://ios/Runner/Info.plist)
- [ios/Flutter/AppFrameworkInfo.plist](file://ios/Flutter/AppFrameworkInfo.plist)
- [web/index.html](file://web/index.html)
- [web/manifest.json](file://web/manifest.json)
- [windows/flutter/CMakeLists.txt](file://windows/flutter/CMakeLists.txt)
- [windows/CMakeLists.txt](file://windows/CMakeLists.txt)
- [windows/runner/main.cpp](file://windows/runner/main.cpp)
- [lib/main.dart](file://lib/main.dart)
</cite>

## Table of Contents
1. [Introduction](#introduction)
2. [Project Structure](#project-structure)
3. [Core Components](#core-components)
4. [Architecture Overview](#architecture-overview)
5. [Detailed Component Analysis](#detailed-component-analysis)
6. [Dependency Analysis](#dependency-analysis)
7. [Performance Considerations](#performance-considerations)
8. [Troubleshooting Guide](#troubleshooting-guide)
9. [Conclusion](#conclusion)
10. [Appendices](#appendices)

## Introduction
This document provides end-to-end deployment and distribution guidance for AMANI Security Coach across Android, iOS, Web (PWA), and Windows desktop platforms. It consolidates build configuration, release preparation, distribution channels, update mechanisms, version management, rollback procedures, and security considerations derived from the repository’s build and configuration files. It also includes troubleshooting tips and performance optimization strategies tailored to the current project setup.

## Project Structure
The project follows a Flutter monorepo layout with platform-specific build configurations:
- Android: Gradle-based build with Kotlin application plugin and Flutter Gradle plugin.
- iOS: Xcode workspace with Swift application delegate and Info.plist configuration.
- Web: PWA assets and manifest for progressive web deployment.
- Windows: CMake-based desktop packaging with Flutter wrapper integration.

```mermaid
graph TB
Root["Repository Root"]
Android["Android Build<br/>Gradle + Kotlin"]
IOS["iOS Build<br/>Xcode + Swift"]
Web["Web Build<br/>PWA + Manifest"]
Windows["Windows Build<br/>CMake + Flutter Wrapper"]
Root --> Android
Root --> IOS
Root --> Web
Root --> Windows
```

**Section sources**
- [pubspec.yaml:1-27](file://pubspec.yaml#L1-L27)
- [android/app/build.gradle.kts:1-45](file://android/app/build.gradle.kts#L1-L45)
- [ios/Runner/AppDelegate.swift:1-17](file://ios/Runner/AppDelegate.swift#L1-L17)
- [web/index.html:1-47](file://web/index.html#L1-L47)
- [windows/flutter/CMakeLists.txt:1-110](file://windows/flutter/CMakeLists.txt#L1-L110)

## Core Components
- Version and metadata: Version and build name/version are defined in the Flutter package manifest.
- Android release signing: The Android release build currently uses debug signing and requires a proper keystore for production.
- iOS metadata and scenes: Bundle identifiers, display names, and scene configuration are defined in Info.plist and AppDelegate.
- Web PWA: HTML template and manifest define PWA behavior and icons.
- Windows packaging: CMake targets and installation rules integrate Flutter runtime and assets.

**Section sources**
- [pubspec.yaml:4-4](file://pubspec.yaml#L4-L4)
- [android/app/build.gradle.kts:33-39](file://android/app/build.gradle.kts#L33-L39)
- [ios/Runner/Info.plist:1-71](file://ios/Runner/Info.plist#L1-L71)
- [web/manifest.json:1-36](file://web/manifest.json#L1-L36)
- [windows/CMakeLists.txt:61-108](file://windows/CMakeLists.txt#L61-L108)

## Architecture Overview
The deployment pipeline integrates platform-specific build systems with Flutter tooling. The following diagram maps the primary build artifacts and configuration touchpoints.

```mermaid
graph TB
subgraph "Android"
A_Gradle["android/app/build.gradle.kts"]
A_Manifest["AndroidManifest.xml"]
A_GProps["gradle.properties"]
A_Settings["settings.gradle.kts"]
end
subgraph "iOS"
I_Info["Runner/Info.plist"]
I_AppDelegate["Runner/AppDelegate.swift"]
I_FlutterInfo["Flutter/AppFrameworkInfo.plist"]
end
subgraph "Web"
W_Index["web/index.html"]
W_Manifest["web/manifest.json"]
end
subgraph "Windows"
W_CMakeRoot["windows/CMakeLists.txt"]
W_FlutterCMake["windows/flutter/CMakeLists.txt"]
W_MainCpp["windows/runner/main.cpp"]
end
PubSpec["pubspec.yaml"]
PubSpec --> A_Gradle
PubSpec --> I_Info
PubSpec --> W_Index
PubSpec --> W_CMakeRoot
A_Gradle --> A_Manifest
A_Gradle --> A_GProps
A_Gradle --> A_Settings
I_Info --> I_AppDelegate
I_Info --> I_FlutterInfo
W_Index --> W_Manifest
W_CMakeRoot --> W_FlutterCMake
W_FlutterCMake --> W_MainCpp
```

**Diagram sources**
- [android/app/build.gradle.kts:1-45](file://android/app/build.gradle.kts#L1-L45)
- [android/app/src/main/AndroidManifest.xml:1-46](file://android/app/src/main/AndroidManifest.xml#L1-L46)
- [android/gradle.properties:1-4](file://android/gradle.properties#L1-L4)
- [android/settings.gradle.kts:1-27](file://android/settings.gradle.kts#L1-L27)
- [ios/Runner/Info.plist:1-71](file://ios/Runner/Info.plist#L1-L71)
- [ios/Runner/AppDelegate.swift:1-17](file://ios/Runner/AppDelegate.swift#L1-L17)
- [ios/Flutter/AppFrameworkInfo.plist:1-25](file://ios/Flutter/AppFrameworkInfo.plist#L1-L25)
- [web/index.html:1-47](file://web/index.html#L1-L47)
- [web/manifest.json:1-36](file://web/manifest.json#L1-L36)
- [windows/CMakeLists.txt:33-108](file://windows/CMakeLists.txt#L33-L108)
- [windows/flutter/CMakeLists.txt:1-110](file://windows/flutter/CMakeLists.txt#L1-L110)
- [windows/runner/main.cpp:1-44](file://windows/runner/main.cpp#L1-L44)
- [pubspec.yaml:1-27](file://pubspec.yaml#L1-L27)

## Detailed Component Analysis

### Android Deployment (APK/AAB)
- Build configuration
  - Application ID, min/target SDK, version code/name sourced from Flutter environment.
  - Java/Kotlin 17 compatibility configured.
  - Release build currently uses debug signing; production requires a keystore.
- Packaging
  - Use Flutter tooling to generate APK or AAB; ensure release signing is configured before publishing.
- Platform-specific optimizations
  - Hardware acceleration enabled in the main activity.
  - Queries block included for text processing intents.
- Release preparation
  - Configure keystore and signingConfig for release builds.
  - Verify minSdk and targetSdk align with policy requirements.
- Distribution channels
  - Internal testing, closed testing, internal app sharing, or Google Play Console.
- Update mechanism
  - Play Store manages updates; ensure versionCode increments per release.
- Security considerations
  - Use upload keystore for signing; protect keystore credentials.
  - Enable Google Play signing and review app signing certificate.
- Troubleshooting
  - If signing fails, confirm keystore path and passwords.
  - If device compatibility issues arise, adjust minSdk/targetSdk.

```mermaid
flowchart TD
Start(["Start Android Build"]) --> CheckSigning["Check Release Signing Config"]
CheckSigning --> SigningOK{"Signing Configured?"}
SigningOK --> |No| FixSigning["Configure Keystore and signingConfig"]
SigningOK --> |Yes| BuildType["Select Build Type<br/>APK or AAB"]
FixSigning --> BuildType
BuildType --> Package["Generate Artifact"]
Package --> Distribute["Upload to Distribution Channel"]
Distribute --> End(["Done"])
```

**Diagram sources**
- [android/app/build.gradle.kts:33-39](file://android/app/build.gradle.kts#L33-L39)
- [android/app/src/main/AndroidManifest.xml:1-46](file://android/app/src/main/AndroidManifest.xml#L1-L46)

**Section sources**
- [android/app/build.gradle.kts:1-45](file://android/app/build.gradle.kts#L1-L45)
- [android/gradle.properties:1-4](file://android/gradle.properties#L1-L4)
- [android/settings.gradle.kts:1-27](file://android/settings.gradle.kts#L1-L27)
- [android/app/src/main/AndroidManifest.xml:1-46](file://android/app/src/main/AndroidManifest.xml#L1-L46)

### iOS Deployment (IPA via Xcode)
- Build configuration
  - Bundle identifiers and display names defined in Info.plist.
  - Scene configuration and supported orientations configured.
  - AppDelegate sets up Flutter engine registration.
- Release preparation
  - Configure provisioning profiles and signing certificates in Xcode.
  - Archive via Xcode Organizer and validate for App Store submission.
- Distribution channels
  - TestFlight for beta distribution; App Store Connect for public release.
- Update mechanism
  - App Store handles updates; ensure CFBundleShortVersionString and CFBundleVersion are incremented.
- Security considerations
  - Use Apple distribution certificate and provisioning profile.
  - Review app sandboxing and privacy declarations.
- Troubleshooting
  - If signing fails, verify team, certificate, and provisioning profile.
  - If app crashes at startup, confirm Flutter engine delegate registration.

```mermaid
sequenceDiagram
participant Dev as "Developer"
participant Xcode as "Xcode"
participant Cert as "Apple Certificates"
participant AppStore as "App Store Connect"
Dev->>Xcode : "Archive Build"
Xcode->>Cert : "Sign with Distribution Certificate"
Cert-->>Xcode : "Signed Archive"
Xcode->>AppStore : "Upload to App Store Connect"
AppStore-->>Dev : "Ready for Review/TestFlight"
```

**Diagram sources**
- [ios/Runner/Info.plist:1-71](file://ios/Runner/Info.plist#L1-L71)
- [ios/Runner/AppDelegate.swift:1-17](file://ios/Runner/AppDelegate.swift#L1-L17)

**Section sources**
- [ios/Runner/Info.plist:1-71](file://ios/Runner/Info.plist#L1-L71)
- [ios/Runner/AppDelegate.swift:1-17](file://ios/Runner/AppDelegate.swift#L1-L17)
- [ios/Flutter/AppFrameworkInfo.plist:1-25](file://ios/Flutter/AppFrameworkInfo.plist#L1-L25)

### Web PWA Deployment
- Build configuration
  - Base href placeholder and manifest link in index.html.
  - PWA manifest defines name, short_name, display, theme/background colors, and icon assets.
- Build and deploy
  - Use Flutter web build to generate static assets; host on CDN or static hosting service.
- Update mechanism
  - Static hosting updates replace old assets; cache-busting via versioned filenames recommended.
- Security considerations
  - HTTPS required for PWA features (service worker, install prompt).
  - Content Security Policy (CSP) and secure cookies for any backend integrations.
- Troubleshooting
  - If PWA install prompt does not appear, verify manifest.json and base href.
  - If assets fail to load, check base-href and hosting path configuration.

```mermaid
flowchart TD
Start(["Flutter Web Build"]) --> Generate["Generate Static Assets"]
Generate --> Host["Deploy to Web Server/CDN"]
Host --> Validate["Validate PWA Manifest and Icons"]
Validate --> End(["Accessible as PWA"])
```

**Diagram sources**
- [web/index.html:1-47](file://web/index.html#L1-L47)
- [web/manifest.json:1-36](file://web/manifest.json#L1-L36)

**Section sources**
- [web/index.html:1-47](file://web/index.html#L1-L47)
- [web/manifest.json:1-36](file://web/manifest.json#L1-L36)

### Windows Desktop Packaging
- Build configuration
  - Flutter tool backend integrated via CMake; AOT library installed conditionally for non-Debug builds.
  - Runner initializes Dart project and creates a window with default size and origin.
- Build and package
  - Configure Visual Studio generator and build targets; install runtime and assets per CMake rules.
- Update mechanism
  - MSI/MSIX packaging via external tooling; versioning via product/version fields.
- Security considerations
  - Code signing for installer and binaries; enable UAC prompts appropriately.
- Troubleshooting
  - If Flutter engine fails to initialize, verify data directory and assets installation.
  - If window creation fails, confirm window size and origin values.

```mermaid
sequenceDiagram
participant Dev as "Developer"
participant CMake as "CMake Generator"
participant VS as "Visual Studio"
participant Installer as "Installer Tool"
Dev->>CMake : "Configure Build"
CMake->>VS : "Generate Project Files"
VS-->>CMake : "Build Targets"
CMake-->>Installer : "Install Runtime + Assets"
Installer-->>Dev : "Packaged Executable"
```

**Diagram sources**
- [windows/flutter/CMakeLists.txt:1-110](file://windows/flutter/CMakeLists.txt#L1-L110)
- [windows/CMakeLists.txt:61-108](file://windows/CMakeLists.txt#L61-L108)
- [windows/runner/main.cpp:1-44](file://windows/runner/main.cpp#L1-L44)

**Section sources**
- [windows/flutter/CMakeLists.txt:1-110](file://windows/flutter/CMakeLists.txt#L1-L110)
- [windows/CMakeLists.txt:33-108](file://windows/CMakeLists.txt#L33-L108)
- [windows/runner/main.cpp:1-44](file://windows/runner/main.cpp#L1-L44)

## Dependency Analysis
The build system depends on Flutter tooling and platform SDKs. The following diagram highlights key dependencies and their roles.

```mermaid
graph LR
FlutterTool["Flutter CLI"] --> AndroidGradle["Android Gradle Plugin"]
FlutterTool --> iOSXcode["Xcode Build System"]
FlutterTool --> WebStatic["Web Static Assets"]
FlutterTool --> WindowsCMake["Windows CMake"]
AndroidGradle --> AndroidApp["Android App"]
iOSXcode --> iOSApp["iOS App"]
WebStatic --> WebApp["Web App"]
WindowsCMake --> WinApp["Windows App"]
```

**Diagram sources**
- [android/app/build.gradle.kts:1-6](file://android/app/build.gradle.kts#L1-L6)
- [windows/flutter/CMakeLists.txt:1-110](file://windows/flutter/CMakeLists.txt#L1-L110)
- [pubspec.yaml:1-27](file://pubspec.yaml#L1-L27)

**Section sources**
- [android/app/build.gradle.kts:1-6](file://android/app/build.gradle.kts#L1-L6)
- [windows/flutter/CMakeLists.txt:1-110](file://windows/flutter/CMakeLists.txt#L1-L110)
- [pubspec.yaml:1-27](file://pubspec.yaml#L1-L27)

## Performance Considerations
- Android
  - Increase Gradle JVM memory settings to reduce OOM risks during large builds.
  - Keep minSdk aligned with target audience to minimize runtime overhead.
- iOS
  - Optimize asset catalogs and remove unused images to reduce IPA size.
  - Enable bitcode and appropriate arch slices for App Store submission.
- Web
  - Enable compression and caching headers; consider lazy-loading non-critical assets.
  - Validate PWA caching strategy to balance performance and freshness.
- Windows
  - Use MSVC compiler settings and disable unnecessary warnings for faster builds.
  - Ensure AOT libraries are included only in Release/Profile builds to reduce payload.

**Section sources**
- [android/gradle.properties:1-4](file://android/gradle.properties#L1-L4)
- [windows/CMakeLists.txt:40-46](file://windows/CMakeLists.txt#L40-L46)

## Troubleshooting Guide
- Android
  - Signing failure: Confirm keystore path and passwords; ensure signingConfig points to a valid release configuration.
  - Device compatibility: Adjust minSdk/targetSdk in Gradle and Flutter config.
- iOS
  - Archive/signing errors: Verify Apple Team, distribution certificate, and provisioning profile.
  - App crash on launch: Confirm Flutter engine delegate registration in AppDelegate.
- Web
  - PWA not installing: Validate manifest.json and base href; ensure HTTPS.
  - Assets missing: Check base-href and hosting path; verify asset inclusion.
- Windows
  - Engine initialization failure: Verify data directory and assets installation paths.
  - Window creation failure: Adjust window size and origin values.

**Section sources**
- [android/app/build.gradle.kts:33-39](file://android/app/build.gradle.kts#L33-L39)
- [ios/Runner/AppDelegate.swift:13-15](file://ios/Runner/AppDelegate.swift#L13-L15)
- [web/index.html:17-17](file://web/index.html#L17-L17)
- [windows/runner/main.cpp:20-33](file://windows/runner/main.cpp#L20-L33)

## Conclusion
This guide consolidates deployment and distribution practices for AMANI Security Coach across Android, iOS, Web, and Windows. By aligning build configurations with platform policies, securing release artifacts, and establishing robust update and rollback procedures, teams can reliably deliver and maintain the application in production environments.

## Appendices
- Version and build metadata
  - Version and build name/version are defined in the Flutter manifest.
- Localization and theme
  - The app sets RTL directionality and dark theme mode; ensure assets and localization resources remain consistent across platforms.

**Section sources**
- [pubspec.yaml:4-4](file://pubspec.yaml#L4-L4)
- [lib/main.dart:38-52](file://lib/main.dart#L38-L52)