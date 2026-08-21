import QtQuick
import Qt5Compat.GraphicalEffects

Item {
    id: root

    property bool booting: true
    property real speed: clusterController.speed
    property real displaySpeed: 0
    property string mode: "eco"

    property real overshoot: 0
    property real velocity: 0

    function speedToAngle(val) {
        return -135 + (val / 180) * 270
    }

    width: 350
    height: 350

    Component.onCompleted: bootAnim.start()

    // ===== REALISTIC NEEDLE PHYSICS =====
    Timer {
        interval: 16
        repeat: true
        running: true

        onTriggered: {
            if (!booting) {

                let delta = speed - displaySpeed

                // Acceleration vs braking
                let stiffness = delta > 0
                        ? (mode === "sport" ? 0.55 : 0.40)
                        : (mode === "sport" ? 0.75 : 0.65)

                let damping = delta > 0 ? 0.65 : 0.55

                // High speed resistance
                let speedFactor = displaySpeed / 180
                stiffness *= (1 - speedFactor * 0.4)

                let force = delta * stiffness
                velocity = (velocity + force) * damping
                displaySpeed += velocity

                // Braking dip
                if (delta < -10) {
                    displaySpeed -= Math.abs(delta) * 0.01
                }

                // Micro vibration
                if (Math.abs(delta) > 5) {
                    overshoot = Math.sin(Date.now() / 40) * 1.5
                } else {
                    overshoot *= 0.8
                }

                displaySpeed = Math.max(0, Math.min(180, displaySpeed))
            }
        }
    }

    // ===== BOOT ANIMATION =====
    NumberAnimation {
        id: bootAnim
        target: root
        property: "displaySpeed"
        from: 0
        to: 180
        duration: 1200
        easing.type: Easing.InOutCubic
        onFinished: returnAnim.start()
    }

    NumberAnimation {
        id: returnAnim
        target: root
        property: "displaySpeed"
        to: speed
        duration: 800
        easing.type: Easing.InOutCubic
        onFinished: {
            booting = false
            displaySpeed = speed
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
        model: 19

        Rectangle {
            property int value: index * 10
            property bool major: value % 20 === 0
            property bool superMajor: value % 60 === 0

            width: superMajor ? 3 : 2
            height: superMajor ? 20 : (major ? 14 : 8)

            color: value >= 120 ? "#ff3b3b" : "#ffffff"
            opacity: major ? 1.0 : 0.6

            anchors.centerIn: parent

            transform: [
                Rotation {
                    angle: speedToAngle(value)
                    origin.x: 1
                    origin.y: 150
                },
                Translate { y: -150 }
            ]
        }
    }

    // ===== LABELS =====
    Repeater {
        model: 10

        Text {
            property int value: index * 20
            property bool major: value % 60 === 0

            text: value
            font.pixelSize: major ? 18 : 14
            font.bold: true

            color: major ? "#ffffff" : "#aaaaaa"
            opacity: major ? 1.0 : 0.6

            anchors.centerIn: parent

            transform: [
                Rotation {
                    angle: -speedToAngle(value)
                },
                Translate { y: -110 },
                Rotation {
                    angle: speedToAngle(value)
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

            var cx = width / 2
            var cy = height / 2
            var r = 150

            function toRad(d) {
                return (d - 90) * Math.PI / 180
            }

            var start = toRad(speedToAngle(0))
            var end = toRad(speedToAngle(displaySpeed + overshoot))

            var grad = ctx.createLinearGradient(0, 0, width, 0)
            grad.addColorStop(0, "#00e676")
            grad.addColorStop(0.5, "#ffeb3b")
            grad.addColorStop(1, "#ff3b3b")

            ctx.beginPath()
            ctx.arc(cx, cy, r, start, end)

            ctx.lineWidth = 6
            ctx.shadowBlur = 15
            ctx.shadowColor = "#00e676"
            ctx.strokeStyle = grad
            ctx.stroke()
        }
    }

    // ===== NEEDLE =====
    Item {
        anchors.fill: parent

        transform: Rotation {
            origin.x: width / 2
            origin.y: height / 2
            angle: speedToAngle(displaySpeed + overshoot)
        }

        Rectangle {
            width: 3
            height: parent.height / 2.2
            anchors.centerIn: parent
            radius: 2

            gradient: Gradient {
                GradientStop { position: 0; color: "#ffffff" }
                GradientStop { position: 0.4; color: mode === "sport" ? "#ff0000" : "#00e676" }
                GradientStop { position: 1; color: "#330000" }
            }

            layer.enabled: true
            layer.effect: DropShadow {
                color: mode === "sport" ? "#ff0000" : "#00e676"
                radius: 10
                samples: 16
            }
        }
    }

    // ===== CENTER HUB =====
    Rectangle {
        width: 28
        height: 28
        radius: 14
        anchors.centerIn: parent

        gradient: Gradient {
            GradientStop { position: 0; color: "#777" }
            GradientStop { position: 1; color: "#222" }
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

    // ===== SPEED TEXT =====
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: parent.height * 0.18

        text: Math.round(displaySpeed)
        font.pixelSize: 36
        font.bold: true
        color: "white"
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.verticalCenter
        anchors.topMargin: 80

        text: "km/h"
        color: "#aaa"
        font.pixelSize: 18
    }

    onDisplaySpeedChanged: canvas.requestPaint()
}

