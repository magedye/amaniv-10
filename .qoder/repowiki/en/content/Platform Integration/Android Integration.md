# Android Integration

<cite>
**Referenced Files in This Document**
- [AndroidManifest.xml](file://android/app/src/main/AndroidManifest.xml)
- [MainActivity.kt](file://android/app/src/main/kotlin/com/amani/securitycoach/amani_security_coach/MainActivity.kt)
- [styles.xml](file://android/app/src/main/res/values/styles.xml)
- [build.gradle.kts (app)](file://android/app/build.gradle.kts)
- [build.gradle.kts (root)](file://android/build.gradle.kts)
- [gradle.properties](file://android/gradle.properties)
- [gradle-wrapper.properties](file://android/gradle/wrapper/gradle-wrapper.properties)
- [settings.gradle.kts](file://android/settings.gradle.kts)
- [debug AndroidManifest.xml](file://android/app/src/debug/AndroidManifest.xml)
- [profile AndroidManifest.xml](file://android/app/src/profile/AndroidManifest.xml)
- [pubspec.yaml](file://pubspec.yaml)
- [amani-ui-ready.json](file://assets/data/amani-ui-ready.json)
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
This document provides comprehensive Android platform integration guidance for AMANI Security Coach. It covers AndroidManifest configuration, Flutter embedding setup, build configuration, permissions, offline-first data loading, APK build and signing, distribution considerations, and Android-specific UI and device compatibility for cybersecurity assessments.

## Project Structure
The Android integration resides under the android directory and integrates with the Flutter application via Gradle Kotlin DSL. The app module defines the Android entry point, permissions, and Flutter embedding metadata. Build scripts configure SDK versions, Java/Kotlin compatibility, and Gradle wrapper distribution.

```mermaid
graph TB
subgraph "Android Module"
A["AndroidManifest.xml"]
B["MainActivity.kt"]
C["res/values/styles.xml"]
D["app/build.gradle.kts"]
E["src/debug/AndroidManifest.xml"]
F["src/profile/AndroidManifest.xml"]
end
subgraph "Gradle Configuration"
G["build.gradle.kts (root)"]
H["gradle.properties"]
I["gradle/wrapper/gradle-wrapper.properties"]
J["settings.gradle.kts"]
end
subgraph "Flutter Assets"
K["pubspec.yaml"]
L["assets/data/amani-ui-ready.json"]
end
A --> B
D --> A
D --> K
G --> D
J --> D
H --> D
I --> J
K --> L
```

**Diagram sources**
- [AndroidManifest.xml:1-46](file://android/app/src/main/AndroidManifest.xml#L1-L46)
- [MainActivity.kt:1-6](file://android/app/src/main/kotlin/com/amani/securitycoach/amani_security_coach/MainActivity.kt#L1-L6)
- [styles.xml:1-19](file://android/app/src/main/res/values/styles.xml#L1-L19)
- [build.gradle.kts (app):1-45](file://android/app/build.gradle.kts#L1-L45)
- [build.gradle.kts (root):1-25](file://android/build.gradle.kts#L1-L25)
- [gradle.properties:1-4](file://android/gradle.properties#L1-L4)
- [gradle-wrapper.properties:1-6](file://android/gradle/wrapper/gradle-wrapper.properties#L1-L6)
- [settings.gradle.kts:1-27](file://android/settings.gradle.kts#L1-L27)
- [debug AndroidManifest.xml:1-8](file://android/app/src/debug/AndroidManifest.xml#L1-L8)
- [profile AndroidManifest.xml:1-8](file://android/app/src/profile/AndroidManifest.xml#L1-L8)
- [pubspec.yaml:1-27](file://pubspec.yaml#L1-L27)
- [amani-ui-ready.json:1-200](file://assets/data/amani-ui-ready.json#L1-L200)

**Section sources**
- [AndroidManifest.xml:1-46](file://android/app/src/main/AndroidManifest.xml#L1-L46)
- [build.gradle.kts (app):1-45](file://android/app/build.gradle.kts#L1-L45)
- [build.gradle.kts (root):1-25](file://android/build.gradle.kts#L1-L25)
- [gradle.properties:1-4](file://android/gradle.properties#L1-L4)
- [gradle-wrapper.properties:1-6](file://android/gradle/wrapper/gradle-wrapper.properties#L1-L6)
- [settings.gradle.kts:1-27](file://android/settings.gradle.kts#L1-L27)
- [pubspec.yaml:1-27](file://pubspec.yaml#L1-L27)

## Core Components
- Android entry activity and Flutter embedding:
  - MainActivity extends FlutterActivity and is declared in the manifest with export and Flutter embedding metadata.
  - The manifest sets hardware acceleration and configChanges for optimal rendering and lifecycle handling.
- Build configuration:
  - The app module uses Gradle Kotlin DSL with Flutter Gradle Plugin and Kotlin Android plugin.
  - Java/Kotlin compatibility is set to version 17; compileSdk and targetSdk align with Flutter-managed versions.
  - Build types define release signing using debug signing by default.
- Permissions:
  - Debug and profile manifests declare internet permission for development and hot reload.
  - No runtime permissions are declared in the main manifest; network access is limited to development mode.
- Asset and offline-first data:
  - The Flutter pubspec declares an asset path for JSON data.
  - The JSON file is large and intended for offline consumption by the app.

**Section sources**
- [AndroidManifest.xml:6-32](file://android/app/src/main/AndroidManifest.xml#L6-L32)
- [MainActivity.kt:1-6](file://android/app/src/main/kotlin/com/amani/securitycoach/amani_security_coach/MainActivity.kt#L1-L6)
- [build.gradle.kts (app):8-44](file://android/app/build.gradle.kts#L8-L44)
- [debug AndroidManifest.xml:1-8](file://android/app/src/debug/AndroidManifest.xml#L1-L8)
- [profile AndroidManifest.xml:1-8](file://android/app/src/profile/AndroidManifest.xml#L1-L8)
- [pubspec.yaml:23-27](file://pubspec.yaml#L23-L27)
- [amani-ui-ready.json:1-200](file://assets/data/amani-ui-ready.json#L1-L200)

## Architecture Overview
The Android integration centers on the MainActivity as the Flutter entry point, configured with hardware acceleration and comprehensive configChanges. The Gradle configuration delegates SDK and version management to Flutter while enforcing Java/Kotlin 17 compatibility. The app consumes a bundled JSON asset for offline-first operation.

```mermaid
graph TB
subgraph "Android Layer"
M["MainActivity.kt"]
N["AndroidManifest.xml"]
O["styles.xml"]
end
subgraph "Flutter Layer"
P["pubspec.yaml"]
Q["assets/data/amani-ui-ready.json"]
end
subgraph "Build Layer"
R["app/build.gradle.kts"]
S["settings.gradle.kts"]
T["gradle.properties"]
U["gradle-wrapper.properties"]
V["build.gradle.kts (root)"]
end
N --> M
M --> P
P --> Q
R --> N
S --> R
T --> R
U --> S
V --> R
```

**Diagram sources**
- [MainActivity.kt:1-6](file://android/app/src/main/kotlin/com/amani/securitycoach/amani_security_coach/MainActivity.kt#L1-L6)
- [AndroidManifest.xml:1-46](file://android/app/src/main/AndroidManifest.xml#L1-L46)
- [styles.xml:1-19](file://android/app/src/main/res/values/styles.xml#L1-L19)
- [pubspec.yaml:23-27](file://pubspec.yaml#L23-L27)
- [amani-ui-ready.json:1-200](file://assets/data/amani-ui-ready.json#L1-L200)
- [build.gradle.kts (app):1-45](file://android/app/build.gradle.kts#L1-L45)
- [settings.gradle.kts:1-27](file://android/settings.gradle.kts#L1-L27)
- [gradle.properties:1-4](file://android/gradle.properties#L1-L4)
- [gradle-wrapper.properties:1-6](file://android/gradle/wrapper/gradle-wrapper.properties#L1-L6)
- [build.gradle.kts (root):1-25](file://android/build.gradle.kts#L1-L25)

## Detailed Component Analysis

### AndroidManifest Configuration
- Activity declaration:
  - MainActivity is exported and uses singleTop launch mode for predictable navigation.
  - ConfigChanges includes orientation, keyboard visibility, font scale, UI mode, and density to ensure smooth transitions.
  - Hardware acceleration is enabled for improved rendering performance.
- Flutter embedding:
  - Flutter embedding version 2 is declared via meta-data.
  - NormalTheme meta-data applies a themed window during initialization.
- Intent filter:
  - MAIN action with LAUNCHER category makes MainActivity the app icon screen.
- Queries:
  - Declares PROCESS_TEXT intent for text processing capabilities used by Flutter plugins.

**Section sources**
- [AndroidManifest.xml:6-32](file://android/app/src/main/AndroidManifest.xml#L6-L32)

### MainActivity and Flutter Embedding
- MainActivity extends FlutterActivity, enabling Flutter’s Android embedding.
- The class file is minimal, delegating lifecycle and rendering to Flutter.

**Section sources**
- [MainActivity.kt:1-6](file://android/app/src/main/kotlin/com/amani/securitycoach/amani_security_coach/MainActivity.kt#L1-L6)

### Styles and Themes
- LaunchTheme displays a splash screen background until Flutter initializes.
- NormalTheme sets the window background color for the initialized app window.

**Section sources**
- [styles.xml:3-17](file://android/app/src/main/res/values/styles.xml#L3-L17)

### Build Configuration (Gradle Kotlin DSL)
- Plugins:
  - Android application, Kotlin Android, and Flutter Gradle Plugin are applied in order.
- Android block:
  - Namespace and SDK versions are managed via Flutter properties.
  - Java/Kotlin compatibility set to 17 for both source and target.
  - Application ID, minSdk, targetSdk, versionCode, and versionName are derived from Flutter.
- Build types:
  - Release uses debug signing by default; customize signingConfig for production builds.
- Flutter block:
  - Source points to the Flutter project root.

**Section sources**
- [build.gradle.kts (app):1-45](file://android/app/build.gradle.kts#L1-L45)

### Root Build and Wrapper Properties
- Repositories:
  - Google and Maven Central configured globally.
- Build directory:
  - Centralized build directory under the project root for all subprojects.
- Clean task:
  - Deletes the centralized build directory.
- Gradle wrapper:
  - Uses Gradle distribution URL pointing to a specific version zip.

**Section sources**
- [build.gradle.kts (root):1-25](file://android/build.gradle.kts#L1-L25)
- [gradle-wrapper.properties:1-6](file://android/gradle/wrapper/gradle-wrapper.properties#L1-L6)

### Settings and Plugin Management
- Plugin management:
  - Loads Flutter SDK path from local.properties and includes the Gradle build script from Flutter tools.
  - Declares repositories for plugins and includes the app module.
- Version pins:
  - Android Gradle Plugin and Kotlin Android plugin versions are pinned.

**Section sources**
- [settings.gradle.kts:1-27](file://android/settings.gradle.kts#L1-L27)

### Permissions and Network Access
- Debug and profile manifests:
  - Declare INTERNET permission for development and hot reload.
- Main manifest:
  - No explicit runtime permissions are declared; network access is limited to development modes.
- Recommendations:
  - For production, add only required permissions and guard network usage behind feature flags.

**Section sources**
- [debug AndroidManifest.xml:1-8](file://android/app/src/debug/AndroidManifest.xml#L1-L8)
- [profile AndroidManifest.xml:1-8](file://android/app/src/profile/AndroidManifest.xml#L1-L8)
- [AndroidManifest.xml:1-46](file://android/app/src/main/AndroidManifest.xml#L1-L46)

### Offline-First Data Loading and File System Access
- Asset declaration:
  - The pubspec declares the JSON asset path for bundling.
- Data file:
  - The JSON file is large and intended for offline consumption by the app.
- Implementation guidance:
  - Load the asset at startup and parse locally for offline-first operation.
  - Avoid runtime file system access for JSON unless additional dynamic files are introduced.

**Section sources**
- [pubspec.yaml:23-27](file://pubspec.yaml#L23-L27)
- [amani-ui-ready.json:1-200](file://assets/data/amani-ui-ready.json#L1-L200)

### APK Build Process, Signing, and Distribution
- Build types:
  - Release currently uses debug signing; replace with a proper release signingConfig before distribution.
- Distribution considerations:
  - Enable ProGuard/R8 via standard Flutter mechanisms if code shrinking is desired.
  - Consider adding versionName and versionCode management aligned with release cadence.
- Gradle wrapper:
  - The wrapper points to a specific Gradle version; keep it updated for reproducible builds.

**Section sources**
- [build.gradle.kts (app):33-40](file://android/app/build.gradle.kts#L33-L40)
- [gradle-wrapper.properties:1-6](file://android/gradle/wrapper/gradle-wrapper.properties#L1-L6)

### Android-Specific UI Adaptations and Device Compatibility
- UI themes:
  - LaunchTheme and NormalTheme provide consistent initial and post-initialization visuals.
- ConfigChanges:
  - Comprehensive configChanges support ensures smooth orientation and layout changes.
- Hardware acceleration:
  - Enabled for improved rendering performance.
- Device compatibility:
  - minSdk and targetSdk are managed by Flutter; adjust according to supported Android versions.

**Section sources**
- [styles.xml:3-17](file://android/app/src/main/res/values/styles.xml#L3-L17)
- [AndroidManifest.xml:12-13](file://android/app/src/main/AndroidManifest.xml#L12-L13)
- [build.gradle.kts (app):27-30](file://android/app/build.gradle.kts#L27-L30)

## Dependency Analysis
The Android module depends on Flutter Gradle Plugin and Kotlin Android plugin, with repositories configured centrally. The app module’s SDK and version properties are supplied by Flutter.

```mermaid
graph LR
A["settings.gradle.kts"] --> B["app/build.gradle.kts"]
C["build.gradle.kts (root)"] --> B
D["gradle.properties"] --> B
E["gradle-wrapper.properties"] --> A
F["pubspec.yaml"] --> B
```

**Diagram sources**
- [settings.gradle.kts:1-27](file://android/settings.gradle.kts#L1-L27)
- [build.gradle.kts (app):1-45](file://android/app/build.gradle.kts#L1-L45)
- [build.gradle.kts (root):1-25](file://android/build.gradle.kts#L1-L25)
- [gradle.properties:1-4](file://android/gradle.properties#L1-L4)
- [gradle-wrapper.properties:1-6](file://android/gradle/wrapper/gradle-wrapper.properties#L1-L6)
- [pubspec.yaml:1-27](file://pubspec.yaml#L1-L27)

**Section sources**
- [settings.gradle.kts:1-27](file://android/settings.gradle.kts#L1-L27)
- [build.gradle.kts (app):1-45](file://android/app/build.gradle.kts#L1-L45)
- [build.gradle.kts (root):1-25](file://android/build.gradle.kts#L1-L25)
- [gradle.properties:1-4](file://android/gradle.properties#L1-L4)
- [gradle-wrapper.properties:1-6](file://android/gradle/wrapper/gradle-wrapper.properties#L1-L6)
- [pubspec.yaml:1-27](file://pubspec.yaml#L1-L27)

## Performance Considerations
- Hardware acceleration is enabled in the manifest for smoother rendering.
- Java/Kotlin 17 compatibility ensures modern compiler optimizations.
- Centralized build directory reduces redundant builds across subprojects.
- Keep Gradle wrapper updated to benefit from performance improvements in Gradle distributions.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
- Manifest and embedding:
  - Ensure MainActivity is exported and Flutter embedding meta-data is present.
- Build failures:
  - Verify Gradle wrapper distribution URL and local.properties Flutter SDK path.
  - Confirm Java/Kotlin compatibility matches project requirements.
- Permissions:
  - For development, internet permission is acceptable; remove or restrict for production.
- Asset loading:
  - Confirm asset path in pubspec.yaml matches runtime load paths.

**Section sources**
- [AndroidManifest.xml:6-32](file://android/app/src/main/AndroidManifest.xml#L6-L32)
- [build.gradle.kts (app):13-20](file://android/app/build.gradle.kts#L13-L20)
- [settings.gradle.kts:2-9](file://android/settings.gradle.kts#L2-L9)
- [gradle-wrapper.properties:5-5](file://android/gradle/wrapper/gradle-wrapper.properties#L5-L5)
- [pubspec.yaml:25-27](file://pubspec.yaml#L25-L27)

## Conclusion
AMANI Security Coach integrates cleanly with Android through Flutter’s embedding and a straightforward Gradle configuration. The setup supports offline-first operation via bundled assets, enables hardware-accelerated rendering, and provides a foundation for secure, reproducible builds. Production readiness requires updating release signing, restricting permissions, and validating device compatibility.

[No sources needed since this section summarizes without analyzing specific files]

## Appendices
- Recommended next steps:
  - Configure release signingConfig in the app module.
  - Add only necessary runtime permissions.
  - Validate minSdk/targetSdk alignment with supported devices.
  - Consider enabling code shrinking and test instrumentation for quality assurance.

[No sources needed since this section provides general guidance]