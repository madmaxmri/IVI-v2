from __future__ import annotations

import json
import os
import time
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from typing import Optional

import rclpy
from rclpy.node import Node
from std_msgs.msg import String

try:
    from dotenv import load_dotenv
except ImportError:
    load_dotenv = None


class RosToMqttNode(Node):
    """Publishes /vehicle/ai_state to MQTT and optional HTTP export."""

    def __init__(self) -> None:
        super().__init__("ros_to_mqtt_node")

        self._load_workspace_env()

        self.declare_parameter("mqtt_host", "127.0.0.1")
        self.declare_parameter("mqtt_port", 1883)
        self.declare_parameter("mqtt_topic", "vehicle/dashboard/state")
        self.declare_parameter("mqtt_qos", 0)
        self.declare_parameter("mqtt_retain", False)
        self.declare_parameter("mqtt_client_id", "")
        self.declare_parameter("mqtt_username", "")
        self.declare_parameter("mqtt_password", "")
        self.declare_parameter("http_export_url", "")
        self.declare_parameter("http_timeout_sec", 2.0)

        self._mqtt_client = None
        self._mqtt_connected = False
        self._last_mqtt_warning_sec = 0.0
        self._http_executor = ThreadPoolExecutor(max_workers=2)

        self._connect_mqtt()
        self.create_subscription(String, "/vehicle/ai_state", self._on_ai_state, 10)

    def destroy_node(self) -> bool:
        self._http_executor.shutdown(wait=False)
        if self._mqtt_client is not None:
            self._mqtt_client.loop_stop()
            self._mqtt_client.disconnect()
        return super().destroy_node()

    def _connect_mqtt(self) -> None:
        try:
            import paho.mqtt.client as mqtt  # type: ignore
        except ImportError:
            self.get_logger().error("paho-mqtt is not installed. MQTT publishing is disabled.")
            return

        client_id = self._env_or_parameter("MQTT_CLIENT_ID", "mqtt_client_id")
        if not client_id:
            client_id = f"ros_to_mqtt_node_{os.getpid()}"
        username = self._env_or_parameter(
            ("MQTT_BRIDGE_USERNAME", "MQTT_USERNAME"),
            "mqtt_username",
        )
        password = self._env_or_parameter(
            ("MQTT_BRIDGE_PASSWORD", "MQTT_PASSWORD"),
            "mqtt_password",
        )
        host = self._env_or_parameter("MQTT_HOST", "mqtt_host")
        if host.lower() == "localhost":
            host = "127.0.0.1"
        port = int(os.getenv("MQTT_PORT", str(self.get_parameter("mqtt_port").value)))

        self._mqtt_client = mqtt.Client(client_id=client_id)
        self._mqtt_client.on_connect = self._on_mqtt_connect
        self._mqtt_client.on_disconnect = self._on_mqtt_disconnect
        if username:
            self._mqtt_client.username_pw_set(username, password or None)
        else:
            self.get_logger().warning("MQTT bridge username is empty. Check root .env or mqtt_bridge.yaml.")

        try:
            self._mqtt_client.connect_async(host, port, keepalive=30)
        except Exception as exc:
            self.get_logger().error(f"Failed to start MQTT connection to {host}:{port}: {exc}")
            return
        self._mqtt_client.loop_start()
        self.get_logger().info(f"Publishing dashboard state to MQTT {host}:{port} as {client_id}")

    def _on_ai_state(self, message: String) -> None:
        payload = message.data
        topic = os.getenv("MQTT_TOPIC", str(self.get_parameter("mqtt_topic").value))
        qos = int(self.get_parameter("mqtt_qos").value)
        retain = bool(self.get_parameter("mqtt_retain").value)

        if self._mqtt_client is not None:
            result = self._mqtt_client.publish(topic, payload.encode("utf-8"), qos=qos, retain=retain)
            if result.rc != 0:
                self._warn_mqtt_publish_failure(result.rc)

        http_export_url = os.getenv("HTTP_EXPORT_URL", str(self.get_parameter("http_export_url").value))
        if http_export_url:
            self._http_executor.submit(self._post_http_export, http_export_url, payload)

    def _load_workspace_env(self) -> None:
        env_path = self._find_workspace_env()
        if env_path is None:
            self.get_logger().warning("Root .env was not found; MQTT bridge will use launch parameters and process environment.")
            return

        if load_dotenv is not None:
            load_dotenv(dotenv_path=env_path, override=False)
        else:
            self._load_env_file_without_dotenv(env_path)

        self.get_logger().info(f"Loaded MQTT environment from {env_path}")

    def _find_workspace_env(self) -> Optional[Path]:
        candidates: list[Path] = []

        for env_name in ("VEHICLE_WORKSPACE_ROOT", "VEHICLE_PROJECT_ROOT"):
            value = os.getenv(env_name)
            if value:
                candidates.append(Path(value))

        candidates.append(Path.cwd())
        candidates.append(Path(__file__).resolve())

        for env_name in ("AMENT_PREFIX_PATH", "COLCON_PREFIX_PATH"):
            for value in os.getenv(env_name, "").split(os.pathsep):
                if value:
                    candidates.append(Path(value))

        seen: set[Path] = set()
        for candidate in candidates:
            start = candidate if candidate.is_dir() else candidate.parent
            for directory in (start, *start.parents):
                if directory in seen:
                    continue
                seen.add(directory)

                env_path = directory / ".env"
                if env_path.is_file():
                    return env_path

        return None

    def _load_env_file_without_dotenv(self, env_path: Path) -> None:
        for raw_line in env_path.read_text(encoding="utf-8").splitlines():
            line = raw_line.strip()
            if not line or line.startswith("#") or "=" not in line:
                continue

            key, value = line.split("=", 1)
            key = key.strip()
            value = value.strip().strip("\"'")
            if key and key not in os.environ:
                os.environ[key] = value

    def _on_mqtt_connect(self, _client, _userdata, _flags, result_code, _properties=None) -> None:
        self._mqtt_connected = int(result_code) == 0
        if self._mqtt_connected:
            self.get_logger().info("MQTT bridge connected")
        else:
            self.get_logger().error(f"MQTT bridge connection refused with code {result_code}")

    def _on_mqtt_disconnect(self, _client, _userdata, result_code, _properties=None) -> None:
        self._mqtt_connected = False
        if int(result_code) != 0:
            self.get_logger().warning(f"MQTT bridge disconnected unexpectedly with code {result_code}")

    def _env_or_parameter(self, env_names: str | tuple[str, ...], parameter_name: str) -> str:
        if isinstance(env_names, str):
            env_names = (env_names,)

        for env_name in env_names:
            value = os.getenv(env_name)
            if value:
                return value

        return str(self.get_parameter(parameter_name).value)

    def _warn_mqtt_publish_failure(self, result_code: int) -> None:
        now = time.monotonic()
        if now - self._last_mqtt_warning_sec < 5.0:
            return

        self._last_mqtt_warning_sec = now
        self.get_logger().warning(
            f"MQTT publish returned result code {result_code}; bridge is not connected yet"
        )

    def _post_http_export(self, url: str, payload: str) -> None:
        timeout = float(self.get_parameter("http_timeout_sec").value)
        try:
            json.loads(payload)
            request = urllib.request.Request(
                url,
                data=payload.encode("utf-8"),
                headers={"Content-Type": "application/json"},
                method="POST",
            )
            with urllib.request.urlopen(request, timeout=timeout):
                pass
        except Exception as exc:
            self.get_logger().warning(f"HTTP export failed: {exc}")


def main(args: Optional[list[str]] = None) -> None:
    rclpy.init(args=args)
    node = RosToMqttNode()
    try:
        rclpy.spin(node)
    finally:
        node.destroy_node()
        rclpy.shutdown()


if __name__ == "__main__":
    main()
