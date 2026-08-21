import QtQuick
import QtQuick.Layouts
import "../3D"
import "../Theme"

pragma ComponentBehavior: Bound

Item {
    id: root

    property var navigationState: null
    property int speedValue: clusterController.speed
    property int rpmValue: clusterController.rpm
    property int speedLimit: adasStateManager.speedLimit
    property string gearValue: clusterController.gear
    property bool rosOnlyMode: rosDashboardClient.enabled
    property bool rosConnected: rosDashboardClient.connected
    property color bg: Styles.dark ? "#070b10" : "#eef3f7"
    property color panel: Styles.panel
    property color panelAlt: Styles.panelAlt
    property color line: Styles.line
    property color ink: Styles.text
    property color muted: Styles.textMuted
    property color accent: "#2f80ed"
    property color good: "#1f9d74"
    property color warn: "#f59e0b"
    property color danger: "#ef4444"

    function sourceLabel() {
        if (!rosOnlyMode)
            return "SIM"
        return rosConnected ? "ROS LIVE" : "ROS WAIT"
    }

    function sourceColor() {
        if (!rosOnlyMode)
            return muted
        return rosConnected ? good : warn
    }

    function signalLabel() {
        if (clusterController.hazard)
            return "HAZARD"
        if (clusterController.leftSignal && clusterController.rightSignal)
            return "BOTH"
        if (clusterController.leftSignal)
            return "LEFT"
        if (clusterController.rightSignal)
            return "RIGHT"
        return "OFF"
    }

    function notificationText() {
        if (rosOnlyMode && !rosConnected) {
            if (rosDashboardClient.lastError.length > 0)
                return "MQTT: " + rosDashboardClient.lastError
            return "Waiting for MQTT " + rosDashboardClient.brokerHost + ":" + rosDashboardClient.brokerPort
        }
        if (adasStateManager.safetyAlert === "No active ADAS alerts")
            return "No active notifications"
        return adasStateManager.safetyAlert
    }

    function notificationLevel() {
        if (rosOnlyMode && !rosConnected)
            return "warn"
        if (adasStateManager.safetyAlert === "No active ADAS alerts")
            return "ok"
        if (clusterController.warning || adasStateManager.safetyAlert.toLowerCase().indexOf("hazard") >= 0)
            return "danger"
        return "warn"
    }

    function levelColor(level) {
        if (level === "ok")
            return good
        if (level === "danger")
            return danger
        return warn
    }

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 12

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 12

            ColumnLayout {
                Layout.preferredWidth: 410
                Layout.minimumWidth: 360
                Layout.maximumWidth: 430
                Layout.fillHeight: true
                spacing: 12

                Panel {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 226
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 18
                        spacing: 10

                        SectionTitle { textValue: "VEHICLE SPEED" }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10
                            Text {
                                text: root.speedValue
                                color: root.ink
                                font.pixelSize: 92
                                font.weight: 300
                                lineHeight: 0.82
                            }
                            ColumnLayout {
                                Layout.alignment: Qt.AlignBottom
                                Layout.bottomMargin: 14
                                spacing: 4
                                Text { text: "KM/H"; color: root.muted; font.pixelSize: 12; font.weight: Font.Bold }
                                Text { text: "LIMIT " + root.speedLimit; color: root.muted; font.pixelSize: 11; font.weight: Font.DemiBold }
                                Text { text: "CTRL " + adasStateManager.controlledSpeed; color: root.accent; font.pixelSize: 11; font.weight: Font.Bold }
                            }
                        }

                        RpmBar {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 40
                            rpm: root.rpmValue
                        }
                    }
                }

                GridLayout {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 184
                    columns: 2
                    rowSpacing: 12
                    columnSpacing: 12

                    MetricCard {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        label: "Fuel"
                        value: Math.round(clusterController.fuel)
                        unit: "%"
                        active: clusterController.fuel < 20
                    }
                    MetricCard {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        label: "Range"
                        value: Math.round(clusterController.range)
                        unit: "km"
                        active: clusterController.range < 40
                    }
                    MetricCard {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        label: "RPM"
                        value: root.rpmValue
                        unit: ""
                        active: root.rpmValue > 5200
                    }
                    MetricCard {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        label: "Steering"
                        value: Math.round(clusterController.steeringAngle)
                        unit: "deg"
                        active: Math.abs(clusterController.steeringAngle) > 20
                    }
                }

                NotificationCard {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 88
                    title: "SYSTEM NOTICE"
                    message: root.notificationText()
                    level: root.notificationLevel()
                }

                Panel {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 158
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 16
                        spacing: 10
                        SectionTitle { textValue: "SIGNALS" }
                        SignalRow { label: "Left"; active: clusterController.leftSignal || clusterController.hazard }
                        SignalRow { label: "Right"; active: clusterController.rightSignal || clusterController.hazard }
                        SignalRow { label: "Hazard"; active: clusterController.hazard }
                        SignalRow { label: "Charging"; active: clusterController.charging }
                    }
                }
            }

            Panel {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumWidth: 520
                Layout.preferredWidth: 760
                clip: true

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 0

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 58
                        Layout.leftMargin: 18
                        Layout.rightMargin: 18
                        spacing: 10

                        Text {
                            Layout.preferredWidth: 172
                            text: "DRIVE VISUALIZATION"
                            color: root.ink
                            font.pixelSize: 14
                            font.weight: Font.Bold
                            elide: Text.ElideRight
                        }

                        StatusPill {
                            label: adasStateManager.autopilotState
                            active: adasStateManager.autopilotActive
                        }

                        StatusPill {
                            label: adasStateManager.laneKeepingAvailable ? "LANE READY" : "LANE OFF"
                            active: adasStateManager.laneKeepingAvailable
                        }

                        Item { Layout.fillWidth: true }

                        Text {
                            text: "OFFSET " + adasStateManager.laneOffsetCm + " cm"
                            color: root.muted
                            font.pixelSize: 11
                            font.weight: Font.Bold
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 1
                        color: root.line
                    }

                    AdasDrivingScene {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        dark: Styles.dark
                        speedValue: root.speedValue
                        speedLimit: root.speedLimit
                        laneKeepingAvailable: adasStateManager.laneKeepingAvailable
                        laneChangeActive: adasStateManager.laneChangeActive
                        laneChangeDirection: adasStateManager.laneChangeDirection
                        leftBlindSpotWarning: adasStateManager.leftBlindSpotWarning
                        rightBlindSpotWarning: adasStateManager.rightBlindSpotWarning
                        leadVehicleDistance: adasStateManager.leadVehicleDistance
                        laneOffsetCm: adasStateManager.laneOffsetCm
                        modelYawDeg: adasStateManager.modelYaw
                        modelRollDeg: adasStateManager.modelRoll
                        safetyAlert: adasStateManager.safetyAlert
                        rosOnlyMode: root.rosOnlyMode
                    }
                }
            }

            ColumnLayout {
                Layout.preferredWidth: 424
                Layout.minimumWidth: 370
                Layout.maximumWidth: 450
                Layout.fillHeight: true
                spacing: 12

                Panel {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 210
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 16
                        spacing: 12

                        SectionTitle { textValue: "ADAS CONTROL" }
                        DataRow { label: "State"; value: adasStateManager.autopilotState; active: adasStateManager.autopilotActive }
                        DataRow { label: "Speed command"; value: adasStateManager.speedCommand.replace(/_/g, " ").toUpperCase(); active: adasStateManager.controlledSpeed < root.speedValue }
                        DataRow { label: "Controlled speed"; value: adasStateManager.controlledSpeed + " km/h"; active: adasStateManager.controlledSpeed < root.speedValue }
                        DataRow { label: "Lane keep"; value: adasStateManager.laneKeepingAvailable ? "Available" : "Unavailable"; active: adasStateManager.laneKeepingAvailable }
                        DataRow { label: "Lane command"; value: adasStateManager.laneChangeDecision.toUpperCase(); active: adasStateManager.laneChangeDecision !== "none" }
                        DataRow { label: "Lane direction"; value: adasStateManager.laneChangeDirection.toUpperCase(); active: adasStateManager.laneChangeActive }
                    }
                }

                Panel {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 224
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 16
                        spacing: 12

                        SectionTitle { textValue: "ROS VEHICLE STATE" }
                        DataRow { label: "Gear"; value: root.gearValue; active: root.gearValue === "D" }
                        DataRow { label: "Drive mode"; value: clusterController.driveMode.toUpperCase(); active: clusterController.driveMode === "sport" }
                        DataRow { label: "Indicators"; value: root.signalLabel(); active: root.signalLabel() !== "OFF" }
                        DataRow { label: "Charging"; value: clusterController.charging ? "ON" : "OFF"; active: clusterController.charging }
                        DataRow { label: "Warning"; value: clusterController.warning ? "ACTIVE" : "CLEAR"; active: clusterController.warning }
                        DataRow { label: "Connection"; value: root.sourceLabel(); active: root.rosConnected }
                    }
                }

                Panel {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 156
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 16
                        spacing: 12

                        SectionTitle { textValue: "LANE DECISION" }
                        DataRow { label: "Decision"; value: adasStateManager.laneChangeDecision.toUpperCase(); active: adasStateManager.laneChangeDecision !== "none" }
                        DataRow { label: "Reason"; value: adasStateManager.laneChangeReason; active: adasStateManager.laneChangeDecision !== "none" }
                        DataRow { label: "Offset"; value: adasStateManager.laneOffsetCm + " cm"; active: Math.abs(adasStateManager.laneOffsetCm) > 30 }
                    }
                }

                NotificationCard {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 104
                    title: "ACTIVE NOTIFICATION"
                    message: root.notificationText()
                    level: root.notificationLevel()
                }
            }
        }
    }

    component Panel: Rectangle {
        radius: 8
        color: root.panel
        border.color: root.line
        border.width: 1
        clip: true
    }

    component SectionTitle: Text {
        property string textValue: ""
        text: textValue
        color: root.muted
        font.pixelSize: 11
        font.weight: Font.Bold
        elide: Text.ElideRight
    }

    component StatusDot: Rectangle {
        property color colorValue: root.muted
        Layout.preferredWidth: 10
        Layout.preferredHeight: 10
        width: 10
        height: 10
        radius: 5
        color: colorValue
    }

    component StatusCard: Panel {
        id: statusCard

        property string label: ""
        property string value: ""
        property string detail: ""
        property color colorValue: root.muted

        RowLayout {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 10
            StatusDot { colorValue: statusCard.colorValue }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2
                Text { text: statusCard.label; color: root.muted; font.pixelSize: 10; font.weight: Font.Bold }
                Text { text: statusCard.value; color: statusCard.colorValue; font.pixelSize: 18; font.weight: 900; elide: Text.ElideRight; Layout.fillWidth: true }
                Text { text: statusCard.detail; color: root.muted; font.pixelSize: 10; font.weight: Font.DemiBold; elide: Text.ElideRight; Layout.fillWidth: true }
            }
        }
    }

    component InfoCard: Panel {
        id: infoCard

        property string label: ""
        property var value: ""
        property string unit: ""
        property bool active: false

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 4
            Text { text: infoCard.label; color: root.muted; font.pixelSize: 10; font.weight: Font.Bold; elide: Text.ElideRight; Layout.fillWidth: true }
            RowLayout {
                Layout.fillWidth: true
                spacing: 5
                Text { text: infoCard.value; color: infoCard.active ? root.warn : root.ink; font.pixelSize: 20; font.weight: Font.Bold; elide: Text.ElideRight }
                Text { text: infoCard.unit; color: root.muted; font.pixelSize: 10; font.weight: Font.Bold; visible: infoCard.unit.length > 0 }
            }
        }
    }

    component MetricCard: Panel {
        id: metricCard

        property string label: ""
        property var value: ""
        property string unit: ""
        property bool active: false

        RowLayout {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 10
            StatusDot { colorValue: metricCard.active ? root.warn : root.accent }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 3
                Text { text: metricCard.label; color: root.muted; font.pixelSize: 10; font.weight: Font.Bold; elide: Text.ElideRight; Layout.fillWidth: true }
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 5
                    Text { text: metricCard.value; color: root.ink; font.pixelSize: 21; font.weight: 900; elide: Text.ElideRight }
                    Text { text: metricCard.unit; color: root.muted; font.pixelSize: 10; font.weight: Font.Bold; visible: metricCard.unit.length > 0 }
                }
            }
        }
    }

    component NotificationCard: Panel {
        id: notificationCard

        property string title: ""
        property string message: ""
        property string level: "ok"
        readonly property color tone: root.levelColor(level)

        border.color: level === "ok" ? root.line : tone
        color: level === "ok"
               ? root.panel
               : (Styles.dark ? Qt.darker(tone, 3.2) : (level === "danger" ? "#fff1f2" : "#fff7ed"))

        RowLayout {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 12
            StatusDot { colorValue: notificationCard.tone }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4
                Text { text: notificationCard.title; color: root.muted; font.pixelSize: 10; font.weight: Font.Bold; elide: Text.ElideRight; Layout.fillWidth: true }
                Text { text: notificationCard.message; color: notificationCard.level === "ok" ? root.ink : notificationCard.tone; font.pixelSize: 13; font.weight: Font.Bold; wrapMode: Text.WordWrap; maximumLineCount: 3; elide: Text.ElideRight; Layout.fillWidth: true }
            }
        }
    }

    component StatusPill: Rectangle {
        property string label: ""
        property bool active: false
        Layout.preferredHeight: 30
        Layout.minimumWidth: 92
        radius: 8
        color: active ? (Styles.dark ? "#0f3d35" : "#e5f7f1") : root.panelAlt
        border.color: active ? root.good : root.line
        border.width: 1
        Text {
            anchors.centerIn: parent
            text: parent.label
            color: parent.active ? root.good : root.muted
            font.pixelSize: 10
            font.weight: Font.Bold
            elide: Text.ElideRight
            width: parent.width - 16
            horizontalAlignment: Text.AlignHCenter
        }
    }

    component DataRow: RowLayout {
        property string label: ""
        property string value: ""
        property bool active: false
        Layout.fillWidth: true
        spacing: 8
        Text {
            Layout.fillWidth: true
            text: parent.label
            color: root.muted
            font.pixelSize: 12
            font.weight: Font.DemiBold
            elide: Text.ElideRight
        }
        Text {
            Layout.maximumWidth: 164
            text: parent.value
            color: parent.active ? root.warn : root.ink
            font.pixelSize: 13
            font.weight: Font.Bold
            horizontalAlignment: Text.AlignRight
            wrapMode: Text.WordWrap
            maximumLineCount: 2
            elide: Text.ElideRight
        }
    }

    component SignalRow: RowLayout {
        property string label: ""
        property bool active: false
        Layout.fillWidth: true
        spacing: 10
        StatusDot { colorValue: parent.active ? root.good : root.line }
        Text {
            Layout.fillWidth: true
            text: parent.label
            color: root.ink
            font.pixelSize: 13
            font.weight: Font.DemiBold
        }
        Text {
            text: parent.active ? "ON" : "OFF"
            color: parent.active ? root.good : root.muted
            font.pixelSize: 12
            font.weight: Font.Bold
        }
    }

    component GearStrip: Rectangle {
        property string currentGear: "P"
        radius: 8
        color: root.panelAlt
        border.color: root.line
        border.width: 1

        RowLayout {
            anchors.fill: parent
            anchors.margins: 4
            spacing: 4
            Repeater {
                model: ["P", "R", "N", "D"]
                delegate: Rectangle {
                    required property string modelData
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 6
                    color: modelData === currentGear ? root.ink : "transparent"
                    Text {
                        anchors.centerIn: parent
                        text: parent.modelData
                        color: parent.modelData === currentGear ? root.bg : root.muted
                        font.pixelSize: 14
                        font.weight: Font.Bold
                    }
                }
            }
        }
    }

    component RpmBar: Item {
        property int rpm: 0
        readonly property real amount: Math.max(0, Math.min(1, rpm / 8000.0))

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            height: 8
            radius: 4
            color: root.panelAlt

            Rectangle {
                width: parent.width * amount
                height: parent.height
                radius: parent.radius
                color: amount > 0.72 ? root.warn : root.accent
                Behavior on width { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
            }
        }

        Text {
            anchors.right: parent.right
            anchors.bottom: parent.top
            anchors.bottomMargin: -2
            text: rpm + " rpm"
            color: root.muted
            font.pixelSize: 10
            font.weight: Font.Bold
        }
    }
}
