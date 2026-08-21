# SelfDrivingCarHMI Architecture

The runtime follows a layered HMI design:

## Vehicle Data Layer

- `communication/`: CAN frame definitions and CAN manager entry points.
- `threads/CANReceiverThread`: simulator source for vehicle signals.
- `threads/ProcessingThread`: moves raw frames into normalized vehicle state.
- `services/SignalManager`: decodes raw CAN frames into `VehicleState`.

## Domain Logic Layer

- `appln/ClusterController`: vehicle state manager exposed to QML as `vehicleStateManager` and `clusterController`.
- `domain/ADASStateManager`: autopilot state, lane-change state, blind-spot warnings, lane model, tracked objects, and ADAS alerts.
- `domain/NavigationManager`: route state shared with the map UI and ADAS navigation visualization.
- `domain/ClimateManager`: cabin climate state and controls.
- `domain/MediaManager`: UI-facing media facade over `PlayerController`.
- `services/DiagnosticManager`: DTC and subsystem health state.
- `domain/SafetyWarningManager`: consolidated warning priority across vehicle, ADAS, and diagnostics.

## UI / HMI Layer

- `App/AppShell.qml`: top-level HMI shell.
- `App/ClusterStack.qml`: instrument cluster readouts.
- `App/HomeScreen.qml`: center IVI dashboard.
- `App/MyCarScreen.qml`: ADAS visualization and navigation cockpit.
- `App/VehiclePanel.qml`: 3D vehicle view and vehicle controls.
- `App/NavigationScreen.qml`: map and route planning.
- `App/ClimatePanel.qml`: climate controls backed by `ClimateManager`.
- `App/MusicScreen.qml` and `App/MediaPlayer.qml`: media views.
- `App/WorkScreen.qml`: climate and diagnostics screen.

## 3D Visualization Layer

- `3D/CarScene.qml`: ego vehicle model.
- `App/MyCarScreen.qml`: lane lines, detected vehicles, pedestrian marker, blind-spot state, lane-change status, and autopilot state visuals.

## Simulation / Testing Layer

- `simulation/ScenarioSimulator`: periodic scenario tick that advances ADAS, navigation, climate, diagnostics, and safety warnings from the live vehicle state.
- Existing CAN simulation remains in `threads/CANReceiverThread`.

## C++ To QML Surface

`main.cpp` exposes these QObject state surfaces:

- `vehicleStateManager` / `clusterController`
- `adasStateManager`
- `navigationManager`
- `climateManager`
- `mediaManager`
- `diagnosticManager`
- `safetyWarningManager`
