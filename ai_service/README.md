# AI / ADAS Service

Service-facing wrapper for `ai_risk_node`.

The actual ROS 2 node lives in:

```text
ros2_ws/src/vehicle_ai_nodes/vehicle_ai_nodes/ai_risk_node.py
```

It subscribes to `/vehicle/state` and publishes `/vehicle/ai_state`.

The output contains `ai` risk scoring and `adas` decisions for speed assist, lane departure, stability assist, emergency braking, adaptive cruise availability, and energy conservation.
