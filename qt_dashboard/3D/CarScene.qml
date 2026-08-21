import QtQuick
import QtQuick3D
import "../assets"

View3D {
    id: root

    property alias carController: controller
    property alias yaw: controller.yaw
    property alias roll: controller.roll

    property bool autoRotate: true
    property real carYaw: controller.yaw
    property real modelScale: 1000.0
    property vector3d modelOffset: Qt.vector3d(0, 0, 0)
    property vector3d modelRotationOffset: Qt.vector3d(0, 0, 0)
    property color backgroundColor: "#eef2f5"
    property color floorColor: "#374151"
    property color keyLightColor: "#ffffff"
    property color fillLightColor: "#d7e2ee"
    property color rimLightColor: "#b8d7ff"
    property real sceneBrightness: controller.lightBrightness
    property real floorYOffset: 0
    property real floorSize: 72
    property bool doorOpen: false
    property bool leftDoorOpen: false
    property bool rightDoorOpen: false

    function rotateLeft() { controller.rotateLeft() }
    function rotateRight() { controller.rotateRight() }
    function resetView() { controller.reset() }

    environment: SceneEnvironment {
        clearColor: root.backgroundColor
        backgroundMode: SceneEnvironment.Color
        antialiasingMode: SceneEnvironment.MSAA
        antialiasingQuality: SceneEnvironment.High
    }

    CarController {
        id: controller
        autoRotate: root.autoRotate
    }

    Node {
        id: sceneRoot

            PerspectiveCamera {
                id: camera
                position: Qt.vector3d(0, 66, 405)
                eulerRotation.x: -9
                clipNear: 1
                clipFar: 5000
            }

        LightController {
            brightness: root.sceneBrightness
            keyColor: root.keyLightColor
            fillColor: root.fillLightColor
            rimColor: root.rimLightColor
        }

        Node {
            id: carStage
            position: Qt.vector3d(0, 0, 0)

            Tesla_roadster_2020 {
                id: carModel

                position: Qt.vector3d(
                    root.modelOffset.x,
                    root.modelOffset.y,
                    root.modelOffset.z
                )

                doorOpen: root.doorOpen
                leftDoorOpen: root.leftDoorOpen
                rightDoorOpen: root.rightDoorOpen

                scale: Qt.vector3d(
                    controller.scale * root.modelScale,
                    controller.scale * root.modelScale,
                    controller.scale * root.modelScale
                )

                eulerRotation: Qt.vector3d(
                    controller.pitch + root.modelRotationOffset.x,
                    controller.yaw + root.modelRotationOffset.y,
                    controller.roll + root.modelRotationOffset.z
                )

                Behavior on eulerRotation {
                    Vector3dAnimation {
                        duration: 260
                        easing.type: Easing.OutCubic
                    }
                }
            }

            Model {
                id: floor
                source: "#Rectangle"

                position: Qt.vector3d(root.modelOffset.x, root.modelOffset.y + root.floorYOffset, root.modelOffset.z)
                eulerRotation.x: -90
                scale: Qt.vector3d(root.floorSize, root.floorSize, 1)

                materials: PrincipledMaterial {
                    baseColor: root.floorColor
                    roughness: 1.0
                    metalness: 0.0
                }
            }
        }
    }
}
