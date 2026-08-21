from launch import LaunchDescription
from launch.substitutions import PathJoinSubstitution
from launch_ros.actions import Node
from launch_ros.substitutions import FindPackageShare


def generate_launch_description():
    can_config = PathJoinSubstitution(
        [FindPackageShare("vehicle_can_bridge"), "config", "can_bridge.yaml"]
    )
    ai_config = PathJoinSubstitution(
        [FindPackageShare("vehicle_ai_nodes"), "config", "ai_risk.yaml"]
    )
    mqtt_config = PathJoinSubstitution(
        [FindPackageShare("ros_mqtt_bridge"), "config", "mqtt_bridge.yaml"]
    )

    return LaunchDescription(
        [
            Node(
                package="vehicle_can_bridge",
                executable="can_bridge_node",
                name="can_bridge_node",
                output="screen",
                parameters=[can_config],
            ),
            Node(
                package="vehicle_ai_nodes",
                executable="ai_risk_node",
                name="ai_risk_node",
                output="screen",
                parameters=[ai_config],
            ),
            Node(
                package="ros_mqtt_bridge",
                executable="ros_to_mqtt_node",
                name="ros_to_mqtt_node",
                output="screen",
                parameters=[mqtt_config],
            ),
        ]
    )
