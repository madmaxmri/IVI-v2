import QtQuick 2.15
import "../Theme"

Item {
    anchors.fill: parent

    Column {
        anchors.fill: parent
        spacing: 12

        Text {
            text: "Settings"
            color: Styles.text
            font.pixelSize: 16
            font.weight: 700
        }

        Rectangle {
            width: parent.width
            height: 84
            radius: 16
            color: Styles.panel
            border.color: Styles.line
            border.width: 1

            Row {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 12

                Column {
                    spacing: 4
                    Text { text: "Drive mode"; color: Styles.textMuted; font.pixelSize: 12 }
                    Text { text: clusterController.driveMode; color: Styles.text; font.pixelSize: 18; font.weight: 700 }
                }
            }
        }

        Text {
            width: parent.width
            wrapMode: Text.Wrap
            text: "This is a demo Tesla-style IVI shell. Vehicle state is coming from your existing CAN → SignalManager → ClusterController pipeline."
            color: Styles.textMuted
            font.pixelSize: 12
        }
    }
}
