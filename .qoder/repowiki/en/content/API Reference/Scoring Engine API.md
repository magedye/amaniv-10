# Scoring Engine API

<cite>
**Referenced Files in This Document**
- [scoring_engine.dart](file://lib/engine/scoring_engine.dart)
- [app_controller.dart](file://lib/providers/app_controller.dart)
- [control.dart](file://lib/models/control.dart)
- [amani-scoring-config.json](file://amani-scoring-config.json)
- [dashboard_screen.dart](file://lib/screens/dashboard_screen.dart)
- [main.dart](file://lib/main.dart)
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
This document describes the ScoringEngine API used by Amani Security Coach to compute a security score from control assessments. It focuses on the calculateSecurityScore() method, including input parameters, scoring algorithm, weight calculations, and output specifications. It also explains how excluded controls are handled, how priority-based weighting could be integrated, and how the engine integrates with AppController for real-time score updates. Configuration options, thresholds, and performance considerations for large datasets are addressed, along with the mathematical foundations and alignment to cybersecurity assessment frameworks.

## Project Structure
The ScoringEngine resides in the engine module and is consumed by AppController, which orchestrates data loading, filtering, and UI updates. The Control model defines the assessment attributes used by the engine. The dashboard screen displays the computed score.

```mermaid
graph TB
subgraph "Engine"
SE["ScoringEngine<br/>calculateSecurityScore()"]
end
subgraph "Providers"
AC["AppController<br/>calculateScore()"]
end
subgraph "Models"
CTRL["Control<br/>effectiveStatus/effectiveExcluded/riskScore"]
end
subgraph "UI"
DASH["DashboardScreen<br/>shows securityScore"]
end
AC --> SE
SE --> CTRL
AC --> DASH
```

**Diagram sources**
- [scoring_engine.dart:11-25](file://lib/engine/scoring_engine.dart#L11-L25)
- [app_controller.dart:423-425](file://lib/providers/app_controller.dart#L423-L425)
- [control.dart:100-105](file://lib/models/control.dart#L100-L105)
- [dashboard_screen.dart:30-35](file://lib/screens/dashboard_screen.dart#L30-L35)

**Section sources**
- [scoring_engine.dart:1-27](file://lib/engine/scoring_engine.dart#L1-L27)
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [control.dart:18-145](file://lib/models/control.dart#L18-L145)
- [dashboard_screen.dart:13-104](file://lib/screens/dashboard_screen.dart#L13-L104)

## Core Components
- ScoringEngine: Stateless engine that computes a percentage-based security score from a list of controls.
- AppController: Manages application state, loads data, applies filters, and triggers score recalculation.
- Control: Data model representing a security control with riskScore, effectiveStatus, effectiveExcluded, and related metadata.
- DashboardScreen: Displays the current security score and related statistics.

Key responsibilities:
- ScoringEngine.calculateSecurityScore(): Computes score from included controls using riskScore and status weights.
- AppController.calculateScore(): Invokes ScoringEngine and stores the result for UI consumption.
- Control.effectiveStatus/effectiveExcluded: Determine whether a control contributes to the score and how its status is interpreted.
- DashboardScreen: Renders the score and status counts.

**Section sources**
- [scoring_engine.dart:3-26](file://lib/engine/scoring_engine.dart#L3-L26)
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [control.dart:18-145](file://lib/models/control.dart#L18-L145)
- [dashboard_screen.dart:13-104](file://lib/screens/dashboard_screen.dart#L13-L104)

## Architecture Overview
The scoring pipeline is triggered by AppController after data is loaded and filters are applied. The engine processes only included controls (not excluded) and aggregates weighted risk contributions to produce a normalized percentage.

```mermaid
sequenceDiagram
participant UI as "DashboardScreen"
participant AC as "AppController"
participant SE as "ScoringEngine"
participant M as "Control Model"
UI->>AC : "Display score"
AC->>SE : "calculateSecurityScore(controls)"
SE->>M : "Read riskScore, effectiveStatus, effectiveExcluded"
SE->>SE : "Sum risk and weighted achieved"
SE-->>AC : "Return score (%)"
AC-->>UI : "Provide securityScore"
UI-->>UI : "Render score circle and stats"
```

**Diagram sources**
- [dashboard_screen.dart:30-35](file://lib/screens/dashboard_screen.dart#L30-L35)
- [app_controller.dart:423-425](file://lib/providers/app_controller.dart#L423-L425)
- [scoring_engine.dart:11-25](file://lib/engine/scoring_engine.dart#L11-L25)
- [control.dart:100-105](file://lib/models/control.dart#L100-L105)

## Detailed Component Analysis

### ScoringEngine.calculateSecurityScore()
Purpose:
- Compute a normalized security score as a percentage based on risk-weighted compliance.

Inputs:
- List<Control>: Collection of control assessments.

Processing logic:
- Exclude controls where effectiveExcluded is true.
- For each included control:
  - Add riskScore to totalRisk.
  - Multiply riskScore by statusValue derived from effectiveStatus and add to achieved.
- If totalRisk is zero, return 0.
- Otherwise, return (achieved / totalRisk) * 100.

Status values:
- compliant: 1.0
- partial: 0.5
- non-compliant: 0.0
- not_assessed: 0.0

Output:
- A double representing the security score in percent.

Edge cases:
- No included controls: returns 0.
- Mixed statuses and zero risk scores: handled by summation and division.

Integration:
- Called by AppController.calculateScore(), which stores the result in _securityScore and notifies listeners.

```mermaid
flowchart TD
Start(["Entry: calculateSecurityScore(controls)"]) --> Init["Initialize totalRisk=0, achieved=0"]
Init --> Filter["Filter controls where effectiveExcluded is false"]
Filter --> Loop{"For each included control"}
Loop --> |Yes| Read["Read riskScore and effectiveStatus"]
Read --> StatusVal["Lookup statusValue from statusValues"]
StatusVal --> Acc["totalRisk += riskScore<br/>achieved += riskScore * statusValue"]
Acc --> Loop
Loop --> |No| Zero{"Is totalRisk == 0?"}
Zero --> |Yes| ReturnZero["Return 0"]
Zero --> |No| Calc["Return (achieved / totalRisk) * 100"]
ReturnZero --> End(["Exit"])
Calc --> End
```

**Diagram sources**
- [scoring_engine.dart:11-25](file://lib/engine/scoring_engine.dart#L11-L25)
- [scoring_engine.dart:4-9](file://lib/engine/scoring_engine.dart#L4-L9)
- [control.dart:100-105](file://lib/models/control.dart#L100-L105)

**Section sources**
- [scoring_engine.dart:11-25](file://lib/engine/scoring_engine.dart#L11-L25)
- [scoring_engine.dart:4-9](file://lib/engine/scoring_engine.dart#L4-L9)
- [control.dart:100-105](file://lib/models/control.dart#L100-L105)

### AppController Integration and Real-Time Updates
Responsibilities:
- loadData(): Loads app data, merges local overrides, and rebuilds derived state.
- updateStatus()/toggleExclude(): Updates local state and persists changes.
- calculateScore(): Calls ScoringEngine and updates _securityScore.
- notifyListeners(): Triggers UI refresh.

Real-time update flow:
- User actions (status change, exclude toggle) update Control.localStatus/localExcluded.
- AppController persists changes and calls _rebuildDerived().
- _rebuildDerived() invokes calculateScore(), updating _securityScore.
- Consumers (e.g., DashboardScreen) read AppController.securityScore via Provider.

```mermaid
sequenceDiagram
participant User as "User"
participant UI as "Controls UI"
participant AC as "AppController"
participant Storage as "LocalStorageService"
participant SE as "ScoringEngine"
User->>UI : "Change status/exclude"
UI->>AC : "updateStatus()/toggleExclude()"
AC->>Storage : "Persist changes"
AC->>AC : "_rebuildDerived()"
AC->>SE : "calculateSecurityScore(controls)"
SE-->>AC : "New score"
AC-->>UI : "notifyListeners()"
UI-->>User : "Updated score and lists"
```

**Diagram sources**
- [app_controller.dart:196-221](file://lib/providers/app_controller.dart#L196-L221)
- [app_controller.dart:423-425](file://lib/providers/app_controller.dart#L423-L425)
- [dashboard_screen.dart:30-35](file://lib/screens/dashboard_screen.dart#L30-L35)

**Section sources**
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_controller.dart:196-221](file://lib/providers/app_controller.dart#L196-L221)
- [app_controller.dart:423-425](file://lib/providers/app_controller.dart#L423-L425)
- [dashboard_screen.dart:18-103](file://lib/screens/dashboard_screen.dart#L18-L103)

### Priority-Based Weighting Systems
Current implementation:
- The ScoringEngine uses statusValues only and does not incorporate control.priority or effort weights.
- The configuration JSON defines priority_weights and effort_weights but they are not used by the current engine.

Proposed extension:
- To incorporate priority-based weighting, multiply riskScore by a priorityWeight derived from control.priority before aggregation.
- To incorporate effort-based weighting, adjust contribution using effortWeight in the scoring formula.

Configuration mapping:
- priority_weights: critical/high/medium/low multipliers.
- effort_weights: low/medium/high multipliers.
- status_values: compliant/partial/non-compliant/not_assessed multipliers.

Note: The current ScoringEngine does not consume these configuration values. Extending it would require modifying calculateSecurityScore() to read weights from configuration and apply them during aggregation.

**Section sources**
- [amani-scoring-config.json:8-18](file://amani-scoring-config.json#L8-L18)
- [amani-scoring-config.json:19-24](file://amani-scoring-config.json#L19-L24)
- [scoring_engine.dart:11-25](file://lib/engine/scoring_engine.dart#L11-L25)

### Excluded Controls Handling
Behavior:
- Controls where effectiveExcluded is true are excluded from scoring.
- effectiveExcluded is true if either control.excluded or control.localExcluded is true.
- This ensures that intentionally removed or deferred controls do not penalize the score.

Impact:
- Reduces totalRisk and achieved accordingly.
- Improves accuracy when assessing only applicable controls.

**Section sources**
- [scoring_engine.dart:12](file://lib/engine/scoring_engine.dart#L12)
- [control.dart:105](file://lib/models/control.dart#L105)

### Mathematical Foundations and Framework Alignment
Mathematical formulation:
- Score = (Sum of (riskScore × statusValue)) / (Sum of riskScore) × 100
- StatusValue mapping:
  - compliant → 1.0
  - partial → 0.5
  - non-compliant / not_assessed → 0.0

Interpretation:
- Numerator reflects realized security achievement weighted by risk.
- Denominator normalizes by total potential risk.
- Score represents a compliance percentage among included controls.

Relationship to frameworks:
- Aligns with risk-weighted compliance metrics commonly used in ISO 27001, NIST CSF, and similar assessments.
- Supports prioritization by riskScore while capturing status-based progress.

**Section sources**
- [scoring_engine.dart:11-25](file://lib/engine/scoring_engine.dart#L11-L25)
- [scoring_engine.dart:4-9](file://lib/engine/scoring_engine.dart#L4-L9)

## Dependency Analysis
- ScoringEngine depends on Control for riskScore, effectiveStatus, and effectiveExcluded.
- AppController composes ScoringEngine and exposes the computed score to UI.
- DashboardScreen consumes AppController.securityScore for rendering.

```mermaid
classDiagram
class ScoringEngine {
+calculateSecurityScore(controls) double
}
class Control {
+int riskScore
+String effectiveStatus
+bool effectiveExcluded
}
class AppController {
-ScoringEngine _scoringEngine
+calculateScore() void
+double securityScore
}
class DashboardScreen {
+double score
}
AppController --> ScoringEngine : "uses"
ScoringEngine --> Control : "reads"
DashboardScreen --> AppController : "consumes"
```

**Diagram sources**
- [scoring_engine.dart:3-26](file://lib/engine/scoring_engine.dart#L3-L26)
- [control.dart:18-145](file://lib/models/control.dart#L18-L145)
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [dashboard_screen.dart:13-104](file://lib/screens/dashboard_screen.dart#L13-L104)

**Section sources**
- [scoring_engine.dart:1-27](file://lib/engine/scoring_engine.dart#L1-L27)
- [control.dart:18-145](file://lib/models/control.dart#L18-L145)
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [dashboard_screen.dart:13-104](file://lib/screens/dashboard_screen.dart#L13-L104)

## Performance Considerations
- Time complexity: O(n) where n is the number of controls, due to a single pass over included controls.
- Space complexity: O(1) additional memory beyond input.
- Large datasets:
  - Consider pre-filtering included controls if the dataset is very large.
  - Avoid unnecessary recalculations by caching results when inputs have not changed.
  - Batch UI updates using notifyListeners() minimally (as currently implemented).
- RiskScore type:
  - riskScore is an integer; conversion to double occurs in the engine. Keep this pattern to avoid repeated conversions elsewhere.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
Common issues and resolutions:
- Score remains 0:
  - Verify that totalRisk is greater than zero after excluding controls.
  - Ensure at least one included control has riskScore > 0.
- Unexpected score changes:
  - Confirm that effectiveExcluded is not masking intended controls.
  - Check that effectiveStatus normalization is not converting not_assessed to non-compliant unexpectedly.
- UI not updating:
  - Ensure _rebuildDerived() is called after status/exclude changes.
  - Confirm notifyListeners() is invoked after updating _securityScore.

**Section sources**
- [scoring_engine.dart:23-24](file://lib/engine/scoring_engine.dart#L23-L24)
- [control.dart:100-105](file://lib/models/control.dart#L100-L105)
- [app_controller.dart:463-468](file://lib/providers/app_controller.dart#L463-L468)

## Conclusion
The ScoringEngine provides a straightforward, risk-weighted security score based on control statuses and exclusions. Its O(n) complexity makes it suitable for large datasets, and its integration with AppController enables real-time score updates. While the current implementation uses status-based weights, the configuration JSON supports richer weighting schemes (priority and effort) that can be incorporated to align with advanced assessment methodologies.