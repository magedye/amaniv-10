# Platform Integration

<cite>
**Referenced Files in This Document**
- [AndroidManifest.xml](file://android/app/src/main/AndroidManifest.xml)
- [Android build.gradle.kts](file://android/app/build.gradle.kts)
- [Android profile manifest](file://android/app/src/profile/AndroidManifest.xml)
- [MainActivity.kt](file://android/app/src/main/kotlin/com/amani/securitycoach/amani_security_coach/MainActivity.kt)
- [AppDelegate.swift](file://ios/Runner/AppDelegate.swift)
- [Info.plist](file://ios/Runner/Info.plist)
- [index.html](file://web/index.html)
- [manifest.json](file://web/manifest.json)
- [pubspec.yaml](file://pubspec.yaml)
- [main.dart](file://lib/main.dart)
- [CMakeLists.txt (root)](file://windows/CMakeLists.txt)
- [CMakeLists.txt (runner)](file://windows/runner/CMakeLists.txt)
- [main.cpp](file://windows/runner/main.cpp)
- [flutter_window.cpp](file://windows/runner/flutter_window.cpp)
- [win32_window.cpp](file://windows/runner/win32_window.cpp)
- [control_file_service.dart](file://lib/services/control_file_service.dart)
- [control_file_service_web.dart](file://lib/services/control_file_service_web.dart)
- [control_file_service_stub.dart](file://lib/services/control_file_service_stub.dart)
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
This document explains how AMANI Security Coach integrates across platforms: Android, iOS, Web, and Windows desktop. It covers build configuration, manifest and Info.plist settings, platform-specific initialization, offline-first asset loading, and cross-platform file handling abstractions. The application is designed to operate primarily offline, with assets bundled locally and optional web-based file import/export capabilities.

## Project Structure
The project follows a Flutter monorepo layout with platform-specific folders:
- android: Android app module with Gradle build and AndroidManifest configuration
- ios: iOS app with Swift AppDelegate and Info.plist
- web: Progressive Web App assets and manifest
- windows: Desktop CMake build and Win32 window integration
- lib: Shared Dart code including platform abstraction for file operations

```mermaid
graph TB
subgraph "Shared"
LMain["lib/main.dart"]
Pubspec["pubspec.yaml"]
end
subgraph "Android"
AManifest["android/app/src/main/AndroidManifest.xml"]
ABuild["android/app/build.gradle.kts"]
AProfile["android/app/src/profile/AndroidManifest.xml"]
AMainAct["android/app/src/main/kotlin/.../MainActivity.kt"]
end
subgraph "iOS"
IApp["ios/Runner/AppDelegate.swift"]
IInfo["ios/Runner/Info.plist"]
end
subgraph "Web"
WIndex["web/index.html"]
WManifest["web/manifest.json"]
end
subgraph "Windows"
WCMakeRoot["windows/CMakeLists.txt"]
WCMakeRunner["windows/runner/CMakeLists.txt"]
WMainCpp["windows/runner/main.cpp"]
WFlutterWin["windows/runner/flutter_window.cpp"]
WW32Win["windows/runner/win32_window.cpp"]
end
LMain --> Pubspec
LMain --> AMainAct
LMain --> IApp
LMain --> WIndex
LMain --> WCMakeRoot
LMain --> WCMakeRunner
LMain --> WMainCpp
LMain --> WFlutterWin
LMain --> WW32Win
AMainAct --> AManifest
AMainAct --> ABuild
AMainAct --> AProfile
IApp --> IInfo
WIndex --> WManifest
```

**Diagram sources**
- [main.dart:1-60](file://lib/main.dart#L1-L60)
- [pubspec.yaml:1-27](file://pubspec.yaml#L1-L27)
- [AndroidManifest.xml:1-46](file://android/app/src/main/AndroidManifest.xml#L1-L46)
- [Android build.gradle.kts:1-45](file://android/app/build.gradle.kts#L1-L45)
- [Android profile manifest:1-7](file://android/app/src/profile/AndroidManifest.xml#L1-L7)
- [MainActivity.kt:1-6](file://android/app/src/main/kotlin/com/amani/securitycoach/amani_security_coach/MainActivity.kt#L1-L6)
- [AppDelegate.swift:1-17](file://ios/Runner/AppDelegate.swift#L1-L17)
- [Info.plist:1-71](file://ios/Runner/Info.plist#L1-L71)
- [index.html:1-47](file://web/index.html#L1-L47)
- [manifest.json:1-36](file://web/manifest.json#L1-L36)
- [CMakeLists.txt (root):1-109](file://windows/CMakeLists.txt#L1-L109)
- [CMakeLists.txt (runner):1-41](file://windows/runner/CMakeLists.txt#L1-L41)
- [main.cpp:1-44](file://windows/runner/main.cpp#L1-L44)
- [flutter_window.cpp:1-72](file://windows/runner/flutter_window.cpp#L1-L72)
- [win32_window.cpp:1-289](file://windows/runner/win32_window.cpp#L1-L289)

**Section sources**
- [main.dart:1-60](file://lib/main.dart#L1-L60)
- [pubspec.yaml:1-27](file://pubspec.yaml#L1-L27)

## Core Components
- Android
  - Activity and manifest: Single activity with explicit export and Flutter embedding metadata
  - Build: Kotlin DSL with Java 17 compatibility and Flutter tool integration
  - Permissions: Internet permission declared for development profile
- iOS
  - AppDelegate: Minimal Flutter delegate with implicit engine registration
  - Info.plist: Scene configuration, orientations, and app metadata
- Web
  - index.html: PWA bootstrap and manifest link
  - manifest.json: Standalone display, icons, and orientation
- Windows
  - CMake: Root and runner targets, installation rules, and runtime assets
  - Win32 window: Custom window lifecycle, DPI scaling, and dark mode integration
- Cross-platform file handling
  - Platform abstraction via dart.library.html conditional import
  - Web implementation supports JSON file import/export
  - Stub fallback for non-web platforms

**Section sources**
- [AndroidManifest.xml:1-46](file://android/app/src/main/AndroidManifest.xml#L1-L46)
- [Android build.gradle.kts:1-45](file://android/app/build.gradle.kts#L1-L45)
- [Android profile manifest:1-7](file://android/app/src/profile/AndroidManifest.xml#L1-L7)
- [MainActivity.kt:1-6](file://android/app/src/main/kotlin/com/amani/securitycoach/amani_security_coach/MainActivity.kt#L1-L6)
- [AppDelegate.swift:1-17](file://ios/Runner/AppDelegate.swift#L1-L17)
- [Info.plist:1-71](file://ios/Runner/Info.plist#L1-L71)
- [index.html:1-47](file://web/index.html#L1-L47)
- [manifest.json:1-36](file://web/manifest.json#L1-L36)
- [CMakeLists.txt (root):1-109](file://windows/CMakeLists.txt#L1-L109)
- [CMakeLists.txt (runner):1-41](file://windows/runner/CMakeLists.txt#L1-L41)
- [main.cpp:1-44](file://windows/runner/main.cpp#L1-L44)
- [flutter_window.cpp:1-72](file://windows/runner/flutter_window.cpp#L1-L72)
- [win32_window.cpp:1-289](file://windows/runner/win32_window.cpp#L1-L289)
- [control_file_service.dart:1-13](file://lib/services/control_file_service.dart#L1-L13)
- [control_file_service_web.dart:1-41](file://lib/services/control_file_service_web.dart#L1-L41)
- [control_file_service_stub.dart:1-18](file://lib/services/control_file_service_stub.dart#L1-L18)

## Architecture Overview
The app initializes platform-specific engines and embeds Flutter views. On desktop, a Win32 window hosts the Flutter view controller. On mobile, FlutterActivity hosts the app. On the web, the PWA bootstrap initializes the Flutter engine. The file service abstraction allows platform-specific implementations without changing shared code.

```mermaid
sequenceDiagram
participant OS as "Operating System"
participant Entry as "Platform Entry Point"
participant Engine as "Flutter Engine"
participant View as "Flutter View"
participant App as "AmaniSecurityCoachApp"
OS->>Entry : Launch app
Entry->>Engine : Initialize engine
Engine->>View : Create view controller
View->>App : Render app shell
App-->>OS : UI visible
```

**Diagram sources**
- [main.cpp:8-44](file://windows/runner/main.cpp#L8-L44)
- [flutter_window.cpp:12-40](file://windows/runner/flutter_window.cpp#L12-L40)
- [AppDelegate.swift:6-11](file://ios/Runner/AppDelegate.swift#L6-L11)
- [MainActivity.kt:1-6](file://android/app/src/main/kotlin/com/amani/securitycoach/amani_security_coach/MainActivity.kt#L1-L6)
- [index.html:44-44](file://web/index.html#L44-L44)
- [main.dart:10-26](file://lib/main.dart#L10-L26)

## Detailed Component Analysis

### Android Integration
- Manifest and Activity
  - Activity exported with singleTop launch mode and extensive configChanges handling
  - NormalTheme and Flutter embedding metadata included
  - queries block for text processing actions
- Build Configuration
  - Kotlin DSL with Java 17 compatibility and Flutter plugin
  - Application ID, minSdk/targetSdk from Flutter tool, versionCode/versionName from Flutter tool
  - Release signing configured to debug for development convenience
- Permissions and Network Access
  - Internet permission declared in profile manifest for development hot reload and debugging
- Offline Operation
  - Assets bundled via Flutter assets; no network permission required for offline data consumption

```mermaid
flowchart TD
Start(["Android App Start"]) --> Manifest["Read AndroidManifest.xml"]
Manifest --> Build["Apply build.gradle.kts settings"]
Build --> Activity["MainActivity extends FlutterActivity"]
Activity --> Embedding["Flutter embedding initialized"]
Embedding --> Assets["Load bundled assets"]
Assets --> UI["Render UI"]
```

**Diagram sources**
- [AndroidManifest.xml:6-32](file://android/app/src/main/AndroidManifest.xml#L6-L32)
- [Android build.gradle.kts:22-40](file://android/app/build.gradle.kts#L22-L40)
- [MainActivity.kt:1-6](file://android/app/src/main/kotlin/com/amani/securitycoach/amani_security_coach/MainActivity.kt#L1-L6)

**Section sources**
- [AndroidManifest.xml:1-46](file://android/app/src/main/AndroidManifest.xml#L1-L46)
- [Android build.gradle.kts:1-45](file://android/app/build.gradle.kts#L1-L45)
- [Android profile manifest:1-7](file://android/app/src/profile/AndroidManifest.xml#L1-L7)
- [MainActivity.kt:1-6](file://android/app/src/main/kotlin/com/amani/securitycoach/amani_security_coach/MainActivity.kt#L1-L6)

### iOS Integration
- AppDelegate
  - Subclass of FlutterAppDelegate with FlutterImplicitEngineDelegate
  - Registers plugins via GeneratedPluginRegistrant during implicit engine initialization
- Info.plist
  - Scene configuration with UIWindowScene session role and storyboard
  - Supports portrait and landscape orientations for iPhone and iPad
  - App display name, bundle identifiers, and launch storyboards configured
- Offline Operation
  - Assets bundled with the app package; no special entitlements required for offline data

```mermaid
sequenceDiagram
participant UIApplication as "UIApplication"
participant AppDelegate as "AppDelegate"
participant Engine as "FlutterImplicitEngine"
participant Plugins as "GeneratedPluginRegistrant"
UIApplication->>AppDelegate : didFinishLaunchingWithOptions
AppDelegate->>Engine : didInitializeImplicitFlutterEngine
Engine->>Plugins : register(with : )
AppDelegate-->>UIApplication : return true
```

**Diagram sources**
- [AppDelegate.swift:5-15](file://ios/Runner/AppDelegate.swift#L5-L15)
- [Info.plist:29-48](file://ios/Runner/Info.plist#L29-L48)

**Section sources**
- [AppDelegate.swift:1-17](file://ios/Runner/AppDelegate.swift#L1-L17)
- [Info.plist:1-71](file://ios/Runner/Info.plist#L1-L71)

### Web Implementation (PWA)
- Bootstrap and Manifest
  - index.html links manifest.json and loads flutter_bootstrap.js asynchronously
  - iOS meta tags and favicon configured for PWA behavior
  - manifest.json defines standalone display, theme/background colors, and icon sets
- Progressive Web App Support
  - Standalone display mode for app-like behavior
  - Icons for multiple sizes including maskable variants
- Browser Compatibility
  - Uses standard web APIs; relies on Flutter Web engine compatibility
- Web-Specific Optimizations
  - Conditional import of web file service for JSON import/export
- Offline Operation
  - Assets bundled by Flutter Web build; PWA manifest enables caching

```mermaid
flowchart TD
Start(["Web Load"]) --> HTML["index.html bootstrap"]
HTML --> Manifest["manifest.json"]
Manifest --> Engine["flutter_bootstrap.js"]
Engine --> App["AmaniSecurityCoachApp"]
App --> FileOps{"Need file import/export?"}
FileOps --> |Yes| WebFS["Web file service"]
FileOps --> |No| AppShell["App shell"]
```

**Diagram sources**
- [index.html:17-34](file://web/index.html#L17-L34)
- [manifest.json:1-36](file://web/manifest.json#L1-L36)
- [control_file_service.dart:1-6](file://lib/services/control_file_service.dart#L1-L6)
- [control_file_service_web.dart:1-41](file://lib/services/control_file_service_web.dart#L1-L41)

**Section sources**
- [index.html:1-47](file://web/index.html#L1-L47)
- [manifest.json:1-36](file://web/manifest.json#L1-L36)
- [control_file_service.dart:1-13](file://lib/services/control_file_service.dart#L1-L13)
- [control_file_service_web.dart:1-41](file://lib/services/control_file_service_web.dart#L1-L41)

### Windows Desktop Support
- CMake Build Configuration
  - Root CMake defines binary name, build types, standard settings, and installation rules
  - Runner CMake defines executable with Flutter and Win32 sources
  - Installs ICU data, Flutter library, plugin assets, and AOT library for Profile/Release
- Window Management
  - main.cpp creates console when needed, initializes COM, sets Dart entrypoint arguments, and launches a FlutterWindow
  - FlutterWindow creates FlutterViewController, registers plugins, and forces initial redraw
  - Win32Window manages class registration, DPI scaling, dark mode updates, and child window hosting
- Desktop-Specific Features
  - Win32 window handles WM_SIZE, WM_DPICHANGED, WM_DWMCOLORIZATIONCOLORCHANGED
  - Dark mode integration via DWM immersive attributes
- Offline Operation
  - Assets loaded from the data directory; no network permission required for local assets

```mermaid
sequenceDiagram
participant WinMain as "wWinMain"
participant Console as "Console/COM Init"
participant Project as "DartProject(data)"
participant Window as "FlutterWindow"
participant Controller as "FlutterViewController"
participant Plugins as "Plugin Registrant"
WinMain->>Console : Attach/Create console
WinMain->>Project : set_dart_entrypoint_arguments
WinMain->>Window : Create(title, origin, size)
Window->>Controller : Create with client area size
Controller->>Plugins : Register plugins
Window->>Window : Show on first frame callback
```

**Diagram sources**
- [main.cpp:8-44](file://windows/runner/main.cpp#L8-L44)
- [flutter_window.cpp:12-40](file://windows/runner/flutter_window.cpp#L12-L40)
- [win32_window.cpp:123-150](file://windows/runner/win32_window.cpp#L123-L150)
- [CMakeLists.txt (root):65-109](file://windows/CMakeLists.txt#L65-L109)
- [CMakeLists.txt (runner):9-17](file://windows/runner/CMakeLists.txt#L9-L17)

**Section sources**
- [CMakeLists.txt (root):1-109](file://windows/CMakeLists.txt#L1-L109)
- [CMakeLists.txt (runner):1-41](file://windows/runner/CMakeLists.txt#L1-L41)
- [main.cpp:1-44](file://windows/runner/main.cpp#L1-L44)
- [flutter_window.cpp:1-72](file://windows/runner/flutter_window.cpp#L1-L72)
- [win32_window.cpp:1-289](file://windows/runner/win32_window.cpp#L1-L289)

### Cross-Platform File Handling
- Abstraction Pattern
  - Platform-specific factory delegates to dart.library.html for web or stub for others
- Web Implementation
  - Download JSON file using Blob and AnchorElement
  - Pick JSON file using FileUploadInputElement and FileReader
- Non-Web Platforms
  - Throws UnsupportedError indicating import/export is web-only in current implementation

```mermaid
classDiagram
class ControlFileService {
<<abstract>>
+create() ControlFileService
+downloadText(filename, content) Future~void~
+pickTextFile() Future~String?~
}
class WebControlFileService {
+downloadText(filename, content) Future~void~
+pickTextFile() Future~String?~
}
class StubControlFileService {
+downloadText(filename, content) Future~void~
+pickTextFile() Future~String?~
}
ControlFileService <|-- WebControlFileService
ControlFileService <|-- StubControlFileService
```

**Diagram sources**
- [control_file_service.dart:1-13](file://lib/services/control_file_service.dart#L1-L13)
- [control_file_service_web.dart:1-41](file://lib/services/control_file_service_web.dart#L1-L41)
- [control_file_service_stub.dart:1-18](file://lib/services/control_file_service_stub.dart#L1-L18)

**Section sources**
- [control_file_service.dart:1-13](file://lib/services/control_file_service.dart#L1-L13)
- [control_file_service_web.dart:1-41](file://lib/services/control_file_service_web.dart#L1-L41)
- [control_file_service_stub.dart:1-18](file://lib/services/control_file_service_stub.dart#L1-L18)

## Dependency Analysis
- Shared dependencies
  - Flutter SDK, provider, shared_preferences, lucide_icons
  - Localized assets under assets/data
- Platform-specific
  - Android: FlutterActivity, AndroidManifest, Gradle toolchain
  - iOS: FlutterAppDelegate, Scene configuration, Info.plist
  - Web: PWA manifest and bootstrap script
  - Windows: CMake, Win32 window, Flutter wrapper app

```mermaid
graph LR
Pub["pubspec.yaml"] --> FlutterSDK["Flutter SDK"]
Pub --> Provider["provider"]
Pub --> SPrefs["shared_preferences"]
Pub --> Icons["lucide_icons"]
LMain["lib/main.dart"] --> FlutterSDK
LMain --> Provider
LMain --> SPrefs
LMain --> Icons
AGradle["android/app/build.gradle.kts"] --> FlutterTool["Flutter Gradle Plugin"]
IInfo["ios/Runner/Info.plist"] --> Scene["Scene Configuration"]
WIndex["web/index.html"] --> WManifest["web/manifest.json"]
WCMake["windows/CMakeLists.txt"] --> RunnerCMake["windows/runner/CMakeLists.txt"]
```

**Diagram sources**
- [pubspec.yaml:9-27](file://pubspec.yaml#L9-L27)
- [Android build.gradle.kts:1-6](file://android/app/build.gradle.kts#L1-L6)
- [Info.plist:29-48](file://ios/Runner/Info.plist#L29-L48)
- [index.html:33-33](file://web/index.html#L33-L33)
- [manifest.json:1-36](file://web/manifest.json#L1-L36)
- [CMakeLists.txt (root):1-109](file://windows/CMakeLists.txt#L1-L109)
- [CMakeLists.txt (runner):1-41](file://windows/runner/CMakeLists.txt#L1-L41)

**Section sources**
- [pubspec.yaml:1-27](file://pubspec.yaml#L1-L27)
- [main.dart:1-60](file://lib/main.dart#L1-L60)

## Performance Considerations
- Android
  - Hardware acceleration enabled and configChanges tuned for smooth transitions
  - Java 17 compatibility aligns with modern toolchains
- iOS
  - Implicit engine delegate avoids manual engine lifecycle management
- Web
  - PWA manifest enables caching; bootstrap script asynchronous load reduces initial blocking
- Windows
  - Standard CMake settings and AOT library installation for Profile/Release builds
  - DPI scaling and dark mode updates handled in window procedure to maintain responsiveness

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
- Android
  - If hot reload fails during development, confirm INTERNET permission exists in profile manifest
  - Verify Flutter embedding version and activity metadata in main manifest
- iOS
  - Scene configuration must match delegate and storyboard references
  - Implicit engine delegate must register plugins via GeneratedPluginRegistrant
- Web
  - Ensure manifest.json is served alongside index.html and icons are present
  - Import/export errors indicate non-web platform; use web build for file operations
- Windows
  - If the window does not appear, check FlutterWindow creation and first-frame callback
  - DPI and dark mode issues can be traced to WM_DPICHANGED and DWM color change handlers

**Section sources**
- [Android profile manifest:1-7](file://android/app/src/profile/AndroidManifest.xml#L1-L7)
- [AndroidManifest.xml:28-32](file://android/app/src/main/AndroidManifest.xml#L28-L32)
- [AppDelegate.swift:13-15](file://ios/Runner/AppDelegate.swift#L13-L15)
- [Info.plist:29-48](file://ios/Runner/Info.plist#L29-L48)
- [index.html:33-33](file://web/index.html#L33-L33)
- [manifest.json:1-36](file://web/manifest.json#L1-L36)
- [flutter_window.cpp:30-37](file://windows/runner/flutter_window.cpp#L30-L37)
- [win32_window.cpp:190-219](file://windows/runner/win32_window.cpp#L190-L219)

## Conclusion
AMANI Security Coach integrates seamlessly across Android, iOS, Web, and Windows desktop using Flutter’s platform abstraction. Android and iOS rely on FlutterActivity/AppDelegate with minimal overrides, Web leverages PWA manifests and a web-only file service, and Windows uses a custom Win32 window hosting a Flutter view controller. The application is structured for offline-first operation with assets bundled locally, while optionally enabling web-based file import/export.

[No sources needed since this section summarizes without analyzing specific files]

## Appendices
- Asset Loading
  - Assets/data JSON is bundled and consumed by the app; ensure the asset path matches the declared asset in pubspec.yaml
- Localization
  - App sets RTL direction and Arabic/English locales; verify localization delegates are present

**Section sources**
- [pubspec.yaml:25-26](file://pubspec.yaml#L25-L26)
- [main.dart:38-52](file://lib/main.dart#L38-L52)