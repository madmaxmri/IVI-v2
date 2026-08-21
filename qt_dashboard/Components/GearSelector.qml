import QtQuick
import Qt5Compat.GraphicalEffects

Item {
    id: root
    property string gear: clusterController.gear
    property string previousGear: gear
    property string mode: "eco"

    width: 180
    height: 40

    property var gears: ["P", "R", "N", "D"]

    // ===== SHIFT ANIMATION =====
    SequentialAnimation {
        id: shiftAnim

        NumberAnimation {
            id: compressAnim
            target: gearRow
            property: "scale"
            to: 0.92
            duration: 80
            easing.type: Easing.InQuad
        }

        NumberAnimation {
            id: releaseAnim
            target: gearRow
            property: "scale"
            to: 1.0
            duration: 120
            easing.type: Easing.OutBack
        }
    }

    // ===== SLIDE ANIMATION =====
    SequentialAnimation {
        id: slideAnim

        NumberAnimation {
            target: gearRow
            property: "x"
            from: 0
            to: -4
            duration: 60
        }

        NumberAnimation {
            target: gearRow
            property: "x"
            from: -4
            to: 0
            duration: 120
            easing.type: Easing.OutCubic
        }
    }

    // ===== FLASH EFFECT =====
    SequentialAnimation {
        id: flashAnim

        NumberAnimation { target: root; property: "opacity"; to: 0.85; duration: 50 }
        NumberAnimation { target: root; property: "opacity"; to: 1.0; duration: 100 }
    }

    // ===== BACKGROUND =====
    Rectangle {
        anchors.fill: parent
        radius: 40
        color: mode === "sport" ? "#1a0000" : "#121212"
        opacity: 0.9
        border.color: "#444"
        border.width: 1
    }

    // ===== GEARS =====
    Row {
        id: gearRow
        anchors.centerIn: parent
        spacing: 24

        Repeater {
            id: repeater
            model: gears

            Text {
                property string g: modelData

                text: g
                font.pixelSize: 22
                font.bold: true

                color: g === gear
                       ? (g === "R" ? "#ff3b3b" : "#ffffff")
                       : "#666"

                opacity: g === gear ? 1.0 : 0.35
                scale: g === gear ? 1.25 : 1.0

                Behavior on scale { NumberAnimation { duration: 150 } }
                Behavior on opacity { NumberAnimation { duration: 150 } }
            }
        }
    }

    // ===== ACTIVE HIGHLIGHT =====
    Rectangle {
        id: highlightBar

        width: 40
        height: parent.height * 0.6
        radius: 20

        anchors.verticalCenter: parent.verticalCenter

        color: gear === "R" ? "#ff3b3b" : "#ffffff"
        opacity: indexValid ? 0.15 : 0

        property bool indexValid: false
        property real targetX: 0

        x: targetX

        Behavior on x {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutCubic
            }
        }

        SequentialAnimation {
            id: highlightPulse

            NumberAnimation {
                target: highlightBar
                property: "opacity"
                to: 0.35
                duration: 80
            }
            NumberAnimation {
                target: highlightBar
                property: "opacity"
                to: 0.15
                duration: 120
            }
        }

        function updateHighlight() {
            let index = gears.indexOf(gear)
            if (index < 0) {
                indexValid = false
                return
            }

            let item = repeater.itemAt(index)
            if (!item) {
                indexValid = false
                return
            }

            indexValid = true
            targetX = item.x + gearRow.x + item.width / 2 - width / 2
        }
    }

    // ===== GEAR CHANGE LOGIC =====
    onGearChanged: {
        if (gear !== previousGear) {

            let oldIndex = gears.indexOf(previousGear)
            let newIndex = gears.indexOf(gear)

            if (newIndex > oldIndex) {
                // UPSHIFT → smoother
                compressAnim.duration = 100
                releaseAnim.duration = 180
            } else {
                // DOWNSHIFT → sharper
                compressAnim.duration = 60
                releaseAnim.duration = 100
            }

            highlightBar.updateHighlight()
            shiftAnim.start()
            slideAnim.start()
            highlightPulse.start()
            flashAnim.start()

            previousGear = gear
        }
    }

    Component.onCompleted: highlightBar.updateHighlight()
}
