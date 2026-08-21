# Vehicle AI Nodes

ROS 2 autonomy, perception, ADAS, sensor-fusion, and decision logic.

`ai_risk_node` subscribes to typed `vehicle_interfaces/msg/VehicleState` messages on `/vehicle/state`, scores risk, computes ADAS decisions, simulates lane detection from vehicle dynamics until a camera/perception node is connected, and publishes JSON on `/vehicle/ai_state`.
