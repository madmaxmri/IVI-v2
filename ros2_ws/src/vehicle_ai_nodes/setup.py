from glob import glob
from setuptools import setup

package_name = "vehicle_ai_nodes"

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
    description="AI, ADAS, perception, and sensor-fusion decision nodes.",
    license="MIT",
    entry_points={
        "console_scripts": [
            "ai_risk_node = vehicle_ai_nodes.ai_risk_node:main",
        ],
    },
)
