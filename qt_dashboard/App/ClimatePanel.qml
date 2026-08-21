import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../Theme"

Item {
    id: root

    ColumnLayout {
        anchors.fill: parent
        spacing: 12

        Text {
            text: "Climate"
            color: Styles.text
            font.pixelSize: 16
            font.weight: 700
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 116
            radius: 16
            color: Styles.panel
            border.color: Styles.line
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 12

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2
                    Text { text: "Driver"; color: Styles.textMuted; font.pixelSize: 12 }
                    Text { text: `${climateManager.driverTempC.toFixed(1)} deg C`; color: Styles.text; font.pixelSize: 24; font.weight: 800 }
                    Slider {
                        Layout.fillWidth: true
                        from: 16
                        to: 28
                        value: climateManager.driverTempC
                        enabled: climateManager.powerOn
                        onValueChanged: climateManager.driverTempC = value
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2
                    Text { text: "Passenger"; color: Styles.textMuted; font.pixelSize: 12 }
                    Text { text: `${climateManager.passengerTempC.toFixed(1)} deg C`; color: Styles.text; font.pixelSize: 24; font.weight: 800 }
                    Slider {
                        Layout.fillWidth: true
                        from: 16
                        to: 28
                        value: climateManager.passengerTempC
                        enabled: climateManager.powerOn
                        onValueChanged: climateManager.passengerTempC = value
                    }
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 120
            radius: 16
            color: Styles.panel
            border.color: Styles.line
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 10

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10
                    Text { text: "Fan"; color: Styles.textMuted; font.pixelSize: 12 }
                    Slider {
                        Layout.fillWidth: true
                        from: 1
                        to: 10
                        stepSize: 1
                        value: climateManager.fanLevel
                        enabled: climateManager.powerOn
                        onValueChanged: climateManager.fanLevel = Math.round(value)
                    }
                    Text { text: `${climateManager.fanLevel}`; color: Styles.text; font.pixelSize: 12; font.weight: 700 }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10
                    CheckBox { text: "Power"; checked: climateManager.powerOn; onToggled: climateManager.powerOn = checked }
                    CheckBox { text: "A/C"; checked: climateManager.acOn; enabled: climateManager.powerOn; onToggled: climateManager.acOn = checked }
                    CheckBox { text: "Recirc"; checked: climateManager.recircOn; enabled: climateManager.powerOn; onToggled: climateManager.recircOn = checked }
                    CheckBox { text: "Defrost"; checked: climateManager.defrostOn; enabled: climateManager.powerOn; onToggled: climateManager.defrostOn = checked }
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 72
            radius: 16
            color: Styles.panel
            border.color: Styles.line
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 18
                Metric { label: "Cabin"; value: climateManager.cabinTempC.toFixed(1) + " deg C" }
                Metric { label: "Humidity"; value: climateManager.humidityPercent + "%" }
                Metric { label: "Mode"; value: climateManager.powerOn ? "Auto" : "Off" }
            }
        }
    }

    component Metric: ColumnLayout {
        property string label: ""
        property string value: ""
        Layout.fillWidth: true
        spacing: 2
        Text { text: parent.label; color: Styles.textMuted; font.pixelSize: 12 }
        Text { text: parent.value; color: Styles.text; font.pixelSize: 18; font.weight: 800; elide: Text.ElideRight; Layout.fillWidth: true }
    }
}
