import QtQuick
import QtQuick.Layouts
import "../Theme"

Item {
    id: root

    Rectangle {
        anchors.fill: parent
        anchors.leftMargin: 24
        anchors.rightMargin: 24
        anchors.bottomMargin: 24
        radius: 18
        color: Styles.panel
        border.color: Styles.line

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 22
            spacing: 18

            RowLayout {
                Layout.fillWidth: true
                Text { text: "Climate and diagnostics"; color: Styles.text; font.pixelSize: 22; font.weight: Font.Bold }
                Item { Layout.fillWidth: true }
                Text { text: safetyWarningManager.level; color: safetyWarningManager.active ? "#b91c1c" : Styles.textMuted; font.pixelSize: 12; font.weight: Font.Bold }
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 18

                ClimatePanel {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.minimumWidth: 360
                }

                GridLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.minimumWidth: 360
                    columns: 2
                    rowSpacing: 18
                    columnSpacing: 18

                    WorkCard { Layout.fillWidth: true; Layout.fillHeight: true; title: "Communication"; value: diagnosticManager.communicationHealthy ? "Healthy" : "Fault" }
                    WorkCard { Layout.fillWidth: true; Layout.fillHeight: true; title: "Vehicle"; value: diagnosticManager.healthStatus }
                    WorkCard { Layout.fillWidth: true; Layout.fillHeight: true; title: "ADAS"; value: diagnosticManager.adasHealthy ? "Nominal" : "Service" }
                    WorkCard { Layout.fillWidth: true; Layout.fillHeight: true; title: "DTC"; value: diagnosticManager.activeDtcCount > 0 ? diagnosticManager.lastDtc : "None" }
                    WorkCard { Layout.fillWidth: true; Layout.fillHeight: true; Layout.columnSpan: 2; title: "Safety warning"; value: safetyWarningManager.message }
                }
            }
        }
    }

    component WorkCard: Rectangle {
        id: workCard
        property string title: ""
        property string value: ""
        radius: 16
        color: Styles.panel
        border.color: Styles.line
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 18
            spacing: 6
            Text { text: workCard.title; color: Styles.textMuted; font.pixelSize: 12; font.weight: Font.Bold }
            Text { text: workCard.value; color: Styles.text; font.pixelSize: 24; font.weight: Font.Bold; elide: Text.ElideRight; Layout.fillWidth: true }
            Item { Layout.fillHeight: true }
        }
    }
}
