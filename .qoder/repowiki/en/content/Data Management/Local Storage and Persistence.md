# Local Storage and Persistence

<cite>
**Referenced Files in This Document**
- [local_storage_service.dart](file://lib/services/local_storage_service.dart)
- [app_controller.dart](file://lib/providers/app_controller.dart)
- [main.dart](file://lib/main.dart)
- [local_storage_service.dart (delivery 1)](file://delivery/amani-security-coach-20260429-004740/lib/services/local_storage_service.dart)
- [local_storage_service.dart (delivery 2)](file://delivery/amani-security-coach-manus-clean-20260429-203453/lib/services/local_storage_service.dart)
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
This document describes the local storage and persistence subsystem used by AMANI Security Coach. It focuses on the LocalStorageService implementation for user data persistence via SharedPreferences, including data serialization and deserialization patterns. It also documents integration with AppController for state synchronization, user preference management, and the data model mapping between in-memory objects and stored data. Additional topics include data migration strategies, version compatibility handling, error recovery mechanisms, CRUD operation examples, validation, performance considerations, security, and backup/restore procedures.

## Project Structure
The persistence layer centers around a single service class responsible for reading and writing user data to SharedPreferences. The service integrates with the application controller to keep in-memory state synchronized with persistent storage. The main application entry point initializes the app and orchestrates lifecycle events that trigger persistence operations.

```mermaid
graph TB
subgraph "App Layer"
MC["main.dart"]
AC["AppController"]
end
subgraph "Persistence Layer"
LSS["LocalStorageService"]
SP["SharedPreferences"]
end
subgraph "Models"
AS["AppSettings"]
CTRL["Control"]
end
MC --> AC
AC --> LSS
LSS --> SP
LSS --> AS
LSS --> CTRL
```

**Diagram sources**
- [main.dart](file://lib/main.dart)
- [app_controller.dart](file://lib/providers/app_controller.dart)
- [local_storage_service.dart](file://lib/services/local_storage_service.dart)

**Section sources**
- [main.dart](file://lib/main.dart)
- [app_controller.dart](file://lib/providers/app_controller.dart)
- [local_storage_service.dart](file://lib/services/local_storage_service.dart)

## Core Components
- LocalStorageService: Singleton service managing read/write operations for user statuses, exclusions, application settings, and control overrides. Uses JSON encoding/decoding for serialization and SharedPreferences for storage.
- AppController: Orchestrates application state and triggers persistence operations during lifecycle events.
- Models: AppSettings and Control define the data contract for settings and control overrides.

Key responsibilities:
- Load and save user assessment statuses (Map<String, String>)
- Load and save excluded items (Map<String, bool>)
- Load and save application settings (AppSettings)
- Load and save control overrides (List<Control>)
- Reset assessment data (remove statuses and exclusions)
- Serialize/deserialize data using JSON

**Section sources**
- [local_storage_service.dart](file://lib/services/local_storage_service.dart)
- [app_controller.dart](file://lib/providers/app_controller.dart)

## Architecture Overview
The persistence architecture follows a layered pattern:
- UI and state management components update in-memory state.
- AppController coordinates state transitions and invokes persistence operations.
- LocalStorageService encapsulates SharedPreferences access and JSON serialization.
- Models provide typed data structures for settings and control overrides.

```mermaid
sequenceDiagram
participant UI as "UI Components"
participant AC as "AppController"
participant LSS as "LocalStorageService"
participant SP as "SharedPreferences"
UI->>AC : "User action updates state"
AC->>AC : "Update in-memory state"
AC->>LSS : "Persist state (saveStatuses/saveExcluded/saveSettings/saveControlOverrides)"
LSS->>SP : "Write JSON-encoded values"
SP-->>LSS : "Acknowledge write"
LSS-->>AC : "Success"
AC-->>UI : "State synchronized"
```

**Diagram sources**
- [app_controller.dart](file://lib/providers/app_controller.dart)
- [local_storage_service.dart](file://lib/services/local_storage_service.dart)

## Detailed Component Analysis

### LocalStorageService
Responsibilities:
- Manage four data categories: user statuses, exclusions, settings, and control overrides.
- Provide asynchronous load/save APIs for each category.
- Implement robust deserialization with type checks and safe defaults.
- Support assessment reset by removing relevant keys.

Serialization and deserialization patterns:
- Statuses: Map<String, String> persisted as JSON object.
- Exclusions: Map<String, bool> persisted as JSON object; values normalized to booleans during load.
- Settings: AppSettings serialized via toJson()/fromJson().
- Control overrides: List<Control> serialized via Control.toJson() mapping.

Error handling:
- Returns empty/default values when keys are missing or JSON is malformed.
- Validates decoded types before casting to prevent runtime exceptions.

```mermaid
classDiagram
class LocalStorageService {
+loadStatuses() Map<String,String>
+loadExcluded() Map<String,bool>
+loadSettings() AppSettings?
+loadControlOverrides() List<Control>
+saveStatuses(Map<String,String>) void
+saveExcluded(Map<String,bool>) void
+saveSettings(AppSettings) void
+saveControlOverrides(List<Control>) void
+resetAssessment() void
}
class AppSettings {
+toJson() Map
+fromJson(Map) AppSettings
}
class Control {
+toJson() Map
+fromJson(Map) Control
}
LocalStorageService --> AppSettings : "serializes/deserializes"
LocalStorageService --> Control : "serializes/deserializes"
```

**Diagram sources**
- [local_storage_service.dart](file://lib/services/local_storage_service.dart)

**Section sources**
- [local_storage_service.dart](file://lib/services/local_storage_service.dart)

### AppController Integration
AppController coordinates state synchronization with LocalStorageService:
- On state changes, persist updated data immediately or batch writes to reduce I/O overhead.
- On app initialization, load persisted data to restore user session.
- Trigger assessment reset when requested by the user interface.

Operational flow:
- Subscribe to state change notifications.
- Call appropriate save methods on LocalStorageService.
- On startup, call load methods and apply restored state to memory.

```mermaid
sequenceDiagram
participant AC as "AppController"
participant LSS as "LocalStorageService"
participant SP as "SharedPreferences"
AC->>LSS : "loadStatuses()"
LSS->>SP : "getString('amani_user_statuses')"
SP-->>LSS : "JSON string or null"
LSS-->>AC : "Map<String,String>"
AC->>LSS : "saveSettings(AppSettings)"
LSS->>SP : "setString('amani_settings', JSON)"
SP-->>LSS : "ack"
LSS-->>AC : "done"
```

**Diagram sources**
- [app_controller.dart](file://lib/providers/app_controller.dart)
- [local_storage_service.dart](file://lib/services/local_storage_service.dart)

**Section sources**
- [app_controller.dart](file://lib/providers/app_controller.dart)
- [local_storage_service.dart](file://lib/services/local_storage_service.dart)

### Data Model Mapping
- User statuses: Stored as a JSON object mapping identifiers to status strings. During load, values are coerced to strings to ensure compatibility.
- Exclusions: Stored as a JSON object mapping identifiers to boolean flags. During load, values are normalized to boolean semantics.
- Settings: Stored as a JSON object representing AppSettings. Deserialization uses a factory constructor from Map.
- Control overrides: Stored as a JSON array of objects representing Control instances. Each element is deserialized individually.

Validation and safety:
- Type checks guard against malformed JSON or unexpected structures.
- Safe defaults (empty maps/lists/null) are returned when data is missing or invalid.

**Section sources**
- [local_storage_service.dart](file://lib/services/local_storage_service.dart)

### CRUD Operations Examples
- Create/Update statuses: Persist a Map<String, String> via saveStatuses.
- Create/Update exclusions: Persist a Map<String, bool> via saveExcluded.
- Create/Update settings: Persist AppSettings via saveSettings.
- Create/Update control overrides: Persist List<Control> via saveControlOverrides.
- Delete/reset assessment: Remove stored statuses and exclusions via resetAssessment.

Note: The service does not expose explicit delete-by-key methods for individual entries; use bulk operations to update collections.

**Section sources**
- [local_storage_service.dart](file://lib/services/local_storage_service.dart)

### Data Migration and Version Compatibility
Recommended approach:
- Introduce a version field in the serialized settings/AppSettings.
- On load, compare current version with stored version.
- Apply migration steps for each version delta (e.g., rename keys, transform types).
- After successful migration, update the stored version to current.

Fallback strategy:
- If version is missing or unrecognized, initialize defaults and migrate forward.
- Preserve backward compatibility by supporting older structures during deserialization.

[No sources needed since this section provides general guidance]

### Error Recovery Mechanisms
- Graceful degradation: On JSON parse failures or type mismatches, return safe defaults (empty maps/lists/null).
- Idempotent operations: Save operations do not fail hard; callers should log and retry if needed.
- Assessment reset: Use resetAssessment to remove corrupted or inconsistent data.

**Section sources**
- [local_storage_service.dart](file://lib/services/local_storage_service.dart)

### Performance Considerations
- Batch writes: Group multiple saves into fewer SharedPreferences commits to reduce I/O overhead.
- Lazy loading: Load settings/statuses only when needed (e.g., on demand during UI initialization).
- Minimize JSON size: Prefer compact representations and avoid storing redundant data.
- Avoid frequent reads/writes: Cache frequently accessed values in memory and flush periodically.

[No sources needed since this section provides general guidance]

### Security and Encryption
- Current implementation: Data is stored as JSON strings in SharedPreferences without encryption.
- Recommended enhancements:
  - Encrypt sensitive fields (e.g., personal identifiers, assessment results) before JSON serialization.
  - Use platform-specific secure storage APIs for highly sensitive data.
  - Apply integrity checks (e.g., HMAC) to detect tampering.
  - Rotate encryption keys periodically and support key derivation from device credentials.

[No sources needed since this section provides general guidance]

### Backup and Restore Procedures
- Backup: Export serialized settings and statuses to a JSON file for user-managed backup.
- Restore: Import JSON backup and overwrite current SharedPreferences values atomically.
- Validation: Verify backup integrity before restoration; handle partial restores gracefully.

[No sources needed since this section provides general guidance]

## Dependency Analysis
The LocalStorageService depends on:
- SharedPreferences for persistent storage.
- JSON codec for serialization/deserialization.
- AppSettings and Control models for typed data representation.

```mermaid
graph LR
LSS["LocalStorageService"] --> SP["SharedPreferences"]
LSS --> JSON["dart:convert"]
LSS --> AS["AppSettings"]
LSS --> CTRL["Control"]
```

**Diagram sources**
- [local_storage_service.dart](file://lib/services/local_storage_service.dart)

**Section sources**
- [local_storage_service.dart](file://lib/services/local_storage_service.dart)

## Performance Considerations
- Reduce frequency of writes by debouncing rapid state changes.
- Use asynchronous operations to avoid blocking the UI thread.
- Consider compressing large JSON payloads if performance becomes a concern.
- Monitor SharedPreferences size limits and prune obsolete keys periodically.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
Common issues and resolutions:
- Empty or null values after load: Verify keys exist and JSON is well-formed. Use safe defaults and reinitialize as needed.
- Type mismatch errors: Ensure models implement proper toJson/fromJson and maintain backward-compatible schemas.
- Write failures: Check device storage availability and permissions; implement retry logic with exponential backoff.
- Assessment reset not working: Confirm resetAssessment removes the correct keys and that subsequent loads return defaults.

**Section sources**
- [local_storage_service.dart](file://lib/services/local_storage_service.dart)

## Conclusion
The LocalStorageService provides a focused, reliable mechanism for persisting user data in AMANI Security Coach. Its design emphasizes safety, simplicity, and extensibility. By integrating with AppController and leveraging SharedPreferences, it supports seamless state synchronization and user preference management. Extending the service with encryption, migration strategies, and robust error handling will further strengthen the persistence layer for production use.

## Appendices

### Delivery Variants
Two delivery variants of the LocalStorageService exist with minor differences:
- Variant 1: Includes control overrides persistence.
- Variant 2: Lacks control overrides persistence.

Recommendation: Align on a single variant and add missing features consistently across environments.

**Section sources**
- [local_storage_service.dart (delivery 1)](file://delivery/amani-security-coach-20260429-004740/lib/services/local_storage_service.dart)
- [local_storage_service.dart (delivery 2)](file://delivery/amani-security-coach-manus-clean-20260429-203453/lib/services/local_storage_service.dart)