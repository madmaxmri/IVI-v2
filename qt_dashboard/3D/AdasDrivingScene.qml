import QtQuick
import QtQuick3D

pragma ComponentBehavior: Bound

View3D {
    id: root

    property bool dark: false
    property int speedValue: 0
    property int speedLimit: 70
    property bool laneKeepingAvailable: true
    property bool laneChangeActive: false
    property string laneChangeDirection: "none"
    property bool leftBlindSpotWarning: false
    property bool rightBlindSpotWarning: false
    property int leadVehicleDistance: 42
    property real laneOffsetCm: 0
    property real modelYawDeg: 0
    property real modelRollDeg: 0
    property string safetyAlert: "No active ADAS alerts"
    property bool rosOnlyMode: false

    readonly property real laneWidth: 62
    readonly property real roadFrontZ: 420
    readonly property real roadBackZ: -650
    readonly property real egoLaneX: laneChangeActive
            ? (laneChangeDirection === "left" ? -laneWidth : (laneChangeDirection === "right" ? laneWidth : 0))
            : Math.max(-24, Math.min(24, -laneOffsetCm * 0.72))
    readonly property real selectedLaneX: laneChangeActive ? egoLaneX : 0
    readonly property color sceneBackground: dark ? "#06111a" : "#eef3f7"
    readonly property color roadColor: dark ? "#111a23" : "#111418"
    readonly property color shoulderColor: dark ? "#0b141d" : "#252b32"
    readonly property color laneColor: dark ? "#f5f7fa" : "#ffffff"
    readonly property color detectedLaneColor: laneKeepingAvailable ? "#45f1dc" : "#ef4444"
    readonly property color routeFillColor: laneChangeActive ? "#2f80ed" : "#7bb8ff"

    environment: SceneEnvironment {
        clearColor: root.sceneBackground
        backgroundMode: SceneEnvironment.Color
        antialiasingMode: SceneEnvironment.MSAA
        antialiasingQuality: SceneEnvironment.High
    }

    PerspectiveCamera {
        id: camera
        position: Qt.vector3d(0, 124, 330)
        eulerRotation.x: -47
        clipNear: 1
        clipFar: 2200
    }

    DirectionalLight {
        eulerRotation.x: -42
        eulerRotation.y: 28
        brightness: root.dark ? 42 : 52
        castsShadow: true
        shadowFactor: 18
    }

    DirectionalLight {
        eulerRotation.x: -18
        eulerRotation.y: -145
        brightness: root.dark ? 12 : 16
        color: "#b9d8ff"
    }

    PointLight {
        position: Qt.vector3d(0, 95, 180)
        brightness: root.dark ? 34 : 24
        color: root.dark ? "#7dd3fc" : "#ffffff"
        quadraticFade: 0.002
    }

    Node {
        id: sceneRoot

        Model {
            id: farGround
            source: "#Cube"
            position: Qt.vector3d(0, -8, -115)
            scale: Qt.vector3d(5.8, 0.025, 11.2)
            materials: PrincipledMaterial {
                baseColor: root.shoulderColor
                roughness: 1.0
            }
        }

        Model {
            id: road
            source: "#Cube"
            position: Qt.vector3d(0, -5.5, -115)
            scale: Qt.vector3d(2.44, 0.026, 10.95)
            materials: PrincipledMaterial {
                baseColor: root.roadColor
                roughness: 1.0
            }
        }

        Model {
            id: selectedLaneFill
            source: "#Cube"
            position: Qt.vector3d(root.selectedLaneX, -2.8, -95)
            scale: Qt.vector3d(0.52, 0.012, 7.85)
            materials: PrincipledMaterial {
                baseColor: root.routeFillColor
                alphaMode: PrincipledMaterial.Blend
                opacity: root.laneKeepingAvailable ? 0.32 : 0.16
                emissiveFactor: Qt.vector3d(0.0, 0.12, 0.24)
                roughness: 0.65
            }

            Behavior on position {
                Vector3dAnimation { duration: 720; easing.type: Easing.InOutCubic }
            }
        }

        Repeater3D {
            model: [-124, 124]

            delegate: Model {
                required property real modelData

                source: "#Cube"
                position: Qt.vector3d(modelData, -2.3, -115)
                scale: Qt.vector3d(0.030, 0.018, 10.55)
                materials: PrincipledMaterial {
                    baseColor: root.dark ? "#dbeafe" : "#ffffff"
                    alphaMode: PrincipledMaterial.Blend
                    opacity: root.dark ? 0.82 : 0.92
                    roughness: 0.7
                }
            }
        }

        Repeater3D {
            model: [-31, 31]

            delegate: Model {
                required property real modelData

                source: "#Cube"
                position: Qt.vector3d(modelData, -1.8, -95)
                scale: Qt.vector3d(0.024, 0.014, 8.40)
                materials: PrincipledMaterial {
                    baseColor: root.detectedLaneColor
                    alphaMode: PrincipledMaterial.Blend
                    opacity: root.laneKeepingAvailable ? 0.92 : 0.74
                    emissiveFactor: Qt.vector3d(root.detectedLaneColor.r * 0.34,
                                                root.detectedLaneColor.g * 0.34,
                                                root.detectedLaneColor.b * 0.34)
                    roughness: 0.45
                }
            }
        }

        Repeater3D {
            model: [-93, 93]

            delegate: Model {
                required property real modelData

                source: "#Cube"
                position: Qt.vector3d(modelData, -2.0, -115)
                scale: Qt.vector3d(0.022, 0.014, 10.20)
                materials: PrincipledMaterial {
                    baseColor: root.dark ? "#718096" : "#eef4f8"
                    alphaMode: PrincipledMaterial.Blend
                    opacity: root.dark ? 0.48 : 0.78
                    roughness: 0.7
                }
            }
        }

        Repeater3D {
            model: 15

            delegate: Model {
                required property int index

                source: "#Cube"
                position: Qt.vector3d(0, -1.1, root.roadFrontZ - 16 - index * 58 + roadFlow.offset)
                scale: Qt.vector3d(0.030, 0.012, 0.22)
                materials: PrincipledMaterial {
                    baseColor: root.laneColor
                    alphaMode: PrincipledMaterial.Blend
                    opacity: root.dark ? 0.82 : 0.95
                    roughness: 0.75
                }
            }
        }

        Model {
            id: laneChangePath
            visible: root.laneChangeActive
            source: "#Cube"
            position: Qt.vector3d(root.egoLaneX / 2, 0.2, 82)
            eulerRotation.y: root.laneChangeDirection === "left" ? -13 : 13
            scale: Qt.vector3d(0.070, 0.018, 1.45)
            materials: PrincipledMaterial {
                baseColor: "#2f80ed"
                alphaMode: PrincipledMaterial.Blend
                opacity: 0.54
                emissiveFactor: Qt.vector3d(0.02, 0.18, 0.48)
            }

            Behavior on position {
                Vector3dAnimation { duration: 720; easing.type: Easing.InOutCubic }
            }
        }

        VehicleBox {
            id: leadVehicle
            visible: !root.rosOnlyMode || root.leadVehicleDistance > 0
            laneX: 0
            zPos: -Math.max(120, Math.min(310, root.leadVehicleDistance * 4.0))
            bodyColor: root.leadVehicleDistance < 26 ? "#ef4444" : (root.dark ? "#e5e7eb" : "#ffffff")
            glassColor: root.dark ? "#8ea4ba" : "#cfd8e3"
            outlineColor: root.leadVehicleDistance < 26 ? "#fecaca" : "#95a3b6"
            widthScale: 42
            depthScale: 66
            heightScale: 15
        }

        VehicleBox {
            visible: !root.rosOnlyMode || root.leftBlindSpotWarning
            laneX: -root.laneWidth
            zPos: 34 + sideMotion.leftZ
            bodyColor: root.leftBlindSpotWarning ? "#ef4444" : (root.dark ? "#9aa4b2" : "#d4d9df")
            glassColor: root.dark ? "#5d6a79" : "#9aa8b8"
            outlineColor: root.leftBlindSpotWarning ? "#fecaca" : "#6b7280"
            warning: root.leftBlindSpotWarning
            widthScale: 40
            depthScale: 62
            heightScale: 15
        }

        VehicleBox {
            visible: !root.rosOnlyMode || root.rightBlindSpotWarning
            laneX: root.laneWidth
            zPos: 96 + sideMotion.rightZ
            bodyColor: root.rightBlindSpotWarning ? "#ef4444" : (root.dark ? "#b7bfca" : "#edf0f4")
            glassColor: root.dark ? "#596779" : "#9aa8b8"
            outlineColor: root.rightBlindSpotWarning ? "#fecaca" : "#6b7280"
            warning: root.rightBlindSpotWarning
            widthScale: 40
            depthScale: 62
            heightScale: 15
        }

        VehicleBox {
            visible: !root.rosOnlyMode
            laneX: root.laneWidth
            zPos: -270 + sideMotion.farRightZ
            bodyColor: root.dark ? "#6f7b8a" : "#c8ced6"
            glassColor: root.dark ? "#3f4a59" : "#9aa8b8"
            outlineColor: "#64748b"
            widthScale: 34
            depthScale: 54
            heightScale: 13
        }

        VehicleBox {
            visible: !root.rosOnlyMode
            laneX: -root.laneWidth
            zPos: -340 + sideMotion.farLeftZ
            bodyColor: root.dark ? "#778391" : "#dce1e7"
            glassColor: root.dark ? "#465366" : "#a5b0bd"
            outlineColor: "#64748b"
            widthScale: 34
            depthScale: 54
            heightScale: 13
        }

        PedestrianBlock {
            visible: !root.rosOnlyMode
            laneX: -36
            zPos: obstacleMotion.z
            alert: root.safetyAlert !== "No active ADAS alerts"
        }

        Model {
            id: leftBlindSpotVolume
            visible: root.leftBlindSpotWarning
            source: "#Cube"
            position: Qt.vector3d(-root.laneWidth - 7, 1.2, 92)
            scale: Qt.vector3d(0.44, 0.018, 1.55)
            materials: WarningMaterial {}
        }

        Model {
            id: rightBlindSpotVolume
            visible: root.rightBlindSpotWarning
            source: "#Cube"
            position: Qt.vector3d(root.laneWidth + 7, 1.2, 92)
            scale: Qt.vector3d(0.44, 0.018, 1.55)
            materials: WarningMaterial {}
        }

        Node {
            id: egoRig
            position: Qt.vector3d(root.egoLaneX, 5, 222)
            eulerRotation: Qt.vector3d(
                0,
                root.rosOnlyMode
                    ? Math.max(-9, Math.min(9, root.modelYawDeg * 0.06))
                    : (root.laneChangeActive
                        ? (root.laneChangeDirection === "left" ? -6 : 6)
                        : Math.max(-4, Math.min(4, root.laneOffsetCm * 0.08))),
                root.rosOnlyMode ? Math.max(-5, Math.min(5, root.modelRollDeg)) : 0
            )

            Behavior on position {
                Vector3dAnimation { duration: 720; easing.type: Easing.InOutCubic }
            }

            Behavior on eulerRotation {
                Vector3dAnimation { duration: 460; easing.type: Easing.OutCubic }
            }

            Model {
                id: egoShadow
                source: "#Cube"
                position: Qt.vector3d(0, -3.8, 0)
                scale: Qt.vector3d(0.56, 0.008, 0.94)
                materials: PrincipledMaterial {
                    baseColor: "#000000"
                    alphaMode: PrincipledMaterial.Blend
                    opacity: root.dark ? 0.34 : 0.18
                    roughness: 1.0
                }
            }

            Loader3D {
                id: carModel
                source: "qrc:/assets/Tesla_roadster_2020.qml"
                scale: Qt.vector3d(0.24, 0.24, 0.24)
                position: Qt.vector3d(0, -10, 0)
                eulerRotation: Qt.vector3d(0, 180, 0)
            }
        }
    }

    QtObject {
        id: roadFlow
        property real offset

        SequentialAnimation on offset {
            running: root.speedValue > 0
            loops: Animation.Infinite
            NumberAnimation {
                from: 0
                to: 58
                duration: Math.max(360, 1600 - root.speedValue * 7)
                easing.type: Easing.Linear
            }
        }
    }

    QtObject {
        id: sideMotion
        property real leftZ
        property real rightZ
        property real farRightZ
        property real farLeftZ

        SequentialAnimation on leftZ {
            running: !root.rosOnlyMode
            loops: Animation.Infinite
            PropertyAction { value: -210 }
            NumberAnimation { to: 92; duration: 5200; easing.type: Easing.Linear }
            PropertyAction { value: -210 }
        }

        SequentialAnimation on rightZ {
            running: !root.rosOnlyMode
            loops: Animation.Infinite
            PropertyAction { value: -250 }
            PauseAnimation { duration: 900 }
            NumberAnimation { to: 72; duration: 6200; easing.type: Easing.Linear }
            PropertyAction { value: -250 }
        }

        SequentialAnimation on farRightZ {
            running: !root.rosOnlyMode
            loops: Animation.Infinite
            PropertyAction { value: -180 }
            NumberAnimation { to: 130; duration: 7600; easing.type: Easing.Linear }
            PropertyAction { value: -180 }
        }

        SequentialAnimation on farLeftZ {
            running: !root.rosOnlyMode
            loops: Animation.Infinite
            PropertyAction { value: -160 }
            PauseAnimation { duration: 1400 }
            NumberAnimation { to: 120; duration: 8200; easing.type: Easing.Linear }
            PropertyAction { value: -160 }
        }
    }

    QtObject {
        id: obstacleMotion
        property real z

        SequentialAnimation on z {
            running: !root.rosOnlyMode
            loops: Animation.Infinite
            PropertyAction { value: -270 }
            NumberAnimation { to: 118; duration: 6600; easing.type: Easing.Linear }
            PropertyAction { value: -270 }
        }
    }

    component VehicleBox: Node {
        id: box

        property real laneX: 0
        property real zPos: 0
        property color bodyColor: "#d4d9df"
        property color glassColor: "#94a3b8"
        property color outlineColor: "#64748b"
        property bool warning: false
        property real widthScale: 38
        property real heightScale: 14
        property real depthScale: 58

        position: Qt.vector3d(laneX, 0, zPos)

        Behavior on position {
            Vector3dAnimation { duration: 260; easing.type: Easing.OutCubic }
        }

        Model {
            source: "#Cube"
            position: Qt.vector3d(0, box.heightScale * 0.5 + 1.5, 0)
            scale: Qt.vector3d(box.widthScale / 100.0, box.heightScale / 100.0, box.depthScale / 100.0)
            materials: PrincipledMaterial {
                baseColor: box.bodyColor
                metalness: 0.06
                roughness: 0.46
                emissiveFactor: box.warning ? Qt.vector3d(0.16, 0.0, 0.0) : Qt.vector3d(0, 0, 0)
            }
        }

        Model {
            source: "#Cube"
            position: Qt.vector3d(0, box.heightScale + 3.2, -box.depthScale * 0.04)
            scale: Qt.vector3d(box.widthScale / 170.0, box.heightScale / 180.0, box.depthScale / 210.0)
            materials: PrincipledMaterial {
                baseColor: box.glassColor
                alphaMode: PrincipledMaterial.Blend
                opacity: 0.74
                roughness: 0.4
            }
        }

        Model {
            source: "#Cube"
            position: Qt.vector3d(0, 1.2, 0)
            scale: Qt.vector3d((box.widthScale + 8) / 100.0, 0.010, (box.depthScale + 8) / 100.0)
            materials: PrincipledMaterial {
                baseColor: box.warning ? "#ef4444" : box.outlineColor
                alphaMode: PrincipledMaterial.Blend
                opacity: box.warning ? 0.32 : 0.14
                roughness: 1.0
            }
        }
    }

    component PedestrianBlock: Node {
        id: person

        property real laneX: 0
        property real zPos: 0
        property bool alert: false

        position: Qt.vector3d(laneX, 0, zPos)
        eulerRotation.y: 18

        Model {
            source: "#Cube"
            position: Qt.vector3d(0, 11, 0)
            scale: Qt.vector3d(0.12, 0.15, 0.12)
            materials: PrincipledMaterial {
                baseColor: person.alert ? "#ef4444" : "#facc15"
                roughness: 0.75
                emissiveFactor: person.alert ? Qt.vector3d(0.22, 0.02, 0.0) : Qt.vector3d(0.12, 0.08, 0.0)
            }
        }

        Model {
            source: "#Cube"
            position: Qt.vector3d(0, 1.2, 0)
            scale: Qt.vector3d(0.24, 0.010, 0.24)
            materials: PrincipledMaterial {
                baseColor: person.alert ? "#ef4444" : "#f59e0b"
                alphaMode: PrincipledMaterial.Blend
                opacity: 0.28
                roughness: 0.9
            }
        }
    }

    component WarningMaterial: PrincipledMaterial {
        baseColor: "#ef4444"
        alphaMode: PrincipledMaterial.Blend
        opacity: 0.22
        emissiveFactor: Qt.vector3d(0.34, 0.03, 0.02)
        roughness: 0.7
    }
}
