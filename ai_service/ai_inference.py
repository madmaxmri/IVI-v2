from pathlib import Path
import sys


PACKAGE_SRC = Path(__file__).resolve().parents[1] / "ros2_ws" / "src" / "vehicle_ai_nodes"
sys.path.insert(0, str(PACKAGE_SRC))

from vehicle_ai_nodes.ai_risk_node import main


if __name__ == "__main__":
    main()
