# Web Integration

<cite>
**Referenced Files in This Document**
- [web/index.html](file://web/index.html)
- [web/manifest.json](file://web/manifest.json)
- [pubspec.yaml](file://pubspec.yaml)
- [lib/main.dart](file://lib/main.dart)
- [lib/services/control_file_service.dart](file://lib/services/control_file_service.dart)
- [lib/services/control_file_service_web.dart](file://lib/services/control_file_service_web.dart)
- [build/web/flutter_service_worker.js](file://build/web/flutter_service_worker.js)
- [build/web/flutter_bootstrap.js](file://build/web/flutter_bootstrap.js)
- [assets/data/amani-ui-ready.json](file://assets/data/amani-ui-ready.json)
- [lib/screens/home_screen.dart](file://lib/screens/home_screen.dart)
- [lib/utils/app_formatters.dart](file://lib/utils/app_formatters.dart)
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
This document provides comprehensive web platform integration guidance for AMANI Security Coach. It focuses on Progressive Web App (PWA) configuration, service worker behavior, offline capability considerations, HTML entry point setup, responsive design, browser compatibility, Arabic content rendering, cybersecurity-focused optimizations, JSON asset handling, and deployment considerations. The goal is to enable reliable web delivery of the security assessment experience with robust offline readiness and cross-browser compatibility.

## Project Structure
The web platform is built with Flutter and served via a standard web server. Key web assets and build outputs include:
- HTML entry point and manifest for PWA metadata
- Flutter bootstrap and service worker scripts
- Localized Arabic content delivered as JSON
- Responsive UI components and localization utilities

```mermaid
graph TB
subgraph "Web Build Artifacts"
A["web/index.html"]
B["web/manifest.json"]
C["build/web/flutter_bootstrap.js"]
D["build/web/flutter_service_worker.js"]
E["build/web/main.dart.js"]
F["build/web/assets/data/amani-ui-ready.json"]
end
subgraph "Flutter App"
G["lib/main.dart"]
H["lib/services/control_file_service.dart"]
I["lib/services/control_file_service_web.dart"]
J["lib/screens/home_screen.dart"]
K["lib/utils/app_formatters.dart"]
end
A --> C
B --> G
C --> E
D --> G
F --> G
H --> I
J --> K
```

**Diagram sources**
- [web/index.html:1-47](file://web/index.html#L1-L47)
- [web/manifest.json:1-36](file://web/manifest.json#L1-L36)
- [build/web/flutter_bootstrap.js:1-43](file://build/web/flutter_bootstrap.js#L1-L43)
- [build/web/flutter_service_worker.js:1-32](file://build/web/flutter_service_worker.js#L1-L32)
- [lib/main.dart:1-60](file://lib/main.dart#L1-L60)
- [lib/services/control_file_service.dart:1-13](file://lib/services/control_file_service.dart#L1-L13)
- [lib/services/control_file_service_web.dart:1-42](file://lib/services/control_file_service_web.dart#L1-L42)
- [assets/data/amani-ui-ready.json:1-200](file://assets/data/amani-ui-ready.json#L1-L200)

**Section sources**
- [web/index.html:1-47](file://web/index.html#L1-L47)
- [web/manifest.json:1-36](file://web/manifest.json#L1-L36)
- [build/web/flutter_bootstrap.js:1-43](file://build/web/flutter_bootstrap.js#L1-L43)
- [build/web/flutter_service_worker.js:1-32](file://build/web/flutter_service_worker.js#L1-L32)
- [lib/main.dart:1-60](file://lib/main.dart#L1-L60)
- [pubspec.yaml:1-27](file://pubspec.yaml#L1-L27)

## Core Components
- PWA Manifest: Defines app identity, display mode, theme colors, orientation, and icon sets for installability and home screen presence.
- HTML Entry Point: Declares base href, meta tags, Apple touch icon, favicon, and links to the manifest and Flutter bootstrap script.
- Bootstrap Loader: Initializes the Flutter engine, loads service worker, and selects renderer/build variants based on environment capabilities.
- Service Worker: Handles install/activate lifecycle and unregisters itself to ensure fresh updates.
- Localization and RTL: Sets Arabic locale, RTL directionality, and localized labels for domains and statuses.
- JSON Asset Pipeline: Loads the UI-ready dataset containing controls, domains, and localized Arabic content.
- Web-Specific File Handling: Provides download and upload of JSON files using browser APIs.

**Section sources**
- [web/manifest.json:1-36](file://web/manifest.json#L1-L36)
- [web/index.html:1-47](file://web/index.html#L1-L47)
- [build/web/flutter_bootstrap.js:1-43](file://build/web/flutter_bootstrap.js#L1-L43)
- [build/web/flutter_service_worker.js:1-32](file://build/web/flutter_service_worker.js#L1-L32)
- [lib/main.dart:10-60](file://lib/main.dart#L10-L60)
- [assets/data/amani-ui-ready.json:1-200](file://assets/data/amani-ui-ready.json#L1-L200)
- [lib/services/control_file_service_web.dart:1-42](file://lib/services/control_file_service_web.dart#L1-L42)

## Architecture Overview
The web runtime integrates Flutter’s web engine with browser-native capabilities. The bootstrap script configures the engine, registers the service worker, and loads the Dart entrypoint. The app initializes with Arabic locale and RTL layout, then loads the JSON dataset for UI rendering. Web-specific features use dart:html for file operations.

```mermaid
sequenceDiagram
participant Browser as "Browser"
participant HTML as "web/index.html"
participant Boot as "flutter_bootstrap.js"
participant SW as "flutter_service_worker.js"
participant App as "lib/main.dart"
participant JSON as "amani-ui-ready.json"
Browser->>HTML : Request /
HTML-->>Browser : HTML with manifest link and bootstrap script
Browser->>Boot : Load and execute bootstrap
Boot->>SW : Register service worker
Boot->>App : Initialize Flutter engine and app
App->>JSON : Load UI-ready dataset
App-->>Browser : Render Arabic UI with RTL
```

**Diagram sources**
- [web/index.html:1-47](file://web/index.html#L1-L47)
- [build/web/flutter_bootstrap.js:1-43](file://build/web/flutter_bootstrap.js#L1-L43)
- [build/web/flutter_service_worker.js:1-32](file://build/web/flutter_service_worker.js#L1-L32)
- [lib/main.dart:10-60](file://lib/main.dart#L10-L60)
- [assets/data/amani-ui-ready.json:1-200](file://assets/data/amani-ui-ready.json#L1-L200)

## Detailed Component Analysis

### PWA Configuration and Manifest
- Identity and Display: App name, short name, standalone display, and orientation are defined to support home screen installation and full-screen presentation.
- Colors and Theme: Background and theme colors align with the brand palette.
- Icons: Standard and maskable PNG icons are provided for various sizes to ensure crisp rendering across devices and OS modes.
- Start URL: Uses current directory to support hosting under subpaths.

Implementation references:
- [web/manifest.json:1-36](file://web/manifest.json#L1-L36)

**Section sources**
- [web/manifest.json:1-36](file://web/manifest.json#L1-L36)

### HTML Entry Point and Meta Tags
- Base Href: Supports deployment under subpaths via the placeholder replaced by Flutter build.
- IE Compatibility: Ensures Edge/IE compatibility header is respected.
- iOS Meta Tags: Enables Apple touch icon and mobile web app capability.
- Favicon: Adds a PNG favicon for tab and address bar representation.
- Manifest Link: Links to the PWA manifest for installability.

Implementation references:
- [web/index.html:1-47](file://web/index.html#L1-L47)

**Section sources**
- [web/index.html:1-47](file://web/index.html#L1-L47)

### Service Worker Lifecycle and Updates
- Install: Immediately moves to activated state.
- Activate: Unregisters the current service worker registration and navigates all clients to refresh and discard old caches.
- Deprecation Notice: The script warns that Flutter’s service worker is deprecated and will be removed in a future release.

Implementation references:
- [build/web/flutter_service_worker.js:1-32](file://build/web/flutter_service_worker.js#L1-L32)

**Section sources**
- [build/web/flutter_service_worker.js:1-32](file://build/web/flutter_service_worker.js#L1-L32)

### Bootstrap Loader and Renderer Selection
- Trusted Types Policy: Applies a policy to restrict script URLs.
- Service Worker Loading: Registers the service worker with timeout handling and activation waiting.
- Engine Initialization: Chooses compatible renderer/build based on environment capabilities (e.g., WebAssembly GC, WebGL).
- CanvasKit/SKWASM: Selects appropriate rendering backend and loads WASM modules accordingly.

Implementation references:
- [build/web/flutter_bootstrap.js:1-43](file://build/web/flutter_bootstrap.js#L1-L43)

**Section sources**
- [build/web/flutter_bootstrap.js:1-43](file://build/web/flutter_bootstrap.js#L1-L43)

### Localization, RTL, and Themes
- Locale: Sets Arabic as primary locale with English fallback.
- Directionality: Wraps the app tree with RTL text direction for Arabic content.
- Themes: Dark theme is enabled and customized via theme provider.

Implementation references:
- [lib/main.dart:28-60](file://lib/main.dart#L28-L60)

**Section sources**
- [lib/main.dart:28-60](file://lib/main.dart#L28-L60)

### Responsive Design and Layout
- Adaptive Grid: Dashboard adapts column count based on viewport width thresholds.
- Content Constraints: Uses maxWidth constraints and flexible layouts for wide screens.
- Typography and Spacing: Consistent spacing and typography scales for readability.

Implementation references:
- [lib/screens/home_screen.dart:471-853](file://lib/screens/home_screen.dart#L471-L853)

**Section sources**
- [lib/screens/home_screen.dart:471-853](file://lib/screens/home_screen.dart#L471-L853)

### Arabic Content Rendering and Labels
- Domain Names: Translates English domain keys to Arabic using a mapping utility.
- Statuses, Effort, Complexity, Levels, Control Types, Platforms: All rendered in Arabic for end-user comprehension.

Implementation references:
- [lib/utils/app_formatters.dart:1-109](file://lib/utils/app_formatters.dart#L1-L109)

**Section sources**
- [lib/utils/app_formatters.dart:1-109](file://lib/utils/app_formatters.dart#L1-L109)

### JSON Asset Loading and Dataset Structure
- Asset Declaration: The JSON dataset is included as an app asset.
- Dataset Scope: Contains dashboard metrics, settings, learning paths, and localized Arabic fields for controls and threats.
- UI Ready: The dataset is designed for immediate UI consumption with localized labels and structured risk information.

Implementation references:
- [pubspec.yaml:25-27](file://pubspec.yaml#L25-L27)
- [assets/data/amani-ui-ready.json:1-200](file://assets/data/amani-ui-ready.json#L1-L200)

**Section sources**
- [pubspec.yaml:25-27](file://pubspec.yaml#L25-L27)
- [assets/data/amani-ui-ready.json:1-200](file://assets/data/amani-ui-ready.json#L1-L200)

### Web-Specific File Download and Upload
- Download: Creates a Blob from JSON content, generates an object URL, triggers a hidden anchor click, and revokes the URL afterward.
- Upload: Opens a file picker restricted to JSON types, reads the selected file as text, and resolves with the content.

Implementation references:
- [lib/services/control_file_service_web.dart:1-42](file://lib/services/control_file_service_web.dart#L1-L42)
- [lib/services/control_file_service.dart:1-13](file://lib/services/control_file_service.dart#L1-L13)

**Section sources**
- [lib/services/control_file_service_web.dart:1-42](file://lib/services/control_file_service_web.dart#L1-L42)
- [lib/services/control_file_service.dart:1-13](file://lib/services/control_file_service.dart#L1-L13)

### Offline Capability and PWA Installation
- PWA Manifest: Provides installability metadata and icons.
- Service Worker: Registers and activates; unregisters itself to ensure fresh updates.
- Bootstrap Script: Manages renderer selection and engine initialization.
- Limitation: The current service worker does not implement caching strategies for offline-first behavior. To achieve true offline-first, implement a caching strategy in the service worker and pre-cache critical assets.

Implementation references:
- [web/manifest.json:1-36](file://web/manifest.json#L1-L36)
- [build/web/flutter_service_worker.js:1-32](file://build/web/flutter_service_worker.js#L1-L32)
- [build/web/flutter_bootstrap.js:1-43](file://build/web/flutter_bootstrap.js#L1-L43)

**Section sources**
- [web/manifest.json:1-36](file://web/manifest.json#L1-L36)
- [build/web/flutter_service_worker.js:1-32](file://build/web/flutter_service_worker.js#L1-L32)
- [build/web/flutter_bootstrap.js:1-43](file://build/web/flutter_bootstrap.js#L1-L43)

## Dependency Analysis
The web runtime depends on the Flutter web engine and browser capabilities. The bootstrap loader coordinates service worker registration and renderer selection. The app depends on the JSON dataset for UI rendering and uses web-specific services for file operations.

```mermaid
graph LR
Index["web/index.html"] --> Boot["build/web/flutter_bootstrap.js"]
Boot --> SW["build/web/flutter_service_worker.js"]
Boot --> App["lib/main.dart"]
App --> JSON["assets/data/amani-ui-ready.json"]
App --> WebSvc["lib/services/control_file_service_web.dart"]
App --> RTL["lib/utils/app_formatters.dart"]
```

**Diagram sources**
- [web/index.html:1-47](file://web/index.html#L1-L47)
- [build/web/flutter_bootstrap.js:1-43](file://build/web/flutter_bootstrap.js#L1-L43)
- [build/web/flutter_service_worker.js:1-32](file://build/web/flutter_service_worker.js#L1-L32)
- [lib/main.dart:10-60](file://lib/main.dart#L10-L60)
- [assets/data/amani-ui-ready.json:1-200](file://assets/data/amani-ui-ready.json#L1-L200)
- [lib/services/control_file_service_web.dart:1-42](file://lib/services/control_file_service_web.dart#L1-L42)
- [lib/utils/app_formatters.dart:1-109](file://lib/utils/app_formatters.dart#L1-L109)

**Section sources**
- [web/index.html:1-47](file://web/index.html#L1-L47)
- [build/web/flutter_bootstrap.js:1-43](file://build/web/flutter_bootstrap.js#L1-L43)
- [build/web/flutter_service_worker.js:1-32](file://build/web/flutter_service_worker.js#L1-L32)
- [lib/main.dart:10-60](file://lib/main.dart#L10-L60)
- [assets/data/amani-ui-ready.json:1-200](file://assets/data/amani-ui-ready.json#L1-L200)
- [lib/services/control_file_service_web.dart:1-42](file://lib/services/control_file_service_web.dart#L1-L42)
- [lib/utils/app_formatters.dart:1-109](file://lib/utils/app_formatters.dart#L1-L109)

## Performance Considerations
- Renderer Selection: The bootstrap script chooses a renderer based on environment capabilities (WebAssembly GC, WebGL). Prefer environments with WebAssembly GC and WebGL for optimal performance.
- Asset Loading: The JSON dataset is bundled as an asset; ensure it is gzipped by the web server to reduce transfer size.
- Font and CanvasKit: CanvasKit variants are selected depending on Chromium codecs and break iterators; ensure fonts are optimized and preloaded where beneficial.
- Caching Strategy: Implement a service worker caching strategy to improve offline performance and reduce repeated downloads of the JSON dataset.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
- Service Worker Deprecation Warning: The service worker script logs a deprecation notice indicating it will be removed in a future Flutter release. Plan to migrate to a custom service worker with explicit caching strategies.
- Client Navigation on Activation: During activation, the service worker attempts to navigate all clients to ensure they are not using the old service worker. If navigation fails, a warning is logged.
- Bootstrap Timeout: The bootstrap loader enforces a timeout when preparing the service worker. Exceeding the timeout logs a warning and continues.
- File Operations: Web file download/upload relies on browser APIs. If downloads fail, verify Blob creation and anchor click behavior. For uploads, ensure the file picker dialog is triggered and the FileReader completes successfully.

**Section sources**
- [build/web/flutter_service_worker.js:1-32](file://build/web/flutter_service_worker.js#L1-L32)
- [build/web/flutter_bootstrap.js:1-43](file://build/web/flutter_bootstrap.js#L1-L43)
- [lib/services/control_file_service_web.dart:1-42](file://lib/services/control_file_service_web.dart#L1-L42)

## Conclusion
AMANI Security Coach’s web platform leverages Flutter’s web engine with a PWA manifest and service worker integration. The app supports Arabic locales and RTL layouts, delivers responsive UI components, and handles JSON assets efficiently. While the current service worker does not implement offline-first caching, the foundation is present to add robust caching strategies and further optimize performance for Arabic content and security assessments.

[No sources needed since this section summarizes without analyzing specific files]

## Appendices

### Browser Compatibility Requirements
- Environment Capabilities: The bootstrap script evaluates browser engines, WebAssembly GC support, WebGL availability, and Chromium codecs to select compatible renderers.
- Recommendations: Prefer modern browsers with WebAssembly GC and WebGL support for best performance. Test on Edge, Chrome, Firefox, and Safari to ensure consistent behavior.

**Section sources**
- [build/web/flutter_bootstrap.js:1-43](file://build/web/flutter_bootstrap.js#L1-L43)

### Deployment Considerations
- Static Hosting: Serve the build/web directory from a static web server with proper MIME types for JS, JSON, and images.
- Subpath Deployment: Use the base href mechanism to support deployment under subpaths.
- CDN Integration: Place assets behind a CDN to accelerate delivery of JavaScript, canvaskit binaries, and JSON datasets. Enable compression and caching headers.
- HTTPS: Deploy over HTTPS to enable service worker registration and secure file operations.

**Section sources**
- [web/index.html:17](file://web/index.html#L17)
- [build/web/flutter_bootstrap.js:1-43](file://build/web/flutter_bootstrap.js#L1-L43)

### Cross-Browser Compatibility Testing
- Renderer Variants: Test on browsers with and without WebAssembly GC and WebGL to validate renderer selection.
- File APIs: Verify download and upload flows across Edge, Chrome, Firefox, and Safari.
- Localization: Confirm Arabic RTL rendering and font rendering across platforms.

**Section sources**
- [lib/main.dart:38-52](file://lib/main.dart#L38-L52)
- [lib/services/control_file_service_web.dart:1-42](file://lib/services/control_file_service_web.dart#L1-L42)