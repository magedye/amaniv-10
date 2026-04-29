# Windows Integration

<cite>
**Referenced Files in This Document**
- [windows/CMakeLists.txt](file://windows/CMakeLists.txt)
- [windows/flutter/CMakeLists.txt](file://windows/flutter/CMakeLists.txt)
- [windows/runner/main.cpp](file://windows/runner/main.cpp)
- [windows/runner/win32_window.h](file://windows/runner/win32_window.h)
- [windows/runner/win32_window.cpp](file://windows/runner/win32_window.cpp)
- [windows/runner/flutter_window.h](file://windows/runner/flutter_window.h)
- [windows/runner/flutter_window.cpp](file://windows/runner/flutter_window.cpp)
- [windows/runner/utils.h](file://windows/runner/utils.h)
- [windows/runner/utils.cpp](file://windows/runner/utils.cpp)
- [windows/runner/runner.exe.manifest](file://windows/runner/runner.exe.manifest)
- [pubspec.yaml](file://pubspec.yaml)
- [assets/data/amani-ui-ready.json](file://assets/data/amani-ui-ready.json)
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
This document explains how AMANI Security Coach integrates with the Windows desktop platform. It covers CMake build configuration, Flutter engine linking, the Win32 entry point and window management, desktop-specific UI adaptations, Windows file system integration for JSON data access and local storage, Windows theme integration, deployment considerations, and performance optimizations tailored for cybersecurity assessment functionality.

## Project Structure
The Windows desktop integration is organized under the windows/ directory:
- Top-level CMake build configuration defines project-wide settings, build modes, compiler flags, and installation rules.
- Flutter-managed build rules define the Flutter engine linkage and wrapper libraries.
- The Windows runner implements the Win32 entry point, window lifecycle, and Flutter view hosting.

```mermaid
graph TB
A["windows/CMakeLists.txt<br/>Top-level build config"] --> B["windows/flutter/CMakeLists.txt<br/>Flutter engine and wrappers"]
A --> C["windows/runner/CMakeLists.txt<br/>Runner target"]
C --> D["windows/runner/main.cpp<br/>Win32 entry point"]
D --> E["windows/runner/win32_window.h/.cpp<br/>Win32 window base"]
D --> F["windows/runner/flutter_window.h/.cpp<br/>Flutter view host"]
F --> G["windows/runner/utils.h/.cpp<br/>Console and arg helpers"]
A --> H["windows/runner/runner.exe.manifest<br/>DPI and OS compatibility"]
I["pubspec.yaml<br/>Assets list"] --> J["assets/data/amani-ui-ready.json<br/>JSON data for UI"]
```

**Diagram sources**
- [windows/CMakeLists.txt:1-109](file://windows/CMakeLists.txt#L1-L109)
- [windows/flutter/CMakeLists.txt:1-110](file://windows/flutter/CMakeLists.txt#L1-L110)
- [windows/runner/main.cpp:1-44](file://windows/runner/main.cpp#L1-L44)
- [windows/runner/win32_window.h:1-103](file://windows/runner/win32_window.h#L1-L103)
- [windows/runner/win32_window.cpp:1-289](file://windows/runner/win32_window.cpp#L1-L289)
- [windows/runner/flutter_window.h:1-34](file://windows/runner/flutter_window.h#L1-L34)
- [windows/runner/flutter_window.cpp:1-72](file://windows/runner/flutter_window.cpp#L1-L72)
- [windows/runner/utils.h:1-20](file://windows/runner/utils.h#L1-L20)
- [windows/runner/utils.cpp:1-66](file://windows/runner/utils.cpp#L1-L66)
- [windows/runner/runner.exe.manifest:1-15](file://windows/runner/runner.exe.manifest#L1-L15)
- [pubspec.yaml:1-27](file://pubspec.yaml#L1-L27)
- [assets/data/amani-ui-ready.json:1-800](file://assets/data/amani-ui-ready.json#L1-L800)

**Section sources**
- [windows/CMakeLists.txt:1-109](file://windows/CMakeLists.txt#L1-L109)
- [windows/flutter/CMakeLists.txt:1-110](file://windows/flutter/CMakeLists.txt#L1-L110)
- [windows/runner/main.cpp:1-44](file://windows/runner/main.cpp#L1-L44)
- [windows/runner/win32_window.h:1-103](file://windows/runner/win32_window.h#L1-L103)
- [windows/runner/win32_window.cpp:1-289](file://windows/runner/win32_window.cpp#L1-L289)
- [windows/runner/flutter_window.h:1-34](file://windows/runner/flutter_window.h#L1-L34)
- [windows/runner/flutter_window.cpp:1-72](file://windows/runner/flutter_window.cpp#L1-L72)
- [windows/runner/utils.h:1-20](file://windows/runner/utils.h#L1-L20)
- [windows/runner/utils.cpp:1-66](file://windows/runner/utils.cpp#L1-L66)
- [windows/runner/runner.exe.manifest:1-15](file://windows/runner/runner.exe.manifest#L1-L15)
- [pubspec.yaml:1-27](file://pubspec.yaml#L1-L27)
- [assets/data/amani-ui-ready.json:1-800](file://assets/data/amani-ui-ready.json#L1-L800)

## Core Components
- CMake build configuration
  - Defines build modes (Debug, Profile, Release), Unicode preprocessor definitions, standard compiler settings, and installation rules for runtime assets and libraries.
  - Links the Flutter engine and generated plugins into the runner target.
- Win32 entry point
  - Initializes COM, sets up console redirection when applicable, constructs a Flutter project pointing to the data asset directory, creates a Flutter-hosting window, and runs the Win32 message loop.
- Win32 window base
  - Provides a DPI-aware window abstraction, handles WM_SIZE, WM_DPICHANGED, WM_DESTROY, and theme updates via registry and DWM attributes.
- Flutter window adapter
  - Hosts a Flutter view controller, registers plugins, and triggers initial show after the first frame.
- Utilities
  - Console attachment and UTF-16 to UTF-8 conversion for command-line arguments.
- Manifest and assets
  - PerMonitorV2 DPI awareness and supported OS identifiers.
  - JSON data embedded as Flutter assets for UI readiness.

**Section sources**
- [windows/CMakeLists.txt:1-109](file://windows/CMakeLists.txt#L1-L109)
- [windows/flutter/CMakeLists.txt:1-110](file://windows/flutter/CMakeLists.txt#L1-L110)
- [windows/runner/main.cpp:1-44](file://windows/runner/main.cpp#L1-L44)
- [windows/runner/win32_window.h:1-103](file://windows/runner/win32_window.h#L1-L103)
- [windows/runner/win32_window.cpp:1-289](file://windows/runner/win32_window.cpp#L1-L289)
- [windows/runner/flutter_window.h:1-34](file://windows/runner/flutter_window.h#L1-L34)
- [windows/runner/flutter_window.cpp:1-72](file://windows/runner/flutter_window.cpp#L1-L72)
- [windows/runner/utils.h:1-20](file://windows/runner/utils.h#L1-L20)
- [windows/runner/utils.cpp:1-66](file://windows/runner/utils.cpp#L1-L66)
- [windows/runner/runner.exe.manifest:1-15](file://windows/runner/runner.exe.manifest#L1-L15)
- [pubspec.yaml:1-27](file://pubspec.yaml#L1-L27)
- [assets/data/amani-ui-ready.json:1-800](file://assets/data/amani-ui-ready.json#L1-L800)

## Architecture Overview
The Windows desktop app boots through a native Win32 entry point that initializes the Flutter engine and hosts a Flutter view inside a DPI-aware Win32 window. The build system links the Flutter engine, manages assets, and installs runtime dependencies.

```mermaid
sequenceDiagram
participant OS as "Windows OS"
participant Main as "main.cpp"
participant Utils as "utils.cpp"
participant Win32 as "win32_window.cpp"
participant Flutter as "flutter_window.cpp"
participant Engine as "Flutter Engine"
OS->>Main : "Process start"
Main->>Utils : "CreateAndAttachConsole()"
Main->>Engine : "DartProject(data)"
Main->>Win32 : "Create(title, origin, size)"
Win32->>Win32 : "DPI scaling and theme update"
Win32-->>Main : "Window handle"
Main->>Flutter : "FlutterWindow(hosts project)"
Flutter->>Engine : "FlutterViewController(size, project)"
Engine-->>Flutter : "Engine and View ready"
Flutter->>Win32 : "SetChildContent(view window)"
Flutter->>Engine : "SetNextFrameCallback(show)"
Main->>OS : "Message loop (GetMessage/DispatchMessage)"
```

**Diagram sources**
- [windows/runner/main.cpp:1-44](file://windows/runner/main.cpp#L1-L44)
- [windows/runner/utils.cpp:1-66](file://windows/runner/utils.cpp#L1-L66)
- [windows/runner/win32_window.cpp:1-289](file://windows/runner/win32_window.cpp#L1-L289)
- [windows/runner/flutter_window.cpp:1-72](file://windows/runner/flutter_window.cpp#L1-L72)

## Detailed Component Analysis

### CMake Build Configuration
- Build modes and flags
  - Configures Debug, Profile, and Release modes; applies C++17, warning-as-errors, exception handling, and Unicode definitions.
- Flutter engine and wrapper libraries
  - Declares the Flutter engine DLL and ICU data file, exposes AOT library path, and builds cpp_client_wrapper libraries for plugin and app usage.
- Installation and packaging
  - Installs the executable, Flutter engine, ICU data, bundled plugins, native assets, and Flutter assets; installs AOT library for Profile/Release.

```mermaid
flowchart TD
Start(["Configure CMake"]) --> Modes["Define build types<br/>Debug/Profile/Release"]
Modes --> Flags["Apply standard settings<br/>C++17, warnings, Unicode"]
Flags --> FlutterLib["Link Flutter engine<br/>flutter_windows.dll"]
FlutterLib --> Wrappers["Build wrappers<br/>plugin + app"]
Wrappers --> Install["Install runtime assets<br/>engine, ICU, assets, AOT"]
Install --> End(["Ready for build"])
```

**Diagram sources**
- [windows/CMakeLists.txt:1-109](file://windows/CMakeLists.txt#L1-L109)
- [windows/flutter/CMakeLists.txt:1-110](file://windows/flutter/CMakeLists.txt#L1-L110)

**Section sources**
- [windows/CMakeLists.txt:1-109](file://windows/CMakeLists.txt#L1-L109)
- [windows/flutter/CMakeLists.txt:1-110](file://windows/flutter/CMakeLists.txt#L1-L110)

### Win32 Entry Point and Message Loop
- Console handling
  - Attempts to attach to the parent console; otherwise creates a console when a debugger is present.
- COM initialization
  - Initializes COM for apartment-threaded operation to support plugins/libraries.
- Dart project setup
  - Points the project to the data asset directory and forwards command-line arguments to the engine.
- Window creation and message loop
  - Creates a Flutter window with a fixed initial size and runs the standard Win32 message loop.

```mermaid
flowchart TD
A["wWinMain entry"] --> B["Attach/Create console"]
B --> C["CoInitializeEx"]
C --> D["DartProject('data')"]
D --> E["GetCommandLineArguments()"]
E --> F["FlutterWindow(title, origin, size)"]
F --> G["Show window on first frame"]
G --> H["MSG loop: GetMessage/TranslateMessage/DispatchMessage"]
H --> I["CoUninitialize"]
```

**Diagram sources**
- [windows/runner/main.cpp:1-44](file://windows/runner/main.cpp#L1-L44)
- [windows/runner/utils.cpp:1-66](file://windows/runner/utils.cpp#L1-L66)

**Section sources**
- [windows/runner/main.cpp:1-44](file://windows/runner/main.cpp#L1-L44)
- [windows/runner/utils.h:1-20](file://windows/runner/utils.h#L1-L20)
- [windows/runner/utils.cpp:1-66](file://windows/runner/utils.cpp#L1-L66)

### Win32 Window Base Class
- Responsibilities
  - DPI-aware window creation, scaling, and message routing.
  - Theme synchronization with Windows system theme via registry and DWM attributes.
  - Child content hosting and sizing.
- Key behaviors
  - WM_DPICHANGED and WM_SIZE handlers adjust window/client rectangles.
  - WM_DESTROY triggers cleanup and optional application exit.
  - WM_DWMCOLORIZATIONCOLORCHANGED updates theme dynamically.

```mermaid
classDiagram
class Win32Window {
+Create(title, origin, size) bool
+Show() bool
+SetChildContent(content) void
+GetHandle() HWND
+SetQuitOnClose(flag) void
+GetClientArea() RECT
-MessageHandler(hwnd, msg, wp, lp) LRESULT
-OnCreate() bool
-OnDestroy() void
-UpdateTheme(window) void
}
```

**Diagram sources**
- [windows/runner/win32_window.h:1-103](file://windows/runner/win32_window.h#L1-L103)
- [windows/runner/win32_window.cpp:1-289](file://windows/runner/win32_window.cpp#L1-L289)

**Section sources**
- [windows/runner/win32_window.h:1-103](file://windows/runner/win32_window.h#L1-L103)
- [windows/runner/win32_window.cpp:1-289](file://windows/runner/win32_window.cpp#L1-L289)

### Flutter Window Adapter
- Responsibilities
  - Creates a Flutter view controller sized to the client area and registers plugins.
  - Forwards window procedure messages to Flutter and handles system font reload on FONTCHANGE.
- Startup sequence
  - Calls Show() on the first frame callback and forces a redraw to ensure visibility.

```mermaid
sequenceDiagram
participant FW as "FlutterWindow"
participant WW as "Win32Window"
participant FC as "FlutterViewController"
participant FE as "Flutter Engine"
FW->>WW : "OnCreate()"
WW-->>FW : "Client area"
FW->>FC : "Construct with size and project"
FC-->>FW : "Engine and View ready"
FW->>FE : "RegisterPlugins(engine)"
FW->>WW : "SetChildContent(view window)"
FW->>FE : "SetNextFrameCallback(show)"
FW->>FE : "ForceRedraw()"
```

**Diagram sources**
- [windows/runner/flutter_window.h:1-34](file://windows/runner/flutter_window.h#L1-L34)
- [windows/runner/flutter_window.cpp:1-72](file://windows/runner/flutter_window.cpp#L1-L72)
- [windows/runner/win32_window.cpp:1-289](file://windows/runner/win32_window.cpp#L1-L289)

**Section sources**
- [windows/runner/flutter_window.h:1-34](file://windows/runner/flutter_window.h#L1-L34)
- [windows/runner/flutter_window.cpp:1-72](file://windows/runner/flutter_window.cpp#L1-L72)

### Windows File System Integration and Local Storage
- Asset embedding
  - The JSON file is included as a Flutter asset and loaded from the data directory set in the Dart project.
- Local storage
  - Uses shared_preferences for lightweight key-value persistence on Windows.
- Path resolution
  - The project points to the data directory for assets; application data and logs can be stored under the user’s roaming profile or application-specific folder.

```mermaid
flowchart TD
A["DartProject('data')"] --> B["Load assets from data dir"]
B --> C["amani-ui-ready.json"]
C --> D["UI and assessment model"]
E["shared_preferences"] --> F["Windows registry or file-based store"]
```

**Diagram sources**
- [windows/runner/main.cpp:20-25](file://windows/runner/main.cpp#L20-L25)
- [pubspec.yaml:23-27](file://pubspec.yaml#L23-L27)
- [assets/data/amani-ui-ready.json:1-800](file://assets/data/amani-ui-ready.json#L1-L800)

**Section sources**
- [windows/runner/main.cpp:20-25](file://windows/runner/main.cpp#L20-L25)
- [pubspec.yaml:14-16](file://pubspec.yaml#L14-L16)
- [assets/data/amani-ui-ready.json:1-800](file://assets/data/amani-ui-ready.json#L1-L800)

### Windows Theme Integration
- System theme detection
  - Reads the user’s preferred brightness from the Windows registry to determine light/dark mode.
- Window decorations
  - Applies immersive dark mode window attributes via DWM when requested by the system.

```mermaid
flowchart TD
A["UpdateTheme(window)"] --> B["Read registry key<br/>AppsUseLightTheme"]
B --> C{"Value == 0 ?"}
C --> |Yes| D["Enable dark mode decorations"]
C --> |No| E["Enable light mode decorations"]
```

**Diagram sources**
- [windows/runner/win32_window.cpp:275-288](file://windows/runner/win32_window.cpp#L275-L288)

**Section sources**
- [windows/runner/win32_window.cpp:275-288](file://windows/runner/win32_window.cpp#L275-L288)

### Desktop-Specific UI Adaptations
- DPI awareness
  - PerMonitorV2 DPI awareness is declared in the manifest; the window scales physical sizes based on monitor DPI.
- Multi-monitor support
  - Uses MonitorFromPoint and FlutterDesktopGetDpiForMonitor to compute DPI and scale window placement and size.
- Resizing and focus
  - WM_SIZE handler resizes child content to match client area; WM_ACTIVATE ensures focus transfer to child content.

```mermaid
flowchart TD
A["Create(title, origin, size)"] --> B["MonitorFromPoint(origin)"]
B --> C["FlutterDesktopGetDpiForMonitor(monitor)"]
C --> D["scale_factor = dpi/96"]
D --> E["Scale(origin, size) -> CreateWindow(...)"]
E --> F["UpdateTheme(window)"]
```

**Diagram sources**
- [windows/runner/win32_window.cpp:123-150](file://windows/runner/win32_window.cpp#L123-L150)
- [windows/runner/runner.exe.manifest:4-6](file://windows/runner/runner.exe.manifest#L4-L6)

**Section sources**
- [windows/runner/win32_window.cpp:123-150](file://windows/runner/win32_window.cpp#L123-L150)
- [windows/runner/runner.exe.manifest:4-6](file://windows/runner/runner.exe.manifest#L4-L6)

### Windows Deployment Considerations
- Installer creation
  - Use the installed runtime files (executable, engine, ICU data, assets, AOT) to package a Windows installer with your preferred toolchain.
- Distribution channels
  - Direct installation via the built executable and assets.
  - Microsoft Store distribution is possible with a packaged app submission; ensure all runtime dependencies are included per the install rules.
- Version compatibility
  - The manifest declares support for Windows 10 and Windows 11.

**Section sources**
- [windows/CMakeLists.txt:61-109](file://windows/CMakeLists.txt#L61-L109)
- [windows/runner/runner.exe.manifest:8-13](file://windows/runner/runner.exe.manifest#L8-L13)

### Windows Service Integration Possibilities
- Current state
  - The Windows runner is a GUI application entry point and does not implement a Windows service.
- Recommended approach
  - To integrate with Windows services, implement a separate Windows service project that communicates with the desktop app via named pipes, TCP sockets, or shared files. The service can perform background tasks (e.g., periodic assessments) and notify the desktop app of results.

[No sources needed since this section provides general guidance]

## Dependency Analysis
The Windows build links the Flutter engine and cpp_client_wrapper libraries into the runner target. The runner depends on the Win32 window base and Flutter window adapter, which in turn depend on the Flutter engine and plugin registrant.

```mermaid
graph LR
Runner["Runner Executable"] --> FlutterLib["flutter_windows.dll"]
Runner --> ICU["icudtl.dat"]
Runner --> Assets["Flutter Assets"]
Runner --> AOT["AOT Library (Profile/Release)"]
Runner --> WrapperApp["flutter_wrapper_app"]
Runner --> WrapperPlugin["flutter_wrapper_plugin"]
WrapperApp --> FlutterLib
WrapperPlugin --> FlutterLib
```

**Diagram sources**
- [windows/CMakeLists.txt:75-109](file://windows/CMakeLists.txt#L75-L109)
- [windows/flutter/CMakeLists.txt:35-84](file://windows/flutter/CMakeLists.txt#L35-L84)

**Section sources**
- [windows/CMakeLists.txt:75-109](file://windows/CMakeLists.txt#L75-L109)
- [windows/flutter/CMakeLists.txt:35-84](file://windows/flutter/CMakeLists.txt#L35-L84)

## Performance Considerations
- Build modes
  - Use Release or Profile builds for production to enable optimizations and AOT libraries.
- Rendering and UI
  - Keep UI updates minimal; rely on Flutter’s efficient rendering pipeline.
- Data access
  - Load JSON assets once at startup and cache parsed models in memory for fast UI updates.
- DPI handling
  - Avoid unnecessary layout recalculations by leveraging the DPI-aware window sizing and Flutter view controller’s size matching.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
- Console output not visible
  - Ensure the process is launched with a parent console or run under a debugger so the console can be attached or created.
- Incorrect DPI scaling
  - Verify PerMonitorV2 is enabled in the manifest and that the window receives WM_DPICHANGED messages.
- Theme not updating
  - Confirm the registry key for preferred brightness is readable and that DWM attributes are applied on theme change events.
- Assets not loading
  - Confirm the data directory path matches the Dart project configuration and that assets are installed into the expected location.

**Section sources**
- [windows/runner/main.cpp:10-14](file://windows/runner/main.cpp#L10-L14)
- [windows/runner/runner.exe.manifest:4-6](file://windows/runner/runner.exe.manifest#L4-L6)
- [windows/runner/win32_window.cpp:275-288](file://windows/runner/win32_window.cpp#L275-L288)
- [windows/runner/main.cpp:20-25](file://windows/runner/main.cpp#L20-L25)

## Conclusion
AMANI Security Coach’s Windows integration leverages a clean separation between the native Win32 entry point, a DPI-aware window base, and a Flutter view adapter. The CMake configuration ensures proper engine linking, asset installation, and runtime packaging. With DPI awareness, theme integration, and asset-driven UI, the app delivers a responsive desktop experience suitable for cybersecurity assessments.

## Appendices
- JSON data schema highlights
  - Dashboard metadata, domain counts, and settings for theme/language preferences.
  - Learning paths with steps containing desktop-specific platform environments and UI toggles.

**Section sources**
- [assets/data/amani-ui-ready.json:1-800](file://assets/data/amani-ui-ready.json#L1-L800)