from glob import glob
from setuptools import setup

package_name = "ros_mqtt_bridge"

setup(
    name=package_name,
    version="0.1.0",
    packages=[package_name],
    data_files=[
        ("share/ament_index/resource_index/packages", [f"resource/{package_name}"]),
        (f"share/{package_name}", ["package.xml"]),
        (f"share/{package_name}/config", glob("config/*.yaml")),
        (f"share/{package_name}/launch", glob("launch/*.py")),
    ],
    install_requires=["setuptools", "paho-mqtt", "python-dotenv"],
    zip_safe=True,
    maintainer="Vehicle ADAS Team",
    maintainer_email="maintainer@example.com",
    description="ROS 2 to MQTT bridge for vehicle dashboard state.",
    license="MIT",
    entry_points={
        "console_scripts": [
            "ros_to_mqtt_node = ros_mqtt_bridge.ros_to_mqtt_node:main",
        ],
    },
)
