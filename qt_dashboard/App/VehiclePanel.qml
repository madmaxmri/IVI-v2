import QtQuick
import QtQuick.Layouts

import PlayerController 1.0
import "../Components"
import "../3D"
import "../Theme"

Item {
    id: root

    property int speedValue: clusterController.speed
    property int speedLimit: adasStateManager.speedLimit
    property bool lightsOn: false
    property bool autoDrive: false
    property string units: "mph"
    property real carRotationZ: 0
    property bool rosOnlyMode: rosDashboardClient.enabled
    readonly property real displayedCarRotationZ: rosOnlyMode
            ? adasStateManager.modelYaw
            : carRotationZ

    Rectangle {
        anchors.fill: parent
        radius: 18
        color: Styles.panel
        border.color: Styles.line
        border.width: 1
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 12

        // Top row: battery + range like reference
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            BatteryBar { id: battery }

            Text {
                text: `${(battery.percent * 2.52).toFixed(0)} miles`
                color: Styles.text
                font.pixelSize: 12
                font.weight: 800
                Layout.alignment: Qt.AlignVCenter
            }

            Item { Layout.fillWidth: true }

            VolumeControl {
                Layout.fillWidth: false
                Layout.minimumWidth: 76
                Layout.preferredWidth: 76
                Layout.maximumWidth: 76
                Layout.preferredHeight: 20
                Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
                iconSource: "qrc:/assets/icons/Volume Icon.svg"
                value: PlayerController.systemVolume
                foregroundColor: Styles.text
                mutedColor: Styles.textMuted
                trackColor: Styles.line
                onChanged: function(next) { PlayerController.systemVolume = next }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: 18
            color: Styles.panel
            border.color: Styles.line
            border.width: 1
            clip: true

            // 3D model background (so it's always visible)
            CarScene {
                id: vehicleCarScene
                anchors.fill: parent
                anchors.leftMargin: 40
                anchors.rightMargin: 40
                anchors.topMargin: 8
                anchors.bottomMargin: 80
                opacity: 0.95
                autoRotate: false
                yaw: root.displayedCarRotationZ
                modelScale: 1.14
                modelOffset: Qt.vector3d(0, -4, 0)
                modelRotationOffset: Qt.vector3d(
                    6,
                    0,
                    root.rosOnlyMode ? adasStateManager.modelRoll : 0
                )
                floorYOffset: 0
                floorSize: 84
                backgroundColor: Styles.dark ? "#111821" : "#edf2f6"
                floorColor: Styles.dark ? "#070b12" : "#374151"
                keyLightColor: Styles.dark ? "#eef5ff" : "#f8fbff"
                fillLightColor: Styles.dark ? "#72849a" : "#c2ceda"
                rimLightColor: Styles.dark ? "#8fb9ff" : "#a8caff"
                sceneBrightness: Styles.dark ? 34 : 30
                leftDoorOpen: clusterController.leftDoorOpen
                rightDoorOpen: clusterController.rightDoorOpen
            }

            // Speed + limit
            Column {
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.rightMargin: 14
                anchors.topMargin: 14
                spacing: 6

                Text {
                    text: `${root.speedValue}`
                    color: Styles.text
                    font.pixelSize: 42
                    font.weight: 900
                    horizontalAlignment: Text.AlignRight
                }
                Text {
                    text: root.units
                    color: Styles.textMuted
                    font.pixelSize: 12
                    font.weight: 600
                    horizontalAlignment: Text.AlignRight
                }

                Rectangle {
                    width: 54
                    height: 54
                    radius: 27
                    color: Styles.panelAlt
                    border.color: Styles.line
                    border.width: 1
                    anchors.right: parent.right

                    Column {
                        anchors.centerIn: parent
                        spacing: 0
                        Text { text: "Max"; color: Styles.textMuted; font.pixelSize: 10; horizontalAlignment: Text.AlignHCenter; width: parent.width }
                        Text { text: `${root.speedLimit}`; color: Styles.text; font.pixelSize: 16; font.weight: 800; horizontalAlignment: Text.AlignHCenter; width: parent.width }
                    }
                }
            }

            // Top-down "car" placeholder with turn indicators.
            Canvas {
                id: carCanvas
                visible: false
                width: Math.min(parent.width, parent.height) * 0.55
                height: Math.min(parent.width, parent.height) * 0.72
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.verticalCenter: parent.verticalCenter
                onPaint: {
                    const ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);

                    const w = width, h = height;
                    const cx = w * 0.48, cy = h * 0.55;
                    const carW = Math.min(w, h) * 0.34;
                    const carH = Math.min(w, h) * 0.62;
                    const r = 16;

                    // Car body
                    ctx.fillStyle = "rgba(235,235,238,0.95)";
                    ctx.strokeStyle = "rgba(0,0,0,0.25)";
                    ctx.lineWidth = 2;
                    ctx.beginPath();
                    roundedRect(ctx, cx - carW/2, cy - carH/2, carW, carH, r);
                    ctx.fill();
                    ctx.stroke();

                    // Glass
                    ctx.fillStyle = "rgba(40,45,50,0.9)";
                    ctx.beginPath();
                    roundedRect(ctx, cx - carW*0.28, cy - carH*0.22, carW*0.56, carH*0.44, 10);
                    ctx.fill();

                    // Indicator arcs
                    const leftOn = clusterController.leftSignal;
                    const rightOn = clusterController.rightSignal;
                    const hazard = clusterController.hazard;

                    ctx.lineWidth = 10;
                    ctx.lineCap = "round";
                    if (leftOn || hazard) {
                        ctx.strokeStyle = "rgba(0,255,204,0.65)";
                        ctx.beginPath();
                        ctx.arc(cx - carW*0.55, cy, carH*0.38, -1.1, 1.1);
                        ctx.stroke();
                    }
                    if (rightOn || hazard) {
                        ctx.strokeStyle = "rgba(255,188,66,0.60)";
                        ctx.beginPath();
                        ctx.arc(cx + carW*0.55, cy, carH*0.38, Math.PI-1.1, Math.PI+1.1);
                        ctx.stroke();
                    }
                }

                function roundedRect(ctx, x, y, w, h, r) {
                    ctx.moveTo(x + r, y);
                    ctx.arcTo(x + w, y, x + w, y + h, r);
                    ctx.arcTo(x + w, y + h, x, y + h, r);
                    ctx.arcTo(x, y + h, x, y, r);
                    ctx.arcTo(x, y, x + w, y, r);
                    ctx.closePath();
                }
            }

            Timer {
                interval: 250
                running: true
                repeat: true
                onTriggered: carCanvas.requestPaint()
            }

            // Side actions
            Column {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: 12
                spacing: 10
                opacity: root.rosOnlyMode ? 0.55 : 1

                TileButton {
                    width: 76
                    height: 62
                    iconSource: Styles.iconPath("Car Settings Icon.svg")
                    title: "Auto"
                    subtitle: "Drive"
                    checked: root.autoDrive
                    enabled: !root.rosOnlyMode
                    onClicked: root.autoDrive = checked
                }
                TileButton {
                    width: 76
                    height: 62
                    iconSource: Styles.iconPath("Power Icon.svg")
                    title: "Lights"
                    checked: root.lightsOn
                    enabled: !root.rosOnlyMode
                    onClicked: root.lightsOn = checked
                }
                TileButton {
                    width: 76
                    height: 62
                    iconSource: Styles.iconPath("BatteryIcon.svg")
                    title: "Charge"
                    checked: clusterController.charging
                    enabled: !root.rosOnlyMode
                    onClicked: clusterController.toggleCharging()
                }
                TileButton {
                    width: 76
                    height: 62
                    iconSource: Styles.iconPath("lock.svg")
                    title: "L Door"
                    checked: clusterController.leftDoorOpen
                    enabled: !root.rosOnlyMode
                    onClicked: clusterController.toggleLeftDoorOpen()
                }
            }

            Column {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.rightMargin: 12
                spacing: 10
                opacity: root.rosOnlyMode ? 0.55 : 1

                TileButton {
                    width: 76
                    height: 62
                    iconSource: Styles.iconPath("lock.svg")
                    title: "R Door"
                    checked: clusterController.rightDoorOpen
                    enabled: !root.rosOnlyMode
                    onClicked: clusterController.toggleRightDoorOpen()
                }
                TileButton {
                    width: 76
                    height: 62
                    title: "Left"
                    checked: clusterController.leftSignal
                    enabled: !root.rosOnlyMode
                    onClicked: clusterController.toggleLeftSignal()
                }
                TileButton {
                    width: 76
                    height: 62
                    title: "Hazard"
                    checked: clusterController.hazard
                    enabled: !root.rosOnlyMode
                    onClicked: clusterController.toggleHazard()
                }
                TileButton {
                    width: 76
                    height: 62
                    title: "Right"
                    checked: clusterController.rightSignal
                    enabled: !root.rosOnlyMode
                    onClicked: clusterController.toggleRightSignal()
                }
            }

            Item {
                id: rotationController
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 34
                width: Math.min(parent.width * 0.72, 420)
                height: 96

                property real minAngle: -140
                property real maxAngle: 140
                property real normalized: (root.displayedCarRotationZ - minAngle) / (maxAngle - minAngle)

                Canvas {
                    id: arcCanvas
                    anchors.fill: parent
                    onPaint: {
                        var ctx = getContext("2d")
                        ctx.clearRect(0, 0, width, height)
                        var cx = width / 2
                        var cy = height * 1.28
                        var rx = width * 0.48
                        var ry = height * 1.04

                        ctx.strokeStyle = "#c9ccd1"
                        ctx.lineWidth = 2
                        ctx.beginPath()
                        for (var i = 0; i <= 100; ++i) {
                            var t = Math.PI + (Math.PI * i / 100)
                            var x = cx + Math.cos(t) * rx
                            var y = cy + Math.sin(t) * ry
                            if (i === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y)
                        }
                        ctx.stroke()

                        ctx.fillStyle = Styles.panel
                        ctx.strokeStyle = "#aeb2b8"
                        ctx.lineWidth = 1
                        for (var j = 0; j <= 4; ++j) {
                            var mt = Math.PI + Math.PI * j / 4
                            var mx = cx + Math.cos(mt) * rx
                            var my = cy + Math.sin(mt) * ry
                            ctx.beginPath()
                            ctx.arc(mx, my, j === 2 ? 7 : 3, 0, Math.PI * 2)
                            ctx.fill()
                            ctx.stroke()
                        }
                    }
                }

                Text { text: "LEFT"; anchors.left: parent.left; anchors.bottom: parent.bottom; color: Styles.textMuted; font.pixelSize: 10; font.weight: Font.Bold }
                Text { text: "FRONT"; anchors.horizontalCenter: parent.horizontalCenter; anchors.bottom: parent.bottom; color: Styles.textMuted; font.pixelSize: 10; font.weight: Font.Bold }
                Text { text: "RIGHT"; anchors.right: parent.right; anchors.bottom: parent.bottom; color: Styles.textMuted; font.pixelSize: 10; font.weight: Font.Bold }

                Rectangle {
                    id: arcHandle
                    width: 18
                    height: 18
                    radius: 9
                    color: Styles.text
                    border.color: Styles.panel
                    border.width: 3
                    x: {
                        var t = Math.PI + Math.PI * rotationController.normalized
                        return rotationController.width / 2 + Math.cos(t) * rotationController.width * 0.48 - width / 2
                    }
                    y: {
                        var t = Math.PI + Math.PI * rotationController.normalized
                        return rotationController.height * 1.28 + Math.sin(t) * rotationController.height * 1.04 - height / 2
                    }

                    Behavior on x { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                    Behavior on y { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                }

                MouseArea {
                    anchors.fill: parent
                    enabled: !root.rosOnlyMode
                    cursorShape: Qt.PointingHandCursor
                    onPressed: function(mouse) { updateRotation(mouse.x) }
                    onPositionChanged: function(mouse) { if (pressed) updateRotation(mouse.x) }
                    function updateRotation(localX) {
                        var ratio = Math.max(0, Math.min(1, localX / width))
                        root.carRotationZ = rotationController.minAngle + ratio * (rotationController.maxAngle - rotationController.minAngle)
                    }
                }

                Component.onCompleted: arcCanvas.requestPaint()
                onWidthChanged: arcCanvas.requestPaint()
                onHeightChanged: arcCanvas.requestPaint()
            }

            // PRND strip at bottom like reference
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 12
                spacing: 16

                Repeater {
                    model: ["P","R","N","D","M"]
                    delegate: Text {
                        id: gearText
                        required property string modelData
                        text: modelData
                        color: (clusterController.gear === modelData) ? Styles.text : Styles.textMuted
                        font.pixelSize: 12
                        font.weight: (clusterController.gear === modelData) ? 900 : 700
                        MouseArea {
                            anchors.fill: parent
                            enabled: !root.rosOnlyMode
                            cursorShape: Qt.PointingHandCursor
                            onClicked: clusterController.setGear(gearText.modelData)
                        }
                    }
                }
            }
        }
    }
}
