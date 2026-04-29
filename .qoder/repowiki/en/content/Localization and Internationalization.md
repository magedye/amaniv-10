# Localization and Internationalization

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [pubspec.yaml](file://pubspec.yaml)
- [app_theme.dart](file://lib/theme/app_theme.dart)
- [app_settings.dart](file://lib/models/app_settings.dart)
- [app_controller.dart](file://lib/providers/app_controller.dart)
- [settings_screen.dart](file://lib/screens/settings_screen.dart)
- [shell_screen.dart](file://lib/screens/shell_screen.dart)
- [controls_list_screen.dart](file://lib/screens/controls_list_screen.dart)
- [home_screen.dart](file://lib/screens/home_screen.dart)
- [control.dart](file://lib/models/control.dart)
- [app_formatters.dart](file://lib/utils/app_formatters.dart)
- [app_data_service.dart](file://lib/services/app_data_service.dart)
</cite>

## Table of Contents
1. [Introduction](#introduction)
2. [Project Structure](#project-structure)
3. [Core Components](#core-components)
4. [Architecture Overview](#architecture-overview)
5. [Detailed Component Analysis](#detailed-component-analysis)
6. [Dependency Analysis](#dependency-analysis)
7. [Performance Considerations](#performance-considerations)
8. [Testing Strategies](#testing-strategies)
9. [Troubleshooting Guide](#troubleshooting-guide)
10. [Conclusion](#conclusion)

## Introduction
This document explains the localization and internationalization (i18n/l10n) implementation for AMANI Security Coach with a focus on Arabic right-to-left (RTL) support. It covers how the app integrates flutter_localizations, sets up Arabic as the default language, applies Directionality for RTL text rendering, and adapts UI elements for Arabic-speaking users. It also documents the Arabic localization of security controls, recommendations, and UI labels, along with bidirectional text handling, font fallbacks, and cultural considerations for cybersecurity terminology. Finally, it outlines testing strategies for validating RTL layouts and localization correctness.

## Project Structure
The app’s internationalization is centered around the application shell and theme configuration, with localized content embedded in model data and UI formatters. The key areas are:
- Application shell and locale configuration
- Theme-level font fallback for Arabic
- Model data supporting bilingual control metadata
- UI formatters for Arabic translations of categories and statuses
- Screens that render localized labels and content

```mermaid
graph TB
A["lib/main.dart<br/>App bootstrap, locale, Directionality"] --> B["lib/theme/app_theme.dart<br/>fontFallback for Arabic"]
A --> C["lib/screens/*<br/>Localized labels and content"]
D["lib/models/control.dart<br/>Arabic fields per control"] --> C
E["lib/utils/app_formatters.dart<br/>Arabic term translations"] --> C
F["lib/models/app_settings.dart<br/>Default language 'ar'"] --> A
G["lib/providers/app_controller.dart<br/>Data loading & storage"] --> D
H["lib/services/app_data_service.dart<br/>Loads amani-ui-ready.json"] --> G
```

**Diagram sources**
- [main.dart:28-59](file://lib/main.dart#L28-L59)
- [app_theme.dart:339-346](file://lib/theme/app_theme.dart#L339-L346)
- [control.dart:18-100](file://lib/models/control.dart#L18-L100)
- [app_formatters.dart:1-156](file://lib/utils/app_formatters.dart#L1-L156)
- [app_settings.dart:4-24](file://lib/models/app_settings.dart#L4-L24)
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)

**Section sources**
- [main.dart:10-59](file://lib/main.dart#L10-L59)
- [pubspec.yaml:12-13](file://pubspec.yaml#L12-L13)
- [app_theme.dart:339-346](file://lib/theme/app_theme.dart#L339-L346)
- [app_settings.dart:4-24](file://lib/models/app_settings.dart#L4-L24)

## Core Components
- Locale and Directionality: The app sets the default locale to Arabic and wraps the app tree with Directionality configured for RTL text rendering.
- flutter_localizations: The app registers GlobalMaterialLocalizations, GlobalWidgetsLocalizations, and GlobalCupertinoLocalizations delegates to enable built-in localization support.
- Font fallback: The theme defines a fontFallback list that includes Noto Sans Arabic to ensure proper rendering of Arabic glyphs.
- Model-level Arabic fields: Controls include dedicated Arabic fields for title, description, threats, audit steps, and fix steps, with a display resolution strategy that prefers Arabic content when available.
- UI formatters: A centralized formatter module translates domain names, priorities, statuses, levels, types, platforms, and effort/complexity descriptors into Arabic.
- Settings persistence: AppSettings defaults the language to Arabic and persists user preferences via shared preferences.

**Section sources**
- [main.dart:35-53](file://lib/main.dart#L35-L53)
- [pubspec.yaml:12-13](file://pubspec.yaml#L12-L13)
- [app_theme.dart:339-346](file://lib/theme/app_theme.dart#L339-L346)
- [control.dart:56-99](file://lib/models/control.dart#L56-L99)
- [app_formatters.dart:3-109](file://lib/utils/app_formatters.dart#L3-L109)
- [app_settings.dart:4-24](file://lib/models/app_settings.dart#L4-L24)

## Architecture Overview
The internationalization architecture combines framework-level localization with app-level data and UI adaptations.

```mermaid
sequenceDiagram
participant App as "AmaniSecurityCoachApp"
participant Intl as "flutter_localizations"
participant Theme as "amaniDarkTheme"
participant Data as "AppData (JSON)"
participant Model as "Control"
participant UI as "Screens"
App->>Intl : Configure delegates and locale
App->>Theme : Apply theme with fontFallback
App->>Data : Load amani-ui-ready.json
Data-->>Model : Parse controls with Arabic fields
UI->>Model : Resolve displayTitle/displayDescription/etc.
UI->>Intl : Localize built-in UI (when applicable)
UI->>Theme : Render with Directionality(RTL)
```

**Diagram sources**
- [main.dart:35-53](file://lib/main.dart#L35-L53)
- [app_theme.dart:234-346](file://lib/theme/app_theme.dart#L234-L346)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [control.dart:92-99](file://lib/models/control.dart#L92-L99)

## Detailed Component Analysis

### Locale and Directionality Setup
- Default locale is Arabic across the app shell.
- Supported locales include Arabic and English.
- Directionality is applied globally to ensure all descendant widgets render text RTL.
- Built-in localization delegates are registered to support standard Flutter UI labels and date/time formatting.

```mermaid
flowchart TD
Start(["App start"]) --> SetLocale["Set locale to Arabic"]
SetLocale --> RegisterDelegates["Register Material/Widgets/Cupertino delegates"]
RegisterDelegates --> ApplyDirectionality["Wrap app with Directionality(RTL)"]
ApplyDirectionality --> RenderUI["Render screens with RTL text"]
```

**Diagram sources**
- [main.dart:35-53](file://lib/main.dart#L35-L53)

**Section sources**
- [main.dart:35-53](file://lib/main.dart#L35-L53)
- [pubspec.yaml:12-13](file://pubspec.yaml#L12-L13)

### Theme-Level Font Fallback for Arabic
- The dark theme defines a fontFallback list that includes Noto Sans Arabic alongside system fonts.
- This ensures Arabic glyphs render correctly even when the default system font lacks Arabic coverage.

```mermaid
classDiagram
class ThemeData {
+fontFamilyFallback
}
class amaniDarkTheme {
+fontFamilyFallback
}
amaniDarkTheme --> ThemeData : "returns"
```

**Diagram sources**
- [app_theme.dart:339-346](file://lib/theme/app_theme.dart#L339-L346)

**Section sources**
- [app_theme.dart:339-346](file://lib/theme/app_theme.dart#L339-L346)

### Model-Level Arabic Fields and Display Resolution
- Controls include separate fields for Arabic titles, descriptions, threats, audit steps, and fix steps.
- Display resolution logic prefers Arabic content when present; otherwise falls back to English fields.
- This enables culturally appropriate content while maintaining backward compatibility.

```mermaid
flowchart TD
A["Control fields"] --> B{"Has Arabic content?"}
B -- Yes --> C["Use Arabic field for display"]
B -- No --> D["Use English field for display"]
C --> E["Render in UI"]
D --> E
```

**Diagram sources**
- [control.dart:56-99](file://lib/models/control.dart#L56-L99)

**Section sources**
- [control.dart:56-99](file://lib/models/control.dart#L56-L99)

### UI Formatters for Arabic Cybersecurity Terminology
- A centralized formatter module translates:
  - Domains (identity, devices, apps, communication, network, data, human, physical, incident_response)
  - Priorities (critical, high, medium, low)
  - Statuses (compliant, partial, non-compliant, not_assessed)
  - Effort and Complexity (low, medium, high)
  - Levels (technical, behavioral, strategic; plus variants)
  - Control Types (preventive, detective, corrective, governance, technical, behavioral, process)
  - Platforms (all, mobile, desktop, web, cloud, network, physical)
- These mappings ensure consistent, locally meaningful labels across the UI.

```mermaid
classDiagram
class AppFormatters {
+arabicDomain(value)
+arabicPriority(value)
+arabicStatus(value)
+arabicEffort(value)
+arabicComplexity(value)
+arabicLevel(value)
+arabicControlType(value)
+arabicPlatform(value)
}
```

**Diagram sources**
- [app_formatters.dart:3-109](file://lib/utils/app_formatters.dart#L3-L109)

**Section sources**
- [app_formatters.dart:3-109](file://lib/utils/app_formatters.dart#L3-L109)

### Settings and Language Persistence
- AppSettings defaults the language to Arabic and persists user preferences.
- The Settings screen currently displays “Arabic” as the selected language, reflecting the default configuration.

```mermaid
sequenceDiagram
participant User as "User"
participant Settings as "SettingsScreen"
participant Controller as "AppController"
participant Storage as "LocalStorageService"
User->>Settings : Open Settings
Settings->>Controller : Read current settings (language='ar')
Settings-->>User : Show language as Arabic
User->>Controller : Update settings (if changed)
Controller->>Storage : Save settings
```

**Diagram sources**
- [settings_screen.dart:23-80](file://lib/screens/settings_screen.dart#L23-L80)
- [app_settings.dart:4-24](file://lib/models/app_settings.dart#L4-L24)
- [app_controller.dart:223-228](file://lib/providers/app_controller.dart#L223-L228)

**Section sources**
- [settings_screen.dart:23-80](file://lib/screens/settings_screen.dart#L23-L80)
- [app_settings.dart:4-24](file://lib/models/app_settings.dart#L4-L24)
- [app_controller.dart:223-228](file://lib/providers/app_controller.dart#L223-L228)

### Screens and RTL Content Rendering
- ShellScreen: Bottom navigation labels are localized (Home, Controls, Recommendations, Dashboard, Settings).
- ControlsListScreen: Filter labels and dropdown items are localized using the formatter module.
- HomeScreen: Section headers, summaries, and domain labels are localized; progress meters and gauges reflect Arabic content.

```mermaid
graph TB
S["ShellScreen<br/>Navigation labels"] --> R["RTL rendering"]
L["ControlsListScreen<br/>Filters & items"] --> R
H["HomeScreen<br/>Headers & rows"] --> R
R --> D["Directionality(RTL) wrapper"]
```

**Diagram sources**
- [shell_screen.dart:54-81](file://lib/screens/shell_screen.dart#L54-L81)
- [controls_list_screen.dart:75-120](file://lib/screens/controls_list_screen.dart#L75-L120)
- [home_screen.dart:84-116](file://lib/screens/home_screen.dart#L84-L116)

**Section sources**
- [shell_screen.dart:54-81](file://lib/screens/shell_screen.dart#L54-L81)
- [controls_list_screen.dart:75-120](file://lib/screens/controls_list_screen.dart#L75-L120)
- [home_screen.dart:84-116](file://lib/screens/home_screen.dart#L84-L116)

### Data Loading and Cultural Adaptation
- AppDataService loads the UI-ready dataset and caches it.
- Controls embedded in the dataset include Arabic fields; the app resolves display content using the model’s Arabic-aware getters.
- This ensures that localized content is available offline and aligns with the app’s RTL presentation.

```mermaid
sequenceDiagram
participant Controller as "AppController"
participant Loader as "AppDataService"
participant Data as "amani-ui-ready.json"
participant Model as "Control"
Controller->>Loader : loadAppData()
Loader->>Data : Read and parse JSON
Data-->>Loader : AppData with controls
Loader-->>Controller : Controls with Arabic fields
Controller->>Model : Resolve displayTitle/description/etc.
```

**Diagram sources**
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [control.dart:92-99](file://lib/models/control.dart#L92-L99)

**Section sources**
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [control.dart:92-99](file://lib/models/control.dart#L92-L99)

## Dependency Analysis
- flutter_localizations SDK dependency is declared in pubspec.yaml.
- The app registers three localization delegates to support Material, Widgets, and Cupertino localizations.
- Directionality(RTL) is applied at the app root to propagate right-to-left text direction to all descendants.

```mermaid
graph LR
P["pubspec.yaml<br/>flutter_localizations"] --> M["MaterialLocalizations"]
P --> W["WidgetsLocalizations"]
P --> C["CupertinoLocalizations"]
M --> A["AmaniSecurityCoachApp"]
W --> A
C --> A
A --> D["Directionality(RTL)"]
```

**Diagram sources**
- [pubspec.yaml:12-13](file://pubspec.yaml#L12-L13)
- [main.dart:40-44](file://lib/main.dart#L40-L44)
- [main.dart:49-52](file://lib/main.dart#L49-L52)

**Section sources**
- [pubspec.yaml:12-13](file://pubspec.yaml#L12-L13)
- [main.dart:40-52](file://lib/main.dart#L40-L52)

## Performance Considerations
- Font fallback list is defined once in the theme; avoid redundant re-declarations in widgets.
- Prefer precomputed localized strings for frequently rendered UI elements to minimize repeated formatting work.
- Keep localization maps small and immutable to reduce memory overhead.
- Cache resolved display content from Control models to avoid repeated conditional checks during rebuilds.

## Testing Strategies
- Manual RTL layout verification:
  - Confirm navigation bar labels, filter chips, and list items render correctly in RTL.
  - Verify alignment of icons and text remains correct across orientations.
- Automated widget tests:
  - Add tests to assert that Arabic strings appear in UI labels and that Directionality is applied.
  - Validate that Control getters resolve to Arabic content when available.
- Snapshot testing:
  - Capture screenshots of key screens (Home, Controls, Settings) in RTL mode to detect regressions.
- Accessibility testing:
  - Ensure semantics and screen reader announcements are accurate for RTL layouts.
- Data-driven validation:
  - Iterate through a subset of controls and confirm that Arabic fields are used when present and English fallback occurs otherwise.

## Troubleshooting Guide
- Arabic text appears as boxes or garbled glyphs:
  - Verify that Noto Sans Arabic is included in the fontFallback list and that the device supports the font.
- Mixed-direction text issues:
  - Ensure Directionality(RTL) wraps the entire app subtree and that no widget overrides textDirection unexpectedly.
- English labels still visible:
  - Confirm that Control getters prefer Arabic fields and that the dataset contains populated Arabic fields.
- Settings language not changing:
  - Verify that AppSettings updates are persisted and that the app reloads with the new locale if language switching is implemented elsewhere.

**Section sources**
- [app_theme.dart:339-346](file://lib/theme/app_theme.dart#L339-L346)
- [main.dart:49-52](file://lib/main.dart#L49-L52)
- [control.dart:92-99](file://lib/models/control.dart#L92-L99)
- [app_settings.dart:4-24](file://lib/models/app_settings.dart#L4-L24)

## Conclusion
AMANI Security Coach implements robust Arabic RTL localization by combining framework-level flutter_localizations with app-level data and UI adaptations. The solution leverages Directionality(RTL), a fontFallback list for Arabic glyphs, model-level Arabic fields, and a centralized formatter for cybersecurity terminology. While the current Settings screen indicates Arabic as the selected language, the underlying infrastructure supports seamless localization and RTL rendering. Extending language switching and adding comprehensive RTL validation tests will further strengthen the internationalization story.