from __future__ import annotations

import json
from typing import Any, Dict, Optional

import rclpy
from rclpy.node import Node
from std_msgs.msg import String
from vehicle_interfaces.msg import VehicleState
from datetime import datetime, timezone


def utc_timestamp() -> str:
    return datetime.now(timezone.utc).isoformat(timespec="milliseconds").replace("+00:00", "Z")


def clamp(value: float, minimum: float, maximum: float) -> float:
    return max(minimum, min(maximum, value))


def vehicle_to_dict(message: VehicleState) -> Dict[str, Any]:
    return {
        "speed": float(message.speed),
        "fuel": float(message.fuel),
        "charging": bool(message.charging),
        "range": float(message.range),
        "warning": bool(message.warning),
        "rpm": float(message.rpm),
        "left_signal": bool(message.left_signal),
        "right_signal": bool(message.right_signal),
        "hazard": bool(message.hazard),
        "gear": str(message.gear),
        "steering_angle": float(message.steering_angle),
        "drive_mode": str(message.drive_mode),
    }


class AiRiskNode(Node):
    """Subscribes to /vehicle/state and publishes risk plus ADAS decisions."""

    def __init__(self) -> None:
        super().__init__("ai_risk_node")

        self.declare_parameter("speed_limit", 100.0)
        self.declare_parameter("fuel_low_threshold", 15.0)
        self.declare_parameter("rpm_high_threshold", 5500.0)
        self.declare_parameter("steering_angle_threshold", 25.0)
        self.declare_parameter("minimum_safe_fuel", 10.0)
        self.declare_parameter("minimum_safe_range", 30.0)
        self.declare_parameter("lane_departure_offset_m", 0.35)

        self._publisher = self.create_publisher(String, "/vehicle/ai_state", 10)
        self.create_subscription(VehicleState, "/vehicle/state", self._on_vehicle_state, 10)

    def _on_vehicle_state(self, message: VehicleState) -> None:
        vehicle = vehicle_to_dict(message)
        ai_state = self._score(vehicle)
        adas_state = self._decide_adas(vehicle, ai_state)

        output = {
            "schema": "vehicle.dashboard.state.v1",
            "timestamp": utc_timestamp(),
            "source": "ai_risk_node",
            "vehicle": vehicle,
            "ai": ai_state,
            "adas": adas_state,
        }

        out = String()
        out.data = json.dumps(output, separators=(",", ":"))
        self._publisher.publish(out)

    def _score(self, vehicle: Dict[str, Any]) -> Dict[str, Any]:
        speed_limit = float(self.get_parameter("speed_limit").value)
        fuel_low_threshold = float(self.get_parameter("fuel_low_threshold").value)
        rpm_high_threshold = float(self.get_parameter("rpm_high_threshold").value)
        steering_threshold = float(self.get_parameter("steering_angle_threshold").value)

        speed = float(vehicle["speed"])
        fuel = float(vehicle["fuel"])
        rpm = float(vehicle["rpm"])
        steering_angle = abs(float(vehicle["steering_angle"]))

        score = 0.0
        reasons: list[str] = []

        if bool(vehicle["warning"]):
            score += 0.35
            reasons.append("vehicle warning active")

        if fuel < fuel_low_threshold:
            score += 0.25
            reasons.append("low fuel")

        if speed > speed_limit:
            score += clamp((speed - speed_limit) / max(speed_limit, 1.0), 0.05, 0.35)
            reasons.append("speed above configured limit")

        if rpm > rpm_high_threshold:
            score += 0.20
            reasons.append("high rpm")

        if bool(vehicle["hazard"]):
            score += 0.15
            reasons.append("hazard signal active")

        if steering_angle > steering_threshold and speed > 40.0:
            score += 0.20
            reasons.append("large steering angle at speed")

        if bool(vehicle["charging"]) and speed > 1.0:
            score += 0.40
            reasons.append("charging flag active while moving")

        risk_score = round(clamp(score, 0.0, 1.0), 3)
        if risk_score >= 0.66:
            risk_level = "high"
            recommended_action = "slow down and inspect vehicle"
        elif risk_score >= 0.33:
            risk_level = "medium"
            recommended_action = "monitor vehicle"
        else:
            risk_level = "low"
            recommended_action = "continue"

        if not reasons:
            reasons.append("nominal")

        return {
            "risk_score": risk_score,
            "risk_level": risk_level,
            "risk_reasons": reasons,
            "risk_reason": ", ".join(reasons),
            "recommended_action": recommended_action,
        }

    def _decide_adas(self, vehicle: Dict[str, Any], ai_state: Dict[str, Any]) -> Dict[str, Any]:
        speed_limit = float(self.get_parameter("speed_limit").value)
        minimum_safe_fuel = float(self.get_parameter("minimum_safe_fuel").value)
        minimum_safe_range = float(self.get_parameter("minimum_safe_range").value)
        rpm_high_threshold = float(self.get_parameter("rpm_high_threshold").value)
        steering_threshold = float(self.get_parameter("steering_angle_threshold").value)
        lane_departure_offset = float(self.get_parameter("lane_departure_offset_m").value)

        speed = float(vehicle["speed"])
        fuel = float(vehicle["fuel"])
        vehicle_range = float(vehicle["range"])
        rpm = float(vehicle["rpm"])
        steering_angle = abs(float(vehicle["steering_angle"]))
        signed_steering_angle = float(vehicle["steering_angle"])
        gear = str(vehicle["gear"]).upper()
        left_signal = bool(vehicle["left_signal"])
        right_signal = bool(vehicle["right_signal"])

        lane_offset = round(clamp(signed_steering_angle / 45.0 * 0.55, -0.65, 0.65), 3)
        lane_available = gear == "D" and speed >= 5.0
        lane_departure_warning = (
            lane_available
            and abs(lane_offset) >= lane_departure_offset
            and not ((lane_offset < 0.0 and left_signal) or (lane_offset > 0.0 and right_signal))
        )
        left_lane_confidence = 0.0 if not lane_available else round(clamp(0.95 - max(0.0, -lane_offset) * 0.65, 0.45, 0.98), 3)
        right_lane_confidence = 0.0 if not lane_available else round(clamp(0.95 - max(0.0, lane_offset) * 0.65, 0.45, 0.98), 3)

        alerts: list[str] = []
        interventions: list[str] = []
        decision = "maintain_course"
        mode = "monitoring"
        control_authority = "inform"
        driver_message = "Vehicle state nominal"
        cruise_target_speed = min(speed, speed_limit)
        controlled_speed = cruise_target_speed
        speed_command = "hold_speed"
        speed_reason = "within configured limits"
        acceleration_request = "hold"
        emergency_brake = False
        speed_assist = False
        stability_assist = False
        energy_assist = False
        lane_change_direction = "none"
        lane_change_decision = "none"
        lane_change_active = False
        lane_change_reason = "no lane change requested"

        if lane_departure_warning:
            stability_assist = True
            decision = "lane_departure_assist"
            mode = "assist"
            control_authority = "assist"
            driver_message = "Lane departure detected; center vehicle"
            alerts.append("lane departure")
            interventions.append("lane centering request")
            lane_change_decision = "blocked"
            lane_change_reason = "lane departure correction has priority"

        if gear not in {"P", "N"} and speed > speed_limit:
            speed_assist = True
            decision = "speed_limit_assist"
            mode = "assist"
            control_authority = "assist"
            driver_message = "Reduce speed to configured limit"
            alerts.append("overspeed")
            interventions.append("limit throttle request")
            cruise_target_speed = speed_limit
            controlled_speed = speed_limit
            speed_command = "reduce_speed"
            speed_reason = "speed above configured limit"
            acceleration_request = "limit_throttle"

        if steering_angle > steering_threshold and speed > 40.0:
            stability_assist = True
            decision = "stability_assist"
            mode = "assist"
            control_authority = "assist"
            driver_message = "Stabilize steering input"
            alerts.append("aggressive steering at speed")
            interventions.append("stability control request")
            controlled_speed = min(controlled_speed, max(0.0, speed - 8.0))
            speed_command = "smooth_deceleration"
            speed_reason = "large steering angle at speed"
            acceleration_request = "smooth_brake"

        if bool(vehicle["hazard"]):
            decision = "hazard_monitoring"
            mode = "assist" if mode == "monitoring" else mode
            alerts.append("hazard lights active")
            driver_message = "Hazard mode active"
            lane_change_decision = "blocked"
            lane_change_reason = "hazard lights active"

        if bool(vehicle["charging"]) and speed > 1.0:
            emergency_brake = True
            decision = "safe_stop"
            mode = "intervention"
            control_authority = "intervene"
            driver_message = "Charging state active while moving; request safe stop"
            alerts.append("charging while moving")
            interventions.append("emergency brake request")
            controlled_speed = 0.0
            speed_command = "safe_stop"
            speed_reason = "charging flag active while moving"
            acceleration_request = "emergency_brake"
            lane_change_decision = "blocked"
            lane_change_reason = "safe stop requested"

        if bool(vehicle["warning"]) and float(ai_state["risk_score"]) >= 0.66:
            emergency_brake = True
            decision = "emergency_braking"
            mode = "intervention"
            control_authority = "intervene"
            driver_message = "Critical vehicle warning; request controlled braking"
            alerts.append("critical warning")
            interventions.append("controlled braking request")
            controlled_speed = 0.0
            speed_command = "emergency_brake"
            speed_reason = "critical vehicle warning"
            acceleration_request = "emergency_brake"
            lane_change_decision = "blocked"
            lane_change_reason = "critical vehicle warning"

        if fuel <= minimum_safe_fuel or vehicle_range <= minimum_safe_range:
            energy_assist = True
            if mode != "intervention":
                decision = "energy_conservation"
                mode = "assist"
                control_authority = "assist"
            driver_message = "Low energy; plan nearest safe stop or charger"
            alerts.append("low energy")
            interventions.append("energy conservation request")
            controlled_speed = min(controlled_speed, min(speed, 75.0))
            speed_command = "energy_limited_speed"
            speed_reason = "low fuel or range"
            acceleration_request = "eco_limit"

        if rpm > rpm_high_threshold and mode != "intervention":
            decision = "powertrain_protection"
            mode = "assist"
            control_authority = "assist"
            driver_message = "High RPM; smooth acceleration request"
            alerts.append("high rpm")
            interventions.append("smooth acceleration request")
            controlled_speed = min(controlled_speed, max(0.0, speed - 6.0))
            speed_command = "reduce_power"
            speed_reason = "high rpm"
            acceleration_request = "smooth_brake"

        requested_lane_direction = "left" if left_signal and not right_signal else "right" if right_signal and not left_signal else "none"
        if requested_lane_direction != "none" and lane_change_decision != "blocked":
            lane_change_direction = requested_lane_direction
            if not lane_available:
                lane_change_decision = "unavailable"
                lane_change_active = False
                lane_change_reason = "lane assist unavailable"
            elif emergency_brake:
                lane_change_decision = "blocked"
                lane_change_active = False
                lane_change_reason = "emergency braking has priority"
            else:
                lane_change_decision = "approved"
                lane_change_active = True
                lane_change_reason = f"{requested_lane_direction} indicator request accepted"
                decision = f"lane_change_{requested_lane_direction}"
                mode = "assist"
                control_authority = "assist"
                driver_message = f"Lane change {requested_lane_direction} approved"
                alerts.append(f"lane change {requested_lane_direction}")
                interventions.append(f"steer {requested_lane_direction} request")

        controlled_speed = round(clamp(controlled_speed, 0.0, speed_limit), 1)
        lane_shift_cm = 0.0
        if lane_change_active:
            lane_shift_cm = -100.0 if lane_change_direction == "left" else 100.0
        elif lane_departure_warning:
            lane_shift_cm = round(-lane_offset * 100.0, 1)

        steering_visual_deg = round(clamp(signed_steering_angle * 4.0 + lane_shift_cm * 0.18, -140.0, 140.0), 1)
        roll_visual_deg = round(clamp(-signed_steering_angle * 0.16, -7.0, 7.0), 2)

        return {
            "mode": mode,
            "decision": decision,
            "control_authority": control_authority,
            "driver_message": driver_message,
            "alerts": alerts or ["none"],
            "interventions": interventions or ["none"],
            "emergency_brake": emergency_brake,
            "speed_assist": speed_assist,
            "stability_assist": stability_assist,
            "energy_assist": energy_assist,
            "speed_control": {
                "command": speed_command,
                "current_speed": round(speed, 1),
                "target_speed": round(cruise_target_speed, 1),
                "controlled_speed": controlled_speed,
                "speed_limit": round(speed_limit, 1),
                "acceleration_request": acceleration_request,
                "reason": speed_reason,
            },
            "lane_change": {
                "decision": lane_change_decision,
                "direction": lane_change_direction,
                "active": lane_change_active,
                "requested": requested_lane_direction != "none",
                "reason": lane_change_reason,
            },
            "model_animation": {
                "steering_visual_deg": steering_visual_deg,
                "roll_visual_deg": roll_visual_deg,
                "lane_shift_cm": lane_shift_cm,
                "road_flow_active": gear == "D" and speed > 0.5,
            },
            "adaptive_cruise": {
                "available": gear == "D" and not emergency_brake,
                "target_speed": round(cruise_target_speed, 1),
                "speed_limit": round(speed_limit, 1),
            },
            "lane_detection": {
                "available": lane_available,
                "offset_m": lane_offset,
                "departure_warning": lane_departure_warning,
                "left_confidence": left_lane_confidence,
                "right_confidence": right_lane_confidence,
                "source": "simulated_from_vehicle_dynamics",
            },
            "lane_keep_assist": {
                "available": lane_available and not emergency_brake,
                "active": lane_departure_warning,
                "reason": "lane detection is simulated until a camera perception node is connected",
            },
        }


def main(args: Optional[list[str]] = None) -> None:
    rclpy.init(args=args)
    node = AiRiskNode()
    try:
        rclpy.spin(node)
    finally:
        node.destroy_node()
        rclpy.shutdown()


if __name__ == "__main__":
    main()
