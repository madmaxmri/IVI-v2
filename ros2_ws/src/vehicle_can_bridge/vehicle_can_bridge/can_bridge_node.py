from __future__ import annotations

import random
from typing import Any, Optional

import rclpy
from rclpy.node import Node
from vehicle_interfaces.msg import VehicleState


def clamp(value: float, lower: float, upper: float) -> float:
    return max(lower, min(upper, value))


def default_vehicle_state() -> dict[str, Any]:
    return {
        "speed": 0.0,
        "fuel": 75.0,
        "charging": False,
        "range": 240.0,
        "warning": False,
        "rpm": 0.0,
        "left_signal": False,
        "right_signal": False,
        "hazard": False,
        "gear": "P",
        "steering_angle": 0.0,
        "drive_mode": "eco",
    }


class CanBridgeNode(Node):
    """Publishes decoded CAN vehicle state on /vehicle/state."""

    FRAME_SPEED = 0x100
    FRAME_RPM = 0x101
    FRAME_INDICATORS = 0x102
    FRAME_GEAR = 0x103
    FRAME_FUEL = 0x104
    FRAME_WARNING = 0x105
    FRAME_HAZARD = 0x106
    FRAME_CHARGING = 0x107
    FRAME_RANGE = 0x108
    FRAME_STEERING = 0x109
    FRAME_DRIVE_MODE = 0x10A

    def __init__(self) -> None:
        super().__init__("can_bridge_node")

        self.declare_parameter("mode", "simulation")
        self.declare_parameter("publish_rate_hz", 10.0)
        self.declare_parameter("can_channel", "vcan0")
        self.declare_parameter("can_interface", "socketcan")
        self.declare_parameter("require_can", False)

        self._mode = self.get_parameter("mode").value
        self._state = default_vehicle_state()
        self._sim_left = False
        self._sim_right = False
        self._sim_hazard = False
        self._sim_gear = "P"
        self._sim_ticks_in_gear = 0
        self._sim_speed = 0.0
        self._sim_steering_angle = 0.0
        self._sim_drive_mode = "eco"
        self._can_bus: Optional[Any] = None

        self._publisher = self.create_publisher(VehicleState, "/vehicle/state", 10)

        if self._mode == "can":
            self._open_can_bus()

        publish_rate_hz = float(self.get_parameter("publish_rate_hz").value)
        self.create_timer(1.0 / max(1.0, publish_rate_hz), self._tick)

    def _open_can_bus(self) -> None:
        channel = self.get_parameter("can_channel").value
        interface = self.get_parameter("can_interface").value
        require_can = bool(self.get_parameter("require_can").value)

        try:
            import can  # type: ignore

            try:
                self._can_bus = can.Bus(interface=interface, channel=channel)
            except TypeError:
                self._can_bus = can.Bus(bustype=interface, channel=channel)

            self.get_logger().info(f"Reading CAN from {interface}:{channel}")
        except Exception as exc:
            message = f"CAN bus unavailable: {exc}"
            if require_can:
                raise RuntimeError(message) from exc

            self.get_logger().warning(f"{message}. Falling back to simulation mode.")
            self._mode = "simulation"

    def _tick(self) -> None:
        if self._mode == "can" and self._can_bus is not None:
            self._poll_can_frames()
        else:
            self._simulate_state()

        self._normalize_state()
        self._publish_state()

    def _poll_can_frames(self) -> None:
        while True:
            frame = self._can_bus.recv(timeout=0.0)
            if frame is None:
                return

            self._decode_frame(frame.arbitration_id, list(frame.data))

    def _decode_frame(self, frame_id: int, data: list[int]) -> None:
        if not data:
            return

        value = data[0]

        if frame_id == self.FRAME_SPEED:
            self._state["speed"] = float(value)
        elif frame_id == self.FRAME_RPM:
            self._state["rpm"] = float(value * 100)
        elif frame_id == self.FRAME_INDICATORS:
            self._state["left_signal"] = bool(value & 0x1)
            self._state["right_signal"] = bool(value & 0x2)
        elif frame_id == self.FRAME_GEAR:
            self._state["gear"] = ["P", "R", "N", "D"][value % 4]
        elif frame_id == self.FRAME_FUEL:
            self._state["fuel"] = float(value)
        elif frame_id == self.FRAME_WARNING:
            self._state["warning"] = bool(value & 0x1)
        elif frame_id == self.FRAME_HAZARD:
            self._state["hazard"] = bool(value & 0x1)
        elif frame_id == self.FRAME_CHARGING:
            self._state["charging"] = bool(value & 0x1)
        elif frame_id == self.FRAME_RANGE:
            self._state["range"] = float(value)
        elif frame_id == self.FRAME_STEERING:
            self._state["steering_angle"] = float(value - 256 if value > 127 else value)
        elif frame_id == self.FRAME_DRIVE_MODE:
            self._state["drive_mode"] = ["eco", "comfort", "sport"][value % 3]

    def _simulate_state(self) -> None:
        fuel = float(self._state["fuel"]) - random.randint(0, 1)
        if fuel < 0:
            fuel = 100.0

        self._maybe_update_sim_gear()
        if random.randint(1, 200) == 1:
            self._sim_hazard = not self._sim_hazard

        self._update_sim_indicators()
        speed = self._next_sim_speed(self._sim_gear)
        rpm = self._next_sim_rpm(self._sim_gear, speed)
        steering_angle = self._next_sim_steering_angle(self._sim_gear, speed)

        if random.randint(1, 180) == 1:
            self._sim_drive_mode = random.choice(["eco", "comfort", "sport"])

        self._state.update(
            {
                "speed": speed,
                "rpm": rpm,
                "left_signal": self._sim_left,
                "right_signal": self._sim_right,
                "gear": self._sim_gear,
                "fuel": fuel,
                "warning": fuel < 15.0 or random.randint(1, 200) == 1,
                "hazard": self._sim_hazard,
                "charging": self._sim_gear == "P" and random.randint(0, 99) < 5,
                "range": fuel * 3.0,
                "steering_angle": steering_angle,
                "drive_mode": self._sim_drive_mode,
            }
        )

    def _maybe_update_sim_gear(self) -> None:
        self._sim_ticks_in_gear += 1
        if self._sim_ticks_in_gear < 35 or random.randint(1, 120) != 1:
            return

        transitions = {
            "P": ["D", "R", "N", "P"],
            "R": ["P", "D", "R"],
            "N": ["D", "P", "N"],
            "D": ["P", "N", "R", "D"],
        }
        self._sim_gear = random.choice(transitions.get(self._sim_gear, ["P"]))
        self._sim_ticks_in_gear = 0

        if self._sim_gear in {"P", "N"}:
            self._sim_speed = 0.0
            self._sim_steering_angle = 0.0
            self._sim_left = False
            self._sim_right = False

    def _update_sim_indicators(self) -> None:
        if self._sim_hazard:
            self._sim_left = False
            self._sim_right = False
            return

        if random.randint(1, 45) != 1:
            return

        direction = random.choice(["off", "left", "right"])
        self._sim_left = direction == "left"
        self._sim_right = direction == "right"

    def _next_sim_speed(self, gear: str) -> float:
        if gear in {"P", "N"}:
            self._sim_speed = 0.0
            return 0.0

        if gear == "R":
            if self._sim_speed <= 0.0:
                self._sim_speed = float(random.randint(1, 8))
            self._sim_speed = clamp(self._sim_speed + random.uniform(-1.4, 1.8), 1.0, 20.0)
            return round(self._sim_speed, 1)

        if self._sim_speed <= 0.0:
            self._sim_speed = float(random.randint(5, 28))

        mode_delta = {
            "eco": (-2.0, 2.5),
            "comfort": (-2.5, 3.5),
            "sport": (-3.0, 5.0),
        }.get(self._sim_drive_mode, (-2.5, 3.5))
        self._sim_speed = clamp(self._sim_speed + random.uniform(*mode_delta), 1.0, 130.0)
        return round(self._sim_speed, 1)

    def _next_sim_rpm(self, gear: str, speed: float) -> float:
        if gear in {"P", "N"} or speed <= 0.0:
            return 0.0

        if gear == "R":
            return round(clamp(650.0 + speed * 72.0 + random.randint(0, 160), 700.0, 2400.0), 1)

        mode_factor = {
            "eco": 30.0,
            "comfort": 36.0,
            "sport": 47.0,
        }.get(self._sim_drive_mode, 36.0)
        return round(clamp(850.0 + speed * mode_factor + random.randint(0, 280), 900.0, 6500.0), 1)

    def _next_sim_steering_angle(self, gear: str, speed: float) -> float:
        if gear in {"P", "N"}:
            self._sim_steering_angle = 0.0
            return 0.0

        if self._sim_hazard:
            target = random.uniform(-4.0, 4.0)
        elif self._sim_left:
            target = -random.uniform(8.0, self._max_steering_angle_for_speed(speed))
        elif self._sim_right:
            target = random.uniform(8.0, self._max_steering_angle_for_speed(speed))
        else:
            target = random.uniform(-6.0, 6.0)

        if gear == "R":
            target = clamp(target, -22.0, 22.0)

        self._sim_steering_angle = self._sim_steering_angle * 0.70 + target * 0.30
        return round(self._sim_steering_angle, 1)

    def _max_steering_angle_for_speed(self, speed: float) -> float:
        if speed > 100.0:
            return 8.0
        if speed > 70.0:
            return 13.0
        if speed > 40.0:
            return 20.0
        return 30.0

    def _normalize_state(self) -> None:
        gear = str(self._state.get("gear", "P")).upper()
        if gear not in {"P", "R", "N", "D"}:
            gear = "P"
        self._state["gear"] = gear

        speed = max(0.0, float(self._state.get("speed", 0.0)))
        rpm = max(0.0, float(self._state.get("rpm", 0.0)))

        if gear in {"P", "N"}:
            speed = 0.0
            rpm = 0.0
            self._state["steering_angle"] = 0.0
        elif gear == "R":
            speed = clamp(speed if speed > 0.0 else 1.0, 1.0, 20.0)
            rpm = clamp(rpm if rpm > 0.0 else 700.0, 700.0, 2400.0)
        else:
            speed = clamp(speed, 0.0, 180.0)
            rpm = clamp(rpm, 0.0, 8000.0)

        self._state["speed"] = round(speed, 1)
        self._state["rpm"] = round(rpm, 1)

        hazard = bool(self._state.get("hazard", False))
        left_signal = bool(self._state.get("left_signal", False))
        right_signal = bool(self._state.get("right_signal", False))

        if gear in {"P", "N"}:
            left_signal = False
            right_signal = False
        elif hazard:
            left_signal = False
            right_signal = False
        elif left_signal and right_signal:
            steering_angle = float(self._state.get("steering_angle", 0.0))
            left_signal = steering_angle < 0.0
            right_signal = steering_angle > 0.0
            if not left_signal and not right_signal:
                left_signal = random.choice([True, False])
                right_signal = not left_signal

        steering_angle = float(self._state.get("steering_angle", 0.0))
        if left_signal:
            steering_angle = -abs(steering_angle) if abs(steering_angle) >= 1.0 else -8.0
        elif right_signal:
            steering_angle = abs(steering_angle) if abs(steering_angle) >= 1.0 else 8.0

        self._state["left_signal"] = left_signal
        self._state["right_signal"] = right_signal
        self._state["steering_angle"] = round(clamp(steering_angle, -45.0, 45.0), 1)

    def _publish_state(self) -> None:
        message = VehicleState()
        message.speed = float(self._state["speed"])
        message.fuel = float(self._state["fuel"])
        message.charging = bool(self._state["charging"])
        message.range = float(self._state["range"])
        message.warning = bool(self._state["warning"])
        message.rpm = float(self._state["rpm"])
        message.left_signal = bool(self._state["left_signal"])
        message.right_signal = bool(self._state["right_signal"])
        message.hazard = bool(self._state["hazard"])
        message.gear = str(self._state["gear"])
        message.steering_angle = float(self._state["steering_angle"])
        message.drive_mode = str(self._state["drive_mode"])
        self._publisher.publish(message)


def main(args: Optional[list[str]] = None) -> None:
    rclpy.init(args=args)
    node = CanBridgeNode()
    try:
        rclpy.spin(node)
    finally:
        node.destroy_node()
        rclpy.shutdown()


if __name__ == "__main__":
    main()
