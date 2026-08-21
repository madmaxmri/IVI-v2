# Cloud Service

Local HTTP receiver for EdgeX/cloud export testing.

Run through Docker Compose from the project root:

```bash
docker compose up cloud_service
```

Then set the ROS bridge HTTP export URL:

```yaml
ros_to_mqtt_node:
  ros__parameters:
    http_export_url: "http://localhost:8080/events"
```
