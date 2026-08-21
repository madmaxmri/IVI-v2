import QtQuick
import Qt5Compat.GraphicalEffects
import "../Theme"

Item {
    id: root
    implicitWidth: 120
    implicitHeight: 92

    property string title: ""
    property string subtitle: ""
    property url iconSource: ""
    property bool checked: false
    property bool checkable: true
    property color foregroundColor: Styles.text
    property real iconSize: 20
    property real iconMaxWidth: 36
    readonly property bool hasIcon: root.iconSource.toString().length > 0
    signal clicked()

    Rectangle {
        anchors.fill: parent
        radius: 14
        color: Styles.panel
        border.color: root.checked ? Styles.text : Styles.line
        border.width: 1

        MouseArea {
            anchors.fill: parent
            onClicked: {
                if (root.checkable) root.checked = !root.checked
                root.clicked()
            }
        }
    }

    Column {
        anchors.centerIn: parent
        width: parent.width - 16
        spacing: root.hasIcon ? 5 : 1

        Item {
            width: parent.width
            height: root.hasIcon ? root.iconSize + 2 : 0
            visible: root.hasIcon

            Image {
                id: tileIcon
                readonly property real sourceAspect: implicitHeight > 0 ? implicitWidth / implicitHeight : 1

                anchors.centerIn: parent
                width: Math.min(root.iconMaxWidth, Math.max(root.iconSize * 0.72, root.iconSize * sourceAspect))
                height: root.iconSize
                source: root.iconSource
                fillMode: Image.PreserveAspectFit
                opacity: root.checked ? 1.0 : 0.85
            }

            ColorOverlay {
                anchors.fill: tileIcon
                source: tileIcon
                color: root.foregroundColor
                opacity: root.checked ? 1.0 : 0.85
                visible: root.hasIcon
            }
        }

        Text {
            text: root.title
            width: parent.width
            color: root.foregroundColor
            font.pixelSize: 12
            font.weight: 700
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
        }

        Text {
            visible: root.subtitle.length > 0
            text: root.subtitle
            width: parent.width
            color: Styles.textMuted
            font.pixelSize: 11
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
        }
    }
}

