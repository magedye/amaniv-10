# Control Model API

<cite>
**Referenced Files in This Document**
- [control.dart](file://lib/models/control.dart)
- [app_controller.dart](file://lib/providers/app_controller.dart)
- [control_editor_screen.dart](file://lib/screens/control_editor_screen.dart)
- [status_selector.dart](file://lib/widgets/status_selector.dart)
- [control_card.dart](file://lib/widgets/control_card.dart)
- [main.dart](file://lib/main.dart)
- [home_screen.dart](file://lib/screens/home_screen.dart)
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

## Introduction
This document provides comprehensive API documentation for the Control model class that represents individual security controls in the Amani Security Coach system. The Control model encapsulates security control metadata, multilingual content, assessment status, and UI presentation logic. It serves as the central data structure for the entire application, integrating with the state management system to support real-time updates, filtering, scoring, and user assessments.

The Control model is designed with immutability principles, providing a copyWith method for functional updates while maintaining thread safety and predictable state transitions. It includes robust serialization/deserialization capabilities for importing/exporting control data, and sophisticated computed properties that handle local overrides for user-assigned statuses and exclusions.

## Project Structure
The Control model resides in the models layer alongside other domain entities. It integrates deeply with the provider-based state management system through the AppController, which orchestrates data loading, user interactions, and persistent storage.

```mermaid
graph TB
subgraph "Models Layer"
ControlModel["Control Model<br/>lib/models/control.dart"]
AppSettings["AppSettings Model<br/>lib/models/app_settings.dart"]
end
subgraph "State Management"
AppController["AppController<br/>lib/providers/app_controller.dart"]
end
subgraph "UI Layer"
ControlCard["ControlCard Widget<br/>lib/widgets/control_card.dart"]
ControlEditor["ControlEditorScreen<br/>lib/screens/control_editor_screen.dart"]
StatusSelector["StatusSelector Widget<br/>lib/widgets/status_selector.dart"]
end
ControlModel --> AppController
AppController --> ControlCard
AppController --> ControlEditor
AppController --> StatusSelector
```

**Diagram sources**
- [control.dart:18-261](file://lib/models/control.dart#L18-L261)
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [control_card.dart:11-212](file://lib/widgets/control_card.dart#L11-L212)
- [control_editor_screen.dart:10-412](file://lib/screens/control_editor_screen.dart#L10-L412)

**Section sources**
- [control.dart:18-261](file://lib/models/control.dart#L18-L261)
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)

## Core Components

### Control Model Properties
The Control model defines comprehensive properties for security control representation:

**Identity and Classification Properties:**
- `id`: Unique identifier string for each control
- `domain`: Security domain classification (e.g., 'apps', 'network', 'data')
- `controlType`: Control category ('technical', 'behavioral', 'process')
- `controlLevel`: Implementation level ('technical', 'behavioral', 'strategic')
- `priority`: Risk priority level ('critical', 'high', 'medium', 'low')

**Assessment and Status Properties:**
- `userStatus`: Initial assessment status from data source
- `effectiveStatus`: Computed status considering local overrides
- `effectiveExcluded`: Combined exclusion status (global + local)
- `excluded`: Global exclusion flag from data source
- `localStatus`: User-assigned status override
- `localExcluded`: User-assigned exclusion override

**Content and Metadata Properties:**
- `title`: English title for the control
- `titleAr`: Arabic title for localization
- `description`: English description
- `descriptionAr`: Arabic description
- `tags`: List of categorization tags
- `family`: Control grouping family identifier
- `parent`: Parent control identifier for hierarchical relationships

**Technical and Risk Properties:**
- `effort`: Implementation effort level
- `complexity`: Implementation complexity level
- `riskScore`: Numerical risk assessment score
- `recommendationScore`: AI recommendation confidence score
- `quickWin`: Boolean indicating quick implementation possibility

**Multilingual Content Collections:**
- `threats`: English threat descriptions
- `threatsAr`: Arabic threat descriptions
- `auditSteps`: English audit procedure steps
- `auditStepsAr`: Arabic audit procedure steps
- `fixSteps`: English remediation steps
- `fixStepsAr`: Arabic remediation steps

**UI and Presentation Properties:**
- `platformEnvironment`: Supported platform environments
- `uxLabel`: User experience categorization
- `ui`: ControlUi object containing expand/collapse state
- `isExpanded`: Current UI expansion state
- `duplicateCandidate`: Duplicate detection flag
- `duplicateGroup`: Group identifier for duplicates
- `isGrouped`: Group membership indicator

**Section sources**
- [control.dart:18-90](file://lib/models/control.dart#L18-L90)

### Computed Properties
The Control model provides several computed properties for dynamic content selection and status resolution:

**Display Properties:**
- `displayTitle`: Returns Arabic title if available, otherwise English title
- `displayDescription`: Returns Arabic description if available, otherwise English description
- `displayThreats`: Returns Arabic threats if available, otherwise English threats
- `displayAuditSteps`: Returns Arabic audit steps if available, otherwise English audit steps
- `displayFixSteps`: Returns Arabic fix steps if available, otherwise English fix steps

**Effective Status Resolution:**
- `effectiveStatus`: Normalizes assessment status, converting empty/not_assessed to non-compliant
- `effectiveExcluded`: Logical OR of global and local exclusion flags

**Section sources**
- [control.dart:92-105](file://lib/models/control.dart#L92-L105)

## Architecture Overview

The Control model operates within a reactive architecture that separates concerns between data persistence, state management, and UI presentation:

```mermaid
sequenceDiagram
participant UI as "UI Components"
participant Controller as "AppController"
participant Storage as "LocalStorageService"
participant Engine as "ScoringEngine"
UI->>Controller : User updates status
Controller->>Controller : copyWith(localStatus : newStatus)
Controller->>Storage : saveStatuses(map)
Controller->>Controller : _rebuildDerived()
Controller->>Engine : calculateSecurityScore(controls)
Engine-->>Controller : Updated security score
Controller-->>UI : notifyListeners()
UI->>UI : Rebuild affected widgets
Note over Controller,Storage : Immutable updates ensure thread safety
Note over Controller,Engine : Derived state recomputation on changes
```

**Diagram sources**
- [app_controller.dart:196-221](file://lib/providers/app_controller.dart#L196-L221)
- [app_controller.dart:423-468](file://lib/providers/app_controller.dart#L423-L468)

The architecture ensures that all state mutations are performed immutably through the copyWith method, preventing concurrent modification issues and enabling predictable UI updates through the Provider pattern.

**Section sources**
- [app_controller.dart:196-221](file://lib/providers/app_controller.dart#L196-L221)
- [app_controller.dart:423-468](file://lib/providers/app_controller.dart#L423-L468)

## Detailed Component Analysis

### Control Model Class Structure

```mermaid
classDiagram
class Control {
+String id
+String title
+String titleAr
+String description
+String descriptionAr
+String domain
+String platformEnvironment
+String controlType
+String controlLevel
+String priority
+String effort
+String complexity
+int riskScore
+String userStatus
+bool quickWin
+String[] tags
+String[] threats
+String[] threatsAr
+String[] auditSteps
+String[] auditStepsAr
+String[] fixSteps
+String[] fixStepsAr
+String family
+String? parent
+bool duplicateCandidate
+String? duplicateGroup
+bool isGrouped
+double? recommendationScore
+String uxLabel
+bool excluded
+ControlUi ui
+String? localStatus
+bool localExcluded
+bool isExpanded
+String displayTitle
+String displayDescription
+String[] displayThreats
+String[] displayAuditSteps
+String[] displayFixSteps
+String effectiveStatus
+bool effectiveExcluded
+Control copyWith(...)
+Map~String,dynamic~ toJson()
+Control fromJson(Map~String,dynamic~ json)
}
class ControlUi {
+String[] collapsed
+String[] expanded
+ControlUi fromJson(Map~String,dynamic~ json)
}
Control --> ControlUi : "contains"
```

**Diagram sources**
- [control.dart:18-90](file://lib/models/control.dart#L18-L90)
- [control.dart:1-16](file://lib/models/control.dart#L1-L16)

### Serialization and Deserialization Methods

The Control model implements comprehensive JSON serialization through dedicated helper functions:

**Deserialization (fromJson):**
- Handles type conversion for all primitive types
- Provides fallback values for missing or invalid data
- Processes nested ControlUi objects
- Manages nullable fields with appropriate defaults

**Serialization (toJson):**
- Exports current effective status instead of raw userStatus
- Includes UI state for expand/collapse functionality
- Maintains backward compatibility with data sources

**Section sources**
- [control.dart:107-145](file://lib/models/control.dart#L107-L145)
- [control.dart:221-260](file://lib/models/control.dart#L221-L260)

### CopyWith Method Implementation

The copyWith method enables immutable updates across all model properties:

```mermaid
flowchart TD
Start([Copy Request]) --> Validate["Validate Input Parameters"]
Validate --> HasChanges{"Any Changes?"}
HasChanges --> |No| ReturnOriginal["Return Original Instance"]
HasChanges --> |Yes| CreateNew["Create New Control Instance"]
CreateNew --> UpdateProperties["Update Modified Properties"]
UpdateProperties --> PreserveDefaults["Preserve Defaults for Unchanged"]
PreserveDefaults --> ReturnNew["Return Updated Instance"]
ReturnOriginal --> End([Complete])
ReturnNew --> End
```

**Diagram sources**
- [control.dart:147-219](file://lib/models/control.dart#L147-L219)

**Section sources**
- [control.dart:147-219](file://lib/models/control.dart#L147-L219)

### Effective Status Computation

The effective status computation follows a precedence rule for status resolution:

```mermaid
flowchart TD
Start([Status Computation]) --> CheckLocal{"Local Status<br/>Provided?"}
CheckLocal --> |Yes| UseLocal["Use Local Status"]
CheckLocal --> |No| UseGlobal["Use Global User Status"]
UseLocal --> NormalizeLocal["Normalize Status"]
UseGlobal --> NormalizeGlobal["Normalize Status"]
NormalizeLocal --> CheckEmpty{"Status Empty?"}
CheckEmpty --> |Yes| SetDefault["Set to Non-Compliant"]
CheckEmpty --> |No| ReturnLocal["Return Local Status"]
NormalizeGlobal --> CheckGlobalEmpty{"Status Empty?"}
CheckGlobalEmpty --> |Yes| SetGlobalDefault["Set to Non-Compliant"]
CheckGlobalEmpty --> |No| ReturnGlobal["Return Global Status"]
SetDefault --> ReturnComputed["Return Computed Status"]
SetGlobalDefault --> ReturnComputed
ReturnLocal --> ReturnComputed
ReturnGlobal --> ReturnComputed
```

**Diagram sources**
- [control.dart:100-104](file://lib/models/control.dart#L100-L104)
- [control.dart:293-297](file://lib/models/control.dart#L293-L297)

**Section sources**
- [control.dart:100-104](file://lib/models/control.dart#L100-L104)
- [control.dart:293-297](file://lib/models/control.dart#L293-L297)

### Integration with AppController State Management

The Control model integrates seamlessly with the AppController through several key mechanisms:

**Data Loading and Merging:**
- Loads base control data from AppDataService
- Applies user-assigned statuses from LocalStorageService
- Merges control overrides with base data
- Handles duplicate control entries

**Real-time Updates:**
- Status changes trigger immutable updates via copyWith
- Local storage synchronization for persistence
- Derived state recomputation (filters, scores, recommendations)
- UI notifications for reactive updates

**Section sources**
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_controller.dart:196-221](file://lib/providers/app_controller.dart#L196-L221)

## Dependency Analysis

The Control model maintains loose coupling with other system components while providing essential interfaces for state management:

```mermaid
graph LR
subgraph "External Dependencies"
Provider["Provider Package"]
Flutter["Flutter Framework"]
Json["JSON Serialization"]
end
subgraph "Internal Dependencies"
AppController["AppController"]
LocalStorage["LocalStorageService"]
ScoringEngine["ScoringEngine"]
RecommendationEngine["RecommendationEngine"]
end
Control["Control Model"] --> AppController
AppController --> LocalStorage
AppController --> ScoringEngine
AppController --> RecommendationEngine
Control --> Json
Control --> Provider
Control --> Flutter
```

**Diagram sources**
- [control.dart:1-306](file://lib/models/control.dart#L1-L306)
- [app_controller.dart:1-481](file://lib/providers/app_controller.dart#L1-L481)

The dependency graph shows that the Control model primarily depends on the AppController for state management operations and on Flutter's Provider package for reactive updates. This design enables clean separation of concerns and facilitates testing and maintenance.

**Section sources**
- [control.dart:1-306](file://lib/models/control.dart#L1-L306)
- [app_controller.dart:1-481](file://lib/providers/app_controller.dart#L1-L481)

## Performance Considerations

The Control model implementation incorporates several performance optimizations:

**Immutability Benefits:**
- Thread-safe state mutations prevent race conditions
- Efficient change detection through object identity
- Reduced memory allocation through copyWith pattern

**Lazy Evaluation:**
- Computed properties calculated only when accessed
- Display properties defer to Arabic content when available
- Effective status normalization cached in memory

**Memory Efficiency:**
- Lists processed lazily with growable=false
- Null-aware operations minimize unnecessary allocations
- String trimming reduces memory footprint

**Section sources**
- [control.dart:299-305](file://lib/models/control.dart#L299-L305)
- [control.dart:263-297](file://lib/models/control.dart#L263-L297)

## Troubleshooting Guide

Common issues and their solutions when working with the Control model:

**Serialization Issues:**
- Empty or null values are handled gracefully with fallback defaults
- Type conversion errors are caught and normalized
- Missing keys are safely ignored during deserialization

**State Synchronization Problems:**
- Ensure copyWith is used for all state updates
- Verify local storage persistence after status changes
- Check effective status computation precedence rules

**UI Rendering Issues:**
- Display properties automatically fall back to English content
- Effective status normalization prevents empty status states
- Local overrides take precedence over global settings

**Section sources**
- [control.dart:107-145](file://lib/models/control.dart#L107-L145)
- [control.dart:221-260](file://lib/models/control.dart#L221-L260)
- [app_controller.dart:196-221](file://lib/providers/app_controller.dart#L196-L221)

## Conclusion

The Control model serves as the cornerstone of the Amani Security Coach system, providing a robust foundation for security control management. Its comprehensive property set, immutable update patterns, and sophisticated computed properties enable efficient state management and responsive UI updates.

The model's integration with the AppController demonstrates best practices for reactive state management, while its serialization capabilities ensure data portability and persistence. The computed properties for effective status resolution and multilingual content selection showcase thoughtful design decisions that enhance user experience.

Future enhancements could include validation decorators for property constraints, additional computed metrics for advanced analytics, and enhanced debugging capabilities for development workflows. The current implementation provides a solid foundation for these potential extensions while maintaining simplicity and performance.