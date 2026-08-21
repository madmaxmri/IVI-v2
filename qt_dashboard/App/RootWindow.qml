import QtQuick
import QtQuick.VirtualKeyboard 2.15

Item {
    id: root
    anchors.fill: parent

    property bool locked: false
    property bool splashActive: true

    readonly property bool keyboardOpen: inputPanel.active
    readonly property real keyboardVisibleHeight: keyboardOpen ? inputPanel.height : 0

    AppShell {
        id: shell
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.bottomMargin: root.keyboardVisibleHeight
        locked: root.locked
        onLockRequested: root.locked = true

        Behavior on anchors.bottomMargin {
            NumberAnimation { duration: 250; easing.type: Easing.InOutQuad }
        }
    }

    LockScreen {
        anchors.fill: parent
        visible: root.locked && !root.splashActive
        enabled: visible
        z: 90
        opacity: visible ? 1 : 0
        onUnlocked: root.locked = false

        Behavior on opacity {
            NumberAnimation { duration: 220; easing.type: Easing.InOutCubic }
        }
    }

    SplashScreen {
        anchors.fill: parent
        visible: root.splashActive
        z: 120
        onFinished: root.splashActive = false
    }

    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: inputPanel.top
        height: 1
        color: "#dfe2e5"
        visible: root.keyboardOpen
        z: 101
    }

    InputPanel {
        id: inputPanel
        z: 100
        x: 0
        width: root.width
        height: implicitHeight > 0 ? implicitHeight : root.height * 0.42
        y: root.keyboardOpen ? root.height - height : root.height
        visible: y < root.height

        Behavior on y {
            NumberAnimation { duration: 250; easing.type: Easing.InOutQuad }
        }
    }
}
