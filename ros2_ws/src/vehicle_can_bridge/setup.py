from glob import glob
from setuptools import setup

package_name = "vehicle_can_bridge"

setup(
    name=package_name,
    version="0.1.0",
    packages=[package_name],
    data_files=[
        ("share/ament_index/resource_index/packages", [f"resource/{package_name}"]),
        (f"share/{package_name}", ["package.xml"]),
        (f"share/{package_name}/config", glob("config/*.yaml")),
    ],
    install_requires=["setuptools"],
    zip_safe=True,
    maintainer="Vehicle ADAS Team",
    maintainer_email="maintainer@example.com",
    description="CAN and SocketCAN bridge for vehicle state.",
    license="MIT",
    entry_points={
        "console_scripts": [
            "can_bridge_node = vehicle_can_bridge.can_bridge_node:main",
        ],
    },
)
