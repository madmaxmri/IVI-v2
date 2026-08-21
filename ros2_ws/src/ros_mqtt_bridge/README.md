# ROS MQTT Bridge

Subscribes to `/vehicle/ai_state` and publishes MQTT `vehicle/dashboard/state`.

The node searches for the root `.env` from the current directory, installed
package path, and ROS prefix paths, then loads it with `python-dotenv` when
available. It uses:

```text
MQTT_HOST
MQTT_PORT
MQTT_TOPIC
MQTT_BRIDGE_USERNAME
MQTT_BRIDGE_PASSWORD
HTTP_EXPORT_URL
```

`MQTT_USERNAME` and `MQTT_PASSWORD` are still accepted as a backward-compatible fallback, but new setups should use the bridge-specific variables above so the broker ACL can grant publish-only access.

By default the MQTT client id is generated as `ros_to_mqtt_node_<pid>`. Set
`MQTT_CLIENT_ID` or the `mqtt_client_id` parameter only when a fixed id is
required; duplicate fixed ids cause broker session takeovers.

This package also owns the launch file that starts the full ROS stack:

```bash
ros2 launch ros_mqtt_bridge vehicle_stack.launch.py
```
