import QtQuick
import Qt5Compat.GraphicalEffects

Item {
    id: root

    property bool booting: true
    property real rpm: clusterController.rpm
    property real displayRpm: 0
    property string mode: "eco"

    property real overshoot: 0
    property real lastRpm: 0
    property real velocity: 0

    property real shiftDrop: 0
    property real shiftVelocity: 0
    property string lastGear: clusterController.gear

    function rpmToAngle(val) {
        return -135 + (val / 8000) * 270
    }

    Connections {
        target: clusterController

        function onGearChanged() {

            let newGear = clusterController.gear

            // Only simulate shifts inside DRIVE
            if (lastGear === "D" && newGear === "D") {

                let delta = rpm - displayRpm
                let rpmFactor = displayRpm / 8000
                let baseDrop = Math.min(1400,
                                        Math.abs(delta) * (0.5 + rpmFactor))

                if (delta > 0) {
                    // UPSHIFT → RPM drop
                    shiftDrop = -baseDrop
                } else {
                    // DOWNSHIFT → rev match blip
                    shiftDrop = baseDrop * 0.6
                }
            } else {
                // Gear change like P → D (no RPM kick)
                shiftDrop *= 0.3
            }

            lastGear = newGear
            microShake.start()
        }
    }

    width: 350
    height: 350

    // ===== BOOT ANIMATION =====
    Component.onCompleted: bootAnim.start()

    // ===== INERTIA + BOUNCE + BRAKING LAG =====
    Timer {
        id: inertiaTimer
        interval: 16 // ~60 FPS
        repeat: true
        running: true
        onTriggered: {
            if (!booting) {
                let target = rpm
                let stiffness = mode === "sport" ? 0.6 : 0.45
                let damping = mode === "sport" ? 0.5 : 0.6
                let force = (rpm - displayRpm) * stiffness
                velocity = (velocity + force) * damping
                displayRpm += velocity

                if (displayRpm > 7200) {
                    overshoot = Math.sin(Date.now() / 25) * 180
                } else {
                    overshoot *= 0.8
                }

                displayRpm = Math.max(0, Math.min(8000, displayRpm))
                lastRpm = rpm
            }
        }
    }

    Timer {
        interval: 16
        running: true
        repeat: true

        onTriggered: {
            // smooth spring-back effect
            shiftVelocity += (0 - shiftDrop) * 0.35 // stronger spring
            shiftVelocity *= 0.65 // less damping
            shiftDrop += shiftVelocity
        }
    }

    SequentialAnimation {
        id: microShake

        NumberAnimation {
            target: root
            property: "x"
            to: root.x - 2
            duration: 30
        }
        NumberAnimation {
            target: root
            property: "x"
            to: root.x + 2
            duration: 30
        }
        NumberAnimation {
            target: root
            property: "x"
            to: root.x
            duration: 30
        }
    }

    NumberAnimation {
        id: bootAnim
        target: root
        property: "displayRpm"
        from: 0
        to: 8000
        duration: 1200
        easing.type: Easing.InOutCubic
        onFinished: returnAnim.start()
    }

    NumberAnimation {
        id: returnAnim
        target: root
        property: "displayRpm"
        to: rpm
        duration: 800
        easing.type: Easing.InOutCubic
        onFinished: {
            booting = false
            displayRpm = rpm
        }
    }

    // ===== BACKGROUND =====
    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: mode === "sport" ? "#1a0000" : "#121212"
        border.color: "#666"
        border.width: 2
    }

    // ===== TICKS =====
    Repeater {
        model: 17 // 0 → 8000 step 500

        Rectangle {
            property int value: index * 500
            property bool major: value % 1000 === 0 // every 1000 RPM
            property bool superMajor: value % 2000 === 0 // every 2000 RPM

            width: superMajor ? 3 : 2
            height: superMajor ? 15 : (major ? 12 : 8)

            color: value >= 6000 ? "#ff3b3b" : "#ffffff"

            anchors.centerIn: parent

            transform: [
                Rotation {
                    angle: rpmToAngle(index * 500)
                    origin.x: 1
                    origin.y: 150
                },
                Translate {
                    y: -150
                }
            ]
        }
    }

    // ===== LABELS =====
    Repeater {
        model: 9 // 0 → 8000 step 1000

        Text {
            property int value: index * 1000
            property int displayVal: value / 1000
            property bool major: displayVal % 2 === 0

            text: displayVal // show 0,1,2,3... (x1000)
            font.pixelSize: major ? 18 : 14

            color: major ? "#ffffff" : "#aaaaaa"
            opacity: major ? 1.0 : 0.6
            font.bold: true

            anchors.centerIn: parent

            transform: [
                Rotation {
                    angle: -rpmToAngle(value)
                    origin.x: 0
                    origin.y: 0
                },
                Translate {
                    y: -110
                },
                Rotation {
                    angle: rpmToAngle(value)
                }
            ]
        }
    }

    // ===== ARC =====
    Canvas {
        id: canvas
        anchors.fill: parent

        onPaint: {
            var ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)

            var centerX = width / 2
            var centerY = height / 2
            var radius = 150

            function toCanvasAngle(deg) {
                return (deg - 90) * Math.PI / 180
            }

            var startAngle = toCanvasAngle(rpmToAngle(0))
            var endAngle = toCanvasAngle(rpmToAngle(displayRpm + overshoot))
            var grad = ctx.createLinearGradient(0, 0, width, 0)
            grad.addColorStop(0, "#00e676")
            grad.addColorStop(0.5, "#ffeb3b")
            grad.addColorStop(1, "#ff3b3b")

            ctx.beginPath()
            ctx.arc(centerX, centerY, radius, startAngle, endAngle, false)

            ctx.lineWidth = 6
            ctx.shadowBlur = 15
            ctx.shadowColor = "#00e676"
            ctx.strokeStyle = grad
            ctx.stroke()
        }
    }

    // ===== NEEDLE =====
    Item {
        id: needleSystem
        anchors.fill: parent

        transform: Rotation {
            id: needleRotation
            origin.x: width / 2
            origin.y: height / 2
            angle: rpmToAngle(displayRpm + overshoot + shiftDrop)
        }

        // MAIN NEEDLE (BMW thin style)
        Rectangle {
            width: 3
            height: parent.height * 0.42
            anchors.centerIn: parent
            radius: 2

            gradient: Gradient {
                GradientStop {
                    position: 0
                    color: "#ffffff"
                }
                GradientStop {
                    position: 0.4
                    color: mode === "sport" ? "#ff3b3b" : "#00e676"
                }
                GradientStop {
                    position: 1
                    color: "#330000"
                }
            }

            layer.enabled: true
            layer.effect: DropShadow {
                color: mode === "sport" ? "#ff3b3b" : "#00e676"
                radius: 10
                samples: 16
            }
        }

        Rectangle {
            width: 2
            height: parent.height / 5
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            y: parent.height / 2
            color: "#888"
            opacity: 0.5
        }
    }

    // ===== CENTER TEXT =====
    Rectangle {
        width: 28
        height: 28
        radius: 14
        anchors.centerIn: parent
        gradient: Gradient {
            GradientStop {
                position: 0
                color: "#777"
            }
            GradientStop {
                position: 1
                color: "#222"
            }
        }
        border.color: "#aaa"
        border.width: 1
        Rectangle {
            width: 12
            height: 12
            radius: 6
            anchors.centerIn: parent
            color: "#111"
        }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: parent.height * 0.18
        text: Math.round(displayRpm / 1000)
        font.pixelSize: 36
        font.bold: true
        color: "white"
    }
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.verticalCenter
        anchors.topMargin: 80
        text: "RPM"
        color: "#aaa"
        font.pixelSize: 18
    }

    // ===== SMOOTHING =====
    onRpmChanged: {

    }

    onDisplayRpmChanged: {
        canvas.requestPaint()
    }
}
