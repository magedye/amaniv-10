# iOS Integration

<cite>
**Referenced Files in This Document**
- [AppDelegate.swift](file://ios/Runner/AppDelegate.swift)
- [SceneDelegate.swift](file://ios/Runner/SceneDelegate.swift)
- [Info.plist](file://ios/Runner/Info.plist)
- [AppFrameworkInfo.plist](file://ios/Flutter/AppFrameworkInfo.plist)
- [Generated.xcconfig](file://ios/Flutter/Generated.xcconfig)
- [Runner.xcscheme](file://ios/Runner.xcodeproj/xcshareddata/xcschemes/Runner.xcscheme)
- [project.pbxproj](file://ios/Runner.xcodeproj/project.pbxproj)
- [main.dart](file://lib/main.dart)
- [amani-ui-ready.json](file://assets/data/amani-ui-ready.json)
- [pubspec.yaml](file://pubspec.yaml)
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
9. [iOS App Store Submission and Review](#ios-app-store-submission-and-review)
10. [Conclusion](#conclusion)

## Introduction
This document explains the iOS platform integration for AMANI Security Coach. It covers AppDelegate configuration, Flutter engine initialization, scene delegate handling, Xcode workspace configuration, Info.plist settings, iOS-specific entitlements for offline data access, UI adaptations for right-to-left languages, and platform-specific file handling for JSON assets. It also outlines iOS version compatibility, deployment targets, and App Store review considerations for security-focused applications.

## Project Structure
The iOS integration is organized under the ios/Runner directory and integrates with the Flutter toolchain via xcconfig and Xcode project files. The Dart entry point configures localization, RTL layout, and theme behavior, while assets are bundled per Flutter’s asset pipeline.

```mermaid
graph TB
subgraph "iOS Integration"
A["Runner.xcodeproj<br/>project.pbxproj"]
B["Runner.xcscheme"]
C["Info.plist"]
D["AppDelegate.swift"]
E["SceneDelegate.swift"]
F["Flutter/<xcconfig>"]
end
subgraph "Flutter Assets"
G["pubspec.yaml"]
H["assets/data/amani-ui-ready.json"]
I["lib/main.dart"]
end
A --> B
A --> C
C --> D
C --> E
F --> A
G --> H
I --> H
```

**Diagram sources**
- [project.pbxproj](file://ios/Runner.xcodeproj/project.pbxproj)
- [Runner.xcscheme](file://ios/Runner.xcodeproj/xcshareddata/xcschemes/Runner.xcscheme)
- [Info.plist](file://ios/Runner/Info.plist)
- [AppDelegate.swift](file://ios/Runner/AppDelegate.swift)
- [SceneDelegate.swift](file://ios/Runner/SceneDelegate.swift)
- [Generated.xcconfig](file://ios/Flutter/Generated.xcconfig)
- [pubspec.yaml](file://pubspec.yaml)
- [amani-ui-ready.json](file://assets/data/amani-ui-ready.json)
- [main.dart](file://lib/main.dart)

**Section sources**
- [project.pbxproj](file://ios/Runner.xcodeproj/project.pbxproj)
- [Runner.xcscheme](file://ios/Runner.xcodeproj/xcshareddata/xcschemes/Runner.xcscheme)
- [Info.plist](file://ios/Runner/Info.plist)
- [AppDelegate.swift](file://ios/Runner/AppDelegate.swift)
- [SceneDelegate.swift](file://ios/Runner/SceneDelegate.swift)
- [Generated.xcconfig](file://ios/Flutter/Generated.xcconfig)
- [pubspec.yaml](file://pubspec.yaml)
- [amani-ui-ready.json](file://assets/data/amani-ui-ready.json)
- [main.dart](file://lib/main.dart)

## Core Components
- AppDelegate: Minimal FlutterAppDelegate subclass with implicit engine delegate registration for plugin registration.
- SceneDelegate: Minimal FlutterSceneDelegate subclass inheriting default scene behavior.
- Info.plist: Declares scene support, supported orientations, and bundle metadata.
- Flutter xcconfig: Generated build settings for Flutter application path, build name/version, and simulator/simulator arch exclusions.
- Dart main: Configures locale to Arabic, RTL directionality, and loads JSON assets via Flutter asset pipeline.

**Section sources**
- [AppDelegate.swift](file://ios/Runner/AppDelegate.swift)
- [SceneDelegate.swift](file://ios/Runner/SceneDelegate.swift)
- [Info.plist](file://ios/Runner/Info.plist)
- [Generated.xcconfig](file://ios/Flutter/Generated.xcconfig)
- [main.dart](file://lib/main.dart)
- [pubspec.yaml](file://pubspec.yaml)

## Architecture Overview
The iOS app initializes the Flutter engine implicitly and registers plugins through the implicit engine bridge. The Dart entry point sets up localization and RTL layout, and the app consumes JSON assets bundled via Flutter’s asset configuration.

```mermaid
sequenceDiagram
participant Sys as "iOS System"
participant App as "AppDelegate"
participant Engine as "Flutter Engine"
participant Reg as "GeneratedPluginRegistrant"
participant Dart as "main.dart"
Sys->>App : "application : didFinishLaunchingWithOptions : "
App->>Engine : "initialize implicit Flutter engine"
Engine-->>App : "didInitializeImplicitFlutterEngine(...)"
App->>Reg : "register(with : pluginRegistry)"
App-->>Sys : "return true"
Dart->>Dart : "WidgetsFlutterBinding.ensureInitialized()"
Dart->>Dart : "configure locale and RTL"
Dart->>Dart : "load assets and run app"
```

**Diagram sources**
- [AppDelegate.swift](file://ios/Runner/AppDelegate.swift)
- [Generated.xcconfig](file://ios/Flutter/Generated.xcconfig)
- [main.dart](file://lib/main.dart)
- [pubspec.yaml](file://pubspec.yaml)

## Detailed Component Analysis

### AppDelegate Configuration
- Inherits from FlutterAppDelegate and implements FlutterImplicitEngineDelegate.
- Registers plugins via GeneratedPluginRegistrant during implicit engine initialization.
- Minimal override for application launch.

```mermaid
classDiagram
class FlutterAppDelegate
class FlutterImplicitEngineDelegate
class AppDelegate {
+application(didFinishLaunchingWithOptions) bool
+didInitializeImplicitFlutterEngine(engineBridge)
}
class GeneratedPluginRegistrant {
+register(with : PluginRegistry)
}
AppDelegate --|> FlutterAppDelegate
AppDelegate ..|> FlutterImplicitEngineDelegate
AppDelegate --> GeneratedPluginRegistrant : "registers plugins"
```

**Diagram sources**
- [AppDelegate.swift](file://ios/Runner/AppDelegate.swift)

**Section sources**
- [AppDelegate.swift](file://ios/Runner/AppDelegate.swift)

### Scene Delegate Handling
- Inherits from FlutterSceneDelegate with no overrides.
- Scene configuration is declared in Info.plist and bound to the SceneDelegate class.

```mermaid
classDiagram
class FlutterSceneDelegate
class SceneDelegate
SceneDelegate --|> FlutterSceneDelegate
```

**Diagram sources**
- [SceneDelegate.swift](file://ios/Runner/SceneDelegate.swift)
- [Info.plist](file://ios/Runner/Info.plist)

**Section sources**
- [SceneDelegate.swift](file://ios/Runner/SceneDelegate.swift)
- [Info.plist](file://ios/Runner/Info.plist)

### iOS Lifecycle Management
- Scene-based lifecycle is enabled via UIApplicationSceneManifest in Info.plist.
- Launch and main storyboards are declared for iPhone and iPad.
- Indirect input events are enabled for modern input handling.

```mermaid
flowchart TD
Start(["App Launch"]) --> SceneManifest["Scene Manifest Enabled"]
SceneManifest --> Storyboard["Load Launch/Main Storyboard"]
Storyboard --> SceneDelegate["SceneDelegate Activates"]
SceneDelegate --> AppReady["App Ready"]
```

**Diagram sources**
- [Info.plist](file://ios/Runner/Info.plist)
- [SceneDelegate.swift](file://ios/Runner/SceneDelegate.swift)

**Section sources**
- [Info.plist](file://ios/Runner/Info.plist)

### Xcode Workspace Configuration
- Runner.xcodeproj defines the native target, build phases, and references to AppDelegate, SceneDelegate, Info.plist, and bridging header.
- The scheme supports building, testing, profiling, archiving, and debugging.
- Flutter xcconfig includes generated settings for build name, number, simulator exclusion, and package config.

```mermaid
graph LR
P["project.pbxproj"] --> T["Runner Target"]
P --> S["Runner.xcscheme"]
P --> R["AppDelegate.swift / SceneDelegate.swift"]
P --> I["Info.plist"]
F["Flutter/Generated.xcconfig"] --> T
```

**Diagram sources**
- [project.pbxproj](file://ios/Runner.xcodeproj/project.pbxproj)
- [Runner.xcscheme](file://ios/Runner.xcodeproj/xcshareddata/xcschemes/Runner.xcscheme)
- [Generated.xcconfig](file://ios/Flutter/Generated.xcconfig)

**Section sources**
- [project.pbxproj](file://ios/Runner.xcodeproj/project.pbxproj)
- [Runner.xcscheme](file://ios/Runner.xcodeproj/xcshareddata/xcschemes/Runner.xcscheme)
- [Generated.xcconfig](file://ios/Flutter/Generated.xcconfig)

### Info.plist Settings and Bundle Metadata
- Bundle identifiers, display name, and versioning are set via CFBundle keys.
- Scene configuration binds SceneDelegate and Main storyboard.
- Supported orientations include portrait and landscape for both phone and tablet.
- Minimum OS requirement is declared via LSRequiresIPhoneOS.

```mermaid
flowchart TD
A["CFBundleDisplayName / Name / Identifier"] --> B["Bundle Metadata"]
C["LSRequiresIPhoneOS"] --> D["Minimum OS Requirement"]
E["UIApplicationSceneManifest"] --> F["SceneDelegate Binding"]
G["UISupportedInterfaceOrientations"] --> H["Orientation Support"]
```

**Diagram sources**
- [Info.plist](file://ios/Runner/Info.plist)

**Section sources**
- [Info.plist](file://ios/Runner/Info.plist)

### iOS-Specific Entitlements for Offline Data Access
- No explicit entitlements are present in the repository snapshot.
- For offline-first apps, consider adding appropriate entitlements (e.g., iCloud, Network Extensions) depending on data access needs.
- Ensure any entitlements align with App Store policies and security review expectations.

[No sources needed since this section provides general guidance]

### Platform-Specific File Handling for JSON Assets
- The JSON asset is included in pubspec.yaml under flutter.assets.
- At runtime, the app loads the asset via Flutter’s asset bundle and parses the JSON for UI rendering.
- The asset is large; ensure efficient parsing and caching strategies in the Dart layer.

```mermaid
flowchart TD
Asset["assets/data/amani-ui-ready.json"] --> Pubspec["pubspec.yaml assets"]
Pubspec --> Bundle["Flutter Asset Bundle"]
Bundle --> Load["Dart loads asset"]
Load --> Parse["Parse JSON"]
Parse --> UI["Render UI"]
```

**Diagram sources**
- [pubspec.yaml](file://pubspec.yaml)
- [amani-ui-ready.json](file://assets/data/amani-ui-ready.json)
- [main.dart](file://lib/main.dart)

**Section sources**
- [pubspec.yaml](file://pubspec.yaml)
- [amani-ui-ready.json](file://assets/data/amani-ui-ready.json)
- [main.dart](file://lib/main.dart)

### iOS-Specific UI Adaptations and Right-to-Left Language Support
- Locale is set to Arabic in the Dart entry point.
- Directionality is forced to RTL globally for all screens.
- Material and Cupertino localizations delegates are included for localized UI strings.

```mermaid
classDiagram
class AmaniSecurityCoachApp {
+locale : ar
+supportedLocales : [ar, en]
+localizationsDelegates
+builder(Directionality rtl)
}
```

**Diagram sources**
- [main.dart](file://lib/main.dart)

**Section sources**
- [main.dart](file://lib/main.dart)

### Device-Specific Optimizations for Arabic Cybersecurity Content
- The JSON includes localized Arabic strings for titles, descriptions, threats, audit steps, and fix steps.
- UI configuration toggles visibility of risk score, tags, threats, audit steps, and fix steps based on settings.
- Consider optimizing font rendering and text truncation for long Arabic phrases.

**Section sources**
- [amani-ui-ready.json](file://assets/data/amani-ui-ready.json)

## Dependency Analysis
The iOS integration depends on Flutter’s implicit engine initialization and plugin registration. The Dart layer depends on the asset pipeline for JSON content and on localization for RTL layout.

```mermaid
graph TB
App["AppDelegate.swift"] --> Reg["GeneratedPluginRegistrant"]
App --> Engine["Flutter Engine"]
Info["Info.plist"] --> Scene["SceneDelegate.swift"]
DartMain["lib/main.dart"] --> Assets["assets/data/amani-ui-ready.json"]
DartMain --> Localizations["flutter_localizations"]
DartMain --> Theme["app themes"]
```

**Diagram sources**
- [AppDelegate.swift](file://ios/Runner/AppDelegate.swift)
- [SceneDelegate.swift](file://ios/Runner/SceneDelegate.swift)
- [Info.plist](file://ios/Runner/Info.plist)
- [main.dart](file://lib/main.dart)
- [amani-ui-ready.json](file://assets/data/amani-ui-ready.json)
- [pubspec.yaml](file://pubspec.yaml)

**Section sources**
- [AppDelegate.swift](file://ios/Runner/AppDelegate.swift)
- [SceneDelegate.swift](file://ios/Runner/SceneDelegate.swift)
- [Info.plist](file://ios/Runner/Info.plist)
- [main.dart](file://lib/main.dart)
- [amani-ui-ready.json](file://assets/data/amani-ui-ready.json)
- [pubspec.yaml](file://pubspec.yaml)

## Performance Considerations
- Keep JSON parsing efficient; avoid repeated full loads by caching parsed data in memory.
- Use lazy loading for large lists and virtualization for long UI lists.
- Minimize asset sizes and leverage Flutter’s tree-shaking and asset compression.
- Profile on real devices to validate performance for Arabic text rendering and RTL layouts.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
- If plugins fail to register, verify the implicit engine delegate callback and ensure GeneratedPluginRegistrant is built.
- If scenes do not initialize, confirm Info.plist scene configuration matches the SceneDelegate class name and storyboard references.
- If assets are missing, verify the asset path in pubspec.yaml and ensure the file exists in the assets directory.
- For localization issues, confirm supported locales and localizations delegates include material, widgets, and cupertino delegates.

**Section sources**
- [AppDelegate.swift](file://ios/Runner/AppDelegate.swift)
- [Info.plist](file://ios/Runner/Info.plist)
- [pubspec.yaml](file://pubspec.yaml)
- [main.dart](file://lib/main.dart)

## iOS App Store Submission and Review
- Deployment target and minimum OS version: Ensure the Xcode project and Flutter xcconfig specify a minimum iOS version compatible with your audience. The repository snapshot does not define a minimum deployment target in the provided files; configure this in Xcode project settings.
- Sandbox and data protection: Since the app is offline-first, ensure data is stored securely using Apple’s sandbox and consider enabling appropriate file protection where applicable.
- Privacy declarations: Add NSPrivacyCollectedDataTypes and related privacy labels if collecting any data.
- App Store review considerations for security assessment apps:
  - Clearly describe offline capabilities and data retention.
  - Demonstrate compliance with Apple’s privacy guidelines.
  - Provide test accounts and clear reproduction steps for reviewers.
  - Avoid misleading claims; ensure all security statements are substantiated.

[No sources needed since this section provides general guidance]

## Conclusion
AMANI Security Coach integrates tightly with Flutter on iOS, leveraging implicit engine initialization, minimal scene configuration, and a robust asset pipeline. The Dart entry point establishes Arabic localization and RTL layout, while the JSON asset supplies comprehensive cybersecurity content. For App Store readiness, ensure proper deployment targets, sandboxing, and privacy declarations, and prepare clear reviewer documentation for the offline-first security assessment nature of the app.