# Scoring Engine

<cite>
**Referenced Files in This Document**
- [scoring_engine.dart](file://lib/engine/scoring_engine.dart)
- [control.dart](file://lib/models/control.dart)
- [app_controller.dart](file://lib/providers/app_controller.dart)
- [amani-scoring-config.json](file://amani-scoring-config.json)
- [app_data_service.dart](file://lib/services/app_data_service.dart)
- [local_storage_service.dart](file://lib/services/local_storage_service.dart)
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
This document describes the ScoringEngine component responsible for computing the overall security percentage across 144 controls organized into 9 domains. It explains how weighted risk scores are aggregated, how status values map to achievement multipliers, how effective exclusions influence results, and how edge cases (such as zero total risk) are handled. It also provides concrete examples of score calculations under various scenarios and outlines performance considerations for processing large control datasets.

## Project Structure
The scoring pipeline spans three primary areas:
- Data model: Control encapsulates risk scores, status, and exclusion flags.
- Scoring engine: Implements the security score calculation using risk-weighted status values.
- Application orchestration: Loads data, merges user-assigned statuses and exclusions, and triggers recalculations.

```mermaid
graph TB
subgraph "Data Layer"
CD["Control model<br/>riskScore, userStatus, excluded, localStatus, localExcluded"]
end
subgraph "Scoring"
SE["ScoringEngine<br/>calculateSecurityScore()"]
end
subgraph "Application Orchestration"
AC["AppController<br/>loadData(), _rebuildDerived(), calculateScore()"]
ADS["AppDataService<br/>loadAppData()"]
LSS["LocalStorageService<br/>loadStatuses(), loadExcluded()"]
end
ADS --> AC
LSS --> AC
AC --> SE
SE --> CD
```

**Diagram sources**
- [scoring_engine.dart:1-26](file://lib/engine/scoring_engine.dart#L1-L26)
- [control.dart:18-105](file://lib/models/control.dart#L18-L105)
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [app_data_service.dart:7-47](file://lib/services/app_data_service.dart#L7-L47)
- [local_storage_service.dart:8-86](file://lib/services/local_storage_service.dart#L8-L86)

**Section sources**
- [scoring_engine.dart:1-26](file://lib/engine/scoring_engine.dart#L1-L26)
- [control.dart:18-105](file://lib/models/control.dart#L18-L105)
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [app_data_service.dart:7-47](file://lib/services/app_data_service.dart#L7-L47)
- [local_storage_service.dart:8-86](file://lib/services/local_storage_service.dart#L8-L86)

## Core Components
- Control: Holds per-control metadata including riskScore, userStatus, excluded flag, and local overrides for status and exclusion. Effective status and exclusion are computed via getters that merge persisted and local values.
- ScoringEngine: Computes the overall security percentage by aggregating risk-weighted status achievements across included controls.
- AppController: Coordinates data loading, merging user-assigned statuses/exclusions, and invoking scoring and derived computations.

Key implementation references:
- Status normalization and effective exclusion logic in Control.
- Security score computation in ScoringEngine.
- Data loading and scoring invocation in AppController.

**Section sources**
- [control.dart:18-105](file://lib/models/control.dart#L18-L105)
- [scoring_engine.dart:3-26](file://lib/engine/scoring_engine.dart#L3-L26)
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_controller.dart:423-425](file://lib/providers/app_controller.dart#L423-L425)

## Architecture Overview
The scoring process follows a straightforward pipeline:
1. Load base dataset and user-assigned statuses/exclusions.
2. Merge user overrides with base data.
3. Compute effective status and exclusion per control.
4. Aggregate risk-weighted achievements and total risk.
5. Derive the security percentage with safe handling for zero total risk.

```mermaid
sequenceDiagram
participant DS as "AppDataService"
participant LS as "LocalStorageService"
participant AC as "AppController"
participant SE as "ScoringEngine"
participant CTRL as "Control"
DS-->>AC : "AppData (controls)"
LS-->>AC : "statuses, excluded, overrides"
AC->>CTRL : "Merge userStatus/localStatus and excluded/localExcluded"
AC->>SE : "calculateSecurityScore(controls)"
SE->>CTRL : "Read riskScore, effectiveStatus, effectiveExcluded"
SE-->>AC : "securityScore (%)"
AC-->>AC : "notifyListeners()"
```

**Diagram sources**
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [scoring_engine.dart:11-25](file://lib/engine/scoring_engine.dart#L11-L25)
- [control.dart:100-105](file://lib/models/control.dart#L100-L105)

## Detailed Component Analysis

### ScoringEngine
The ScoringEngine computes the overall security percentage using:
- Included controls: those not effectively excluded.
- Achieved risk: sum of (riskScore × statusValue) for included controls.
- Total risk: sum of riskScore for included controls.
- Security percentage: (achievedRisk / totalRisk) × 100; returns 0 when totalRisk equals 0.

Status value mapping:
- compliant → 1.0
- partial → 0.5
- non-compliant → 0.0
- not_assessed → 0.0

Effective exclusions:
- A control is excluded if either excluded or localExcluded is true.

Edge case handling:
- If totalRisk is zero, the method returns 0 to avoid division by zero.

```mermaid
flowchart TD
Start(["Start"]) --> Filter["Filter included controls<br/>!effectiveExcluded"]
Filter --> Init["Initialize totalRisk=0, achieved=0"]
Init --> Loop{"More included controls?"}
Loop --> |Yes| Take["Take next control"]
Take --> Risk["risk = control.riskScore"]
Risk --> StatusVal["statusValue = statusValues[effectiveStatus] or 0.0"]
StatusVal --> Acc["achieved += risk * statusValue"]
Acc --> Sum["totalRisk += risk"]
Sum --> Loop
Loop --> |No| Zero{"totalRisk == 0?"}
Zero --> |Yes| Ret0["Return 0"]
Zero --> |No| Calc["Return (achieved / totalRisk) * 100"]
Ret0 --> End(["End"])
Calc --> End
```

**Diagram sources**
- [scoring_engine.dart:11-25](file://lib/engine/scoring_engine.dart#L11-L25)
- [control.dart:100-105](file://lib/models/control.dart#L100-L105)

**Section sources**
- [scoring_engine.dart:3-26](file://lib/engine/scoring_engine.dart#L3-L26)

### Control Model and Effective Values
The Control model defines:
- riskScore: integer risk weight for each control.
- userStatus: base status value.
- excluded: base exclusion flag.
- localStatus/localExcluded: user-assigned overrides.
- effectiveStatus: normalized effective status considering local overrides.
- effectiveExcluded: logical OR of excluded and localExcluded.

Normalization rules:
- not_assessed or empty status is treated as non-compliant for effective status.

```mermaid
classDiagram
class Control {
+String id
+int riskScore
+String userStatus
+bool excluded
+String? localStatus
+bool localExcluded
+String get effectiveStatus()
+bool get effectiveExcluded()
}
```

**Diagram sources**
- [control.dart:18-105](file://lib/models/control.dart#L18-L105)

**Section sources**
- [control.dart:18-105](file://lib/models/control.dart#L18-L105)

### AppController Integration
AppController orchestrates data loading, merging, and scoring:
- Loads base controls, user statuses, exclusions, and settings.
- Merges user-assigned statuses and exclusions into controls.
- Applies control overrides and rebuilds derived metrics.
- Invokes ScoringEngine to compute securityScore.

```mermaid
sequenceDiagram
participant AC as "AppController"
participant SE as "ScoringEngine"
AC->>AC : "loadData()"
AC->>AC : "_rebuildDerived()"
AC->>SE : "calculateSecurityScore(controls)"
SE-->>AC : "securityScore"
AC->>AC : "notifyListeners()"
```

**Diagram sources**
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_controller.dart:423-425](file://lib/providers/app_controller.dart#L423-L425)
- [scoring_engine.dart:11-25](file://lib/engine/scoring_engine.dart#L11-L25)

**Section sources**
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_controller.dart:423-425](file://lib/providers/app_controller.dart#L423-L425)

### Mathematical Formula and Configuration
The scoring configuration defines:
- Risk score formula: impact_score × likelihood_score × asset_value.
- Priority score: risk_score × (1 − status_value).
- Recommendation score: (risk_score × priority_weight) / effort_weight.
- Status values: compliant=1.0, partial=0.5, non-compliant=0.0, not_assessed=0.0.
- Security score formula: sum(risk_score × status_values[user_status]) / sum(risk_score) × 100.

These definitions align with the ScoringEngine implementation, which:
- Uses effectiveStatus and effectiveExcluded.
- Aggregates riskScore and riskScore × statusValues[effectiveStatus].
- Returns 0 when totalRisk equals 0.

**Section sources**
- [amani-scoring-config.json:1-42](file://amani-scoring-config.json#L1-L42)
- [scoring_engine.dart:4-9](file://lib/engine/scoring_engine.dart#L4-L9)
- [scoring_engine.dart:11-25](file://lib/engine/scoring_engine.dart#L11-L25)

### Examples of Score Calculations
Below are representative examples illustrating how the scoring engine aggregates risk-weighted achievements. These examples demonstrate:
- Mixed status scenarios across included controls.
- Exclusion effects on aggregation.
- Edge case handling when total risk is zero.

Example 1: Mixed statuses, no exclusions
- Included controls: 3 controls with riskScore 20, 30, 50.
- Statuses: compliant, partial, non-compliant.
- Achieved risk: 20×1.0 + 30×0.5 + 50×0.0 = 35.
- Total risk: 100.
- Security percentage: (35 / 100) × 100 = 35%.

Example 2: One control excluded
- Included controls: 2 controls with riskScore 40, 60.
- Statuses: compliant, partial.
- Achieved risk: 40×1.0 + 60×0.5 = 70.
- Total risk: 100.
- Security percentage: (70 / 100) × 100 = 70%.

Example 3: All controls excluded
- Included controls: none.
- Achieved risk: 0.
- Total risk: 0.
- Security percentage: 0 (edge case).

Example 4: Zero total risk after normalization
- Included controls: 2 controls with riskScore 0, 0.
- Statuses: any combination.
- Achieved risk: 0.
- Total risk: 0.
- Security percentage: 0 (edge case).

Note: These examples illustrate the conceptual mechanics. Actual values depend on the loaded dataset and user-assigned statuses/exclusions.

[No sources needed since this section provides conceptual examples]

## Dependency Analysis
The ScoringEngine depends on the Control model for:
- riskScore: used as the weight for each control.
- effectiveStatus: determines the achievement multiplier.
- effectiveExcluded: determines inclusion in aggregation.

AppController coordinates data flow and ensures the engine operates on merged, up-to-date control sets.

```mermaid
graph LR
CTRL["Control"] --> SE["ScoringEngine"]
AC["AppController"] --> SE
AC --> CTRL
```

**Diagram sources**
- [scoring_engine.dart:11-25](file://lib/engine/scoring_engine.dart#L11-L25)
- [control.dart:100-105](file://lib/models/control.dart#L100-L105)
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)

**Section sources**
- [scoring_engine.dart:11-25](file://lib/engine/scoring_engine.dart#L11-L25)
- [control.dart:100-105](file://lib/models/control.dart#L100-L105)
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)

## Performance Considerations
- Single pass aggregation: The engine iterates controls once, accumulating totals in O(n) time.
- Minimal allocations: Uses primitive numeric types and avoids intermediate collections.
- Early exit on zero total risk: Prevents unnecessary computation and division by zero.
- Effective exclusion filtering: The where clause excludes items before iteration, reducing work.
- Recommendations: For very large datasets, consider:
  - Precomputing and caching derived metrics (e.g., achievedRisk and totalRisk) when statuses/exclusions change incrementally.
  - Using immutable data structures and batch updates to minimize recomputation.
  - Offloading heavy computations to background threads if UI responsiveness becomes a concern.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
Common issues and resolutions:
- Unexpected zero score despite having controls:
  - Verify effectiveExcluded logic and ensure controls are not unintentionally excluded.
  - Confirm effectiveStatus normalization is not converting statuses unexpectedly.
- Incorrect aggregation after toggling exclusions:
  - Ensure AppController rebuilds derived metrics after applying filters and recalculating scores.
- Data not persisting user statuses/exclusions:
  - Confirm LocalStorageService keys and JSON encoding/decoding are functioning as expected.

**Section sources**
- [control.dart:100-105](file://lib/models/control.dart#L100-L105)
- [app_controller.dart:196-221](file://lib/providers/app_controller.dart#L196-L221)
- [app_controller.dart:423-425](file://lib/providers/app_controller.dart#L423-L425)
- [local_storage_service.dart:17-84](file://lib/services/local_storage_service.dart#L17-L84)

## Conclusion
The ScoringEngine implements a clear, efficient methodology for computing an organization-wide security percentage across 144 controls in 9 domains. By weighting each control’s risk score against a normalized status value and excluding user-defined items, it produces a robust measure suitable for dashboards and progress tracking. The configuration file formalizes the scoring formulas and weights, while the Control model and AppController ensure accurate, up-to-date computations with careful edge-case handling.