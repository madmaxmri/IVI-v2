import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import "../Theme"

Item {
    id: root
    implicitHeight: 64

    property int currentIndex: 0
    signal navigate(int idx)

    Rectangle {
        anchors.fill: parent
        color: "#0b0b0b"
        border.color: "#141414"
        border.width: 1
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 14
        anchors.rightMargin: 14
        spacing: 12

        // Left climate stub like wireframe
        RowLayout {
            spacing: 10
            Layout.alignment: Qt.AlignVCenter
            Text { text: "20°"; color: "#e8e8ea"; font.pixelSize: 12; font.weight: 800 }
            Text { text: "AUTO"; color: "#aeb0b4"; font.pixelSize: 11; font.weight: 800 }
        }

        Item { Layout.fillWidth: true }

        // Center nav icons (5 screens)
        Repeater {
            model: [
                { label: "Home", src: "qrc:/assets/icons/Home Icon.svg" },
                { label: "Car", src: "qrc:/assets/icons/Car Settings Icon.svg" },
                { label: "Music", src: "qrc:/assets/icons/Media Icon.svg" },
                { label: "Nav", src: "qrc:/assets/icons/Navigation Icon.svg" },
                { label: "Work", src: "qrc:/assets/icons/Work-icon-add.svg" }
            ]
            delegate: ToolButton {
                required property var modelData
                required property int index

                text: ""
                padding: 10
                onClicked: root.navigate(index)

                background: Rectangle {
                    radius: 12
                    color: Styles.button
                    opacity: (root.currentIndex === index) ? 1.0 : 0.72
                    border.color: (root.currentIndex === index) ? Styles.buttonText : "#00000000"
                    border.width: 1
                }

                contentItem: Item {
                    implicitWidth: 22
                    implicitHeight: 22
                    Image {
                        id: navIcon
                        anchors.centerIn: parent
                        width: 18
                        height: 18
                        source: modelData.src
                        fillMode: Image.PreserveAspectFit
                        opacity: (root.currentIndex === index) ? 1.0 : 0.75
                    }
                    ColorOverlay {
                        anchors.fill: navIcon
                        source: navIcon
                        color: Styles.buttonText
                        opacity: (root.currentIndex === index) ? 1.0 : 0.75
                    }
                }
            }
        }

        Item { Layout.fillWidth: true }

        // Right-side quick controls stub
        RowLayout {
            spacing: 10
            Image { width: 16; height: 16; source: "qrc:/assets/icons/Volume Icon.svg"; fillMode: Image.PreserveAspectFit; opacity: 0.8 }
            Image { width: 16; height: 16; source: "qrc:/assets/icons/Climate Control Icon.svg"; fillMode: Image.PreserveAspectFit; opacity: 0.8 }
            Image { width: 16; height: 16; source: "qrc:/assets/icons/Double Arrows.svg"; fillMode: Image.PreserveAspectFit; opacity: 0.8 }
        }
    }
}

