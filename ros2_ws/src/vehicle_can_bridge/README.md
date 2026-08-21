# Vehicle CAN Bridge

Reads CAN or SocketCAN data and publishes typed `vehicle_interfaces/msg/VehicleState` messages to `/vehicle/state`.

Default mode is simulation so the complete ADAS pipeline runs without hardware. Set `mode: can` in `config/can_bridge.yaml` to read real CAN frames with `python-can`.

Simulation mode keeps generated state mechanically coherent:

- `P` and `N` publish zero speed, zero RPM, zero steering, and no turn indicators.
- `R` publishes low reverse motion only, with speed clamped to 1-20 km/h.
- `D` publishes forward motion with RPM scaled by speed and drive mode.
- Left and right indicators are mutually exclusive; hazard is a separate state and clears both turn indicators.
- Steering sign follows the active turn direction when a turn indicator is active.
