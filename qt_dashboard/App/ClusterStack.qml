import QtQuick
import QtQuick.Layouts
import "../Components"
import "../Theme"

Item {
    id: root

    ColumnLayout {
        anchors.fill: parent
        spacing: 18

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 86
            radius: 18
            color: Styles.panel
            border.color: Styles.line

            RowLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 16
                BatteryBar { Layout.preferredWidth: 150 }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2
                    Text { text: clusterController.charging ? "Charging" : "Battery"; color: Styles.text; font.pixelSize: 15; font.weight: Font.Bold }
                    Text { text: `${clusterController.range} km range`; color: Styles.textMuted; font.pixelSize: 12 }
                }
                Text { text: clusterController.gear; color: Styles.text; font.pixelSize: 34; font.weight: Font.Bold }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 18

            GaugeCard {
                Layout.fillWidth: true
                Layout.fillHeight: true
                title: "Speed"
                value: `${clusterController.speed}`
                unit: "mph"
            }

            GaugeCard {
                Layout.fillWidth: true
                Layout.fillHeight: true
                title: "RPM"
                value: `${clusterController.rpm}`
                unit: "rpm"
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 74
            radius: 18
            color: Styles.panel
            border.color: Styles.line

            RowLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 12
                StatusPill { label: "Left"; active: clusterController.leftSignal }
                StatusPill { label: "Hazard"; active: clusterController.hazard }
                StatusPill { label: "Right"; active: clusterController.rightSignal }
            }
        }
    }

    component GaugeCard: Rectangle {
        id: gaugeCard
        property string title: ""
        property string value: ""
        property string unit: ""
        radius: 18
        color: Styles.panel
        border.color: Styles.line
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 18
            spacing: 4
            Text { text: gaugeCard.title; color: Styles.textMuted; font.pixelSize: 12; font.weight: Font.Bold }
            Item { Layout.fillHeight: true }
            Text { text: gaugeCard.value; color: Styles.text; font.pixelSize: 44; font.weight: Font.Bold; Layout.alignment: Qt.AlignHCenter }
            Text { text: gaugeCard.unit; color: Styles.textMuted; font.pixelSize: 12; Layout.alignment: Qt.AlignHCenter }
            Item { Layout.fillHeight: true }
        }
    }

    component StatusPill: Rectangle {
        id: statusPill
        property string label: ""
        property bool active: false
        Layout.fillWidth: true
        Layout.fillHeight: true
        radius: 16
        color: statusPill.active ? Styles.button : Styles.panelAlt
        border.color: statusPill.active ? Styles.button : Styles.line
        Text {
            anchors.centerIn: parent
            text: statusPill.label
            color: statusPill.active ? Styles.buttonText : Styles.textMuted
            font.pixelSize: 12
            font.weight: Font.Bold
        }
    }
}
