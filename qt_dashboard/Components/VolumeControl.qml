import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import "../Theme"

RowLayout {
    id: root

    property url iconSource: "qrc:/assets/icons/Volume Icon.svg"
    property real value: 0
    property color foregroundColor: Styles.text
    property color mutedColor: Styles.textMuted
    property color trackColor: Styles.line
    signal changed(real next)

    implicitWidth: 76
    implicitHeight: 20
    spacing: 5

    Item {
        Layout.preferredWidth: 14
        Layout.preferredHeight: 14

        Image {
            id: volumeIcon
            anchors.centerIn: parent
            width: 11
            height: 10
            source: root.iconSource
            fillMode: Image.PreserveAspectFit
        }

        ColorOverlay {
            anchors.fill: volumeIcon
            source: volumeIcon
            color: root.foregroundColor
            visible: root.iconSource.toString().length > 0
        }
    }

    Slider {
        id: volumeSlider
        Layout.fillWidth: true
        Layout.preferredHeight: 12
        from: 0
        to: 1
        live: true
        stepSize: 0.01
        value: root.value
        onMoved: root.changed(value)
        onValueChanged: if (pressed) root.changed(value)

        background: Rectangle {
            x: volumeSlider.leftPadding
            y: volumeSlider.topPadding + volumeSlider.availableHeight / 2 - height / 2
            width: volumeSlider.availableWidth
            height: 2
            radius: 2
            color: root.trackColor

            Rectangle {
                width: volumeSlider.visualPosition * parent.width
                height: parent.height
                radius: 2
                color: root.foregroundColor
            }
        }

        handle: Rectangle {
            x: volumeSlider.leftPadding + volumeSlider.visualPosition * (volumeSlider.availableWidth - width)
            y: volumeSlider.topPadding + volumeSlider.availableHeight / 2 - height / 2
            width: 6
            height: 6
            radius: 3
            color: root.foregroundColor
            border.color: root.mutedColor
            border.width: 1
        }
    }
}
