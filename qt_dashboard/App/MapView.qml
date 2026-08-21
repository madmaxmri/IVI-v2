import QtQuick
import QtLocation
import QtPositioning
import "../Theme"

pragma ComponentBehavior: Bound

Item {
    id: root

    property alias zoomLevel: map.zoomLevel
    property alias center: map.center
    property alias zoom: map.zoomLevel
    property var routePath: [
        QtPositioning.coordinate(51.5018, -0.1419),
        QtPositioning.coordinate(51.5055, -0.1320),
        QtPositioning.coordinate(51.5104, -0.1280),
        QtPositioning.coordinate(51.5154, -0.1180)
    ]
    property var traveledPath: [routePath[0]]
    property var currentCoordinate: routePath[0]
    property var startCoordinate: routePath[0]
    property string startName: "Start"
    property var destinationCoordinate: routePath[routePath.length - 1]
    property string destinationName: "Firost State"
    property bool navigationActive: false
    property real navigationMarkerRotation: computedRouteBearing
    property bool trafficVisible: true
    property bool showPois: true
    property bool headingUp: false
    property bool mapDepthEnabled: true
    readonly property real computedRouteBearing: bearingBetween(currentCoordinate, nextRouteCoordinate())
    readonly property real markerScreenRotation: signedRotation(navigationMarkerRotation - map.bearing)

    function zoomIn() {
        map.zoomLevel = map.boundedZoom(map.zoomLevel + 1)
    }

    function zoomOut() {
        map.zoomLevel = map.boundedZoom(map.zoomLevel - 1)
    }

    function followNavigation() {
        map.center = root.currentCoordinate
        map.zoomLevel = Math.max(map.zoomLevel, 15.2)
    }

    function fitRoute() {
        if (!root.routePath || root.routePath.length === 0)
            return

        var minLat = root.routePath[0].latitude
        var maxLat = root.routePath[0].latitude
        var minLon = root.routePath[0].longitude
        var maxLon = root.routePath[0].longitude

        for (var i = 1; i < root.routePath.length; ++i) {
            minLat = Math.min(minLat, root.routePath[i].latitude)
            maxLat = Math.max(maxLat, root.routePath[i].latitude)
            minLon = Math.min(minLon, root.routePath[i].longitude)
            maxLon = Math.max(maxLon, root.routePath[i].longitude)
        }

        map.center = QtPositioning.coordinate((minLat + maxLat) / 2, (minLon + maxLon) / 2)
        var span = Math.max(maxLat - minLat, maxLon - minLon)
        map.zoomLevel = span < 0.018 ? 14.4 : (span < 0.032 ? 13.5 : 12.7)
    }

    function routeSlice(start, end) {
        var result = []
        if (!root.routePath)
            return result

        var cappedStart = Math.max(0, Math.min(start, root.routePath.length))
        var cappedEnd = Math.max(cappedStart, Math.min(end, root.routePath.length))
        for (var i = cappedStart; i < cappedEnd; ++i)
            result.push(root.routePath[i])
        return result
    }

    function nextRouteCoordinate() {
        if (!root.routePath || root.routePath.length === 0)
            return root.currentCoordinate

        var bestIndex = 0
        var bestDistance = Number.MAX_VALUE
        for (var i = 0; i < root.routePath.length; ++i) {
            var latDelta = root.routePath[i].latitude - root.currentCoordinate.latitude
            var lonDelta = root.routePath[i].longitude - root.currentCoordinate.longitude
            var distance = latDelta * latDelta + lonDelta * lonDelta
            if (distance < bestDistance) {
                bestDistance = distance
                bestIndex = i
            }
        }

        return root.routePath[Math.min(root.routePath.length - 1, bestIndex + 1)]
    }

    function bearingBetween(a, b) {
        var lat1 = a.latitude * Math.PI / 180.0
        var lat2 = b.latitude * Math.PI / 180.0
        var deltaLon = (b.longitude - a.longitude) * Math.PI / 180.0
        var y = Math.sin(deltaLon) * Math.cos(lat2)
        var x = Math.cos(lat1) * Math.sin(lat2) - Math.sin(lat1) * Math.cos(lat2) * Math.cos(deltaLon)
        return (Math.atan2(y, x) * 180.0 / Math.PI + 360.0) % 360.0
    }

    function signedRotation(degrees) {
        return ((degrees % 360.0) + 540.0) % 360.0 - 180.0
    }

    Plugin {
        id: mapPlugin
        name: "osm"
        PluginParameter { name: "osm.useragent"; value: "untitled2 Qt IVI demo" }
        PluginParameter { name: "osm.mapping.highdpi_tiles"; value: false }
        PluginParameter { name: "osm.mapping.providersrepository.disabled"; value: true }
        PluginParameter { name: "osm.mapping.custom.host"; value: "https://tile.openstreetmap.org/%z/%x/%y.png" }
        PluginParameter { name: "osm.mapping.custom.mapcopyright"; value: "(c) OpenStreetMap" }
        PluginParameter { name: "osm.mapping.custom.datacopyright"; value: "(c) OpenStreetMap contributors" }
    }

    Map {
        id: map
        anchors.fill: parent
        plugin: mapPlugin
        center: QtPositioning.coordinate(51.5072, -0.1276)
        zoomLevel: 13
        activeMapType: supportedMapTypes.length > 0 ? supportedMapTypes[supportedMapTypes.length - 1] : null
        copyrightsVisible: false
        color: Styles.dark ? "#101216" : "#dde4e8"
        bearing: root.headingUp ? root.computedRouteBearing : 0
        tilt: root.mapDepthEnabled ? (root.navigationActive ? 55 : 30) : 0

        function boundedZoom(nextZoom) {
            return Math.max(minimumZoomLevel, Math.min(maximumZoomLevel, nextZoom))
        }

        Component.onCompleted: root.fitRoute()

        DragHandler {
            id: panHandler
            target: null
            acceptedButtons: Qt.LeftButton
            onTranslationChanged: function(delta) {
                map.pan(-delta.x, -delta.y)
            }
        }

        WheelHandler {
            id: zoomWheel
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            onWheel: function(event) {
                const fixedCoordinate = map.toCoordinate(zoomWheel.point.position, false)
                map.zoomLevel = map.boundedZoom(map.zoomLevel + event.angleDelta.y / 120)
                map.alignCoordinateToPoint(fixedCoordinate, zoomWheel.point.position)
                event.accepted = true
            }
        }

        MapPolyline {
            path: root.routePath
            line.width: root.navigationActive ? 12 : 10
            line.color: Styles.dark ? "#050609" : "#ffffff"
            opacity: Styles.dark ? 0.78 : 0.90
            smooth: true
        }

        MapPolyline {
            path: root.routePath
            line.width: root.navigationActive ? 7 : 6
            line.color: Styles.text
            opacity: 0.96
            smooth: true
        }

        MapPolyline {
            visible: root.traveledPath && root.traveledPath.length > 1
            path: root.traveledPath
            line.width: root.navigationActive ? 8 : 6
            line.color: "#1f8f68"
            opacity: 0.96
            smooth: true
        }

        MapPolyline {
            visible: root.trafficVisible
            path: root.routeSlice(1, 4)
            line.width: 4
            line.color: "#c98620"
            opacity: 0.92
            smooth: true
        }

        MapPolyline {
            visible: root.trafficVisible
            path: root.routeSlice(4, 7)
            line.width: 4
            line.color: "#ef4444"
            opacity: 0.86
            smooth: true
        }

        MapCircle {
            center: root.currentCoordinate
            radius: root.navigationActive ? 120 : 80
            color: "#331f8f68"
            border.color: "#661f8f68"
            border.width: 1
        }

        MapQuickItem {
            coordinate: root.startCoordinate
            anchorPoint.x: 15
            anchorPoint.y: 15
            sourceItem: Rectangle {
                width: 30
                height: 30
                radius: 15
                color: Styles.panel
                border.color: Styles.text
                border.width: 2

                Text {
                    anchors.centerIn: parent
                    text: "A"
                    color: Styles.text
                    font.pixelSize: 11
                    font.weight: Font.Bold
                }
            }
        }

        MapQuickItem {
            coordinate: root.destinationCoordinate
            anchorPoint.x: 16
            anchorPoint.y: 32
            sourceItem: Item {
                width: 112
                height: 42

                Rectangle {
                    x: 0
                    y: 0
                    width: Math.min(112, Math.max(60, destinationLabel.implicitWidth + 24))
                    height: 26
                    radius: 13
                    color: Styles.panel
                    border.color: Styles.line
                    border.width: 1

                    Text {
                        id: destinationLabel
                        anchors.centerIn: parent
                        text: root.destinationName
                        color: Styles.text
                        font.pixelSize: 9
                        font.weight: Font.Bold
                        elide: Text.ElideRight
                        width: parent.width - 16
                        horizontalAlignment: Text.AlignHCenter
                    }
                }

                Rectangle {
                    x: 8
                    y: 24
                    width: 16
                    height: 16
                    radius: 8
                    color: Styles.text
                    border.color: Styles.panel
                    border.width: 3
                }
            }
        }

        MapQuickItem {
            coordinate: root.currentCoordinate
            anchorPoint.x: 27
            anchorPoint.y: 27
            sourceItem: Item {
                width: 54
                height: 54

                Rectangle {
                    visible: root.navigationActive
                    anchors.centerIn: parent
                    width: 44
                    height: 44
                    radius: 22
                    color: "#1f8f68"
                    border.color: "#ffffff"
                    border.width: 3
                    opacity: 0.94
                }

                Image {
                    visible: root.navigationActive
                    anchors.centerIn: parent
                    width: 28
                    height: 31
                    source: "qrc:/assets/icons/Navigation Icon.svg"
                    fillMode: Image.PreserveAspectFit
                    transformOrigin: Item.Center
                    rotation: root.markerScreenRotation

                    Behavior on rotation {
                        RotationAnimation {
                            duration: 180
                            direction: RotationAnimation.Shortest
                            easing.type: Easing.OutCubic
                        }
                    }
                }

                Rectangle {
                    visible: !root.navigationActive
                    anchors.centerIn: parent
                    width: 22
                    height: 22
                    radius: 11
                    color: "#1f8f68"
                    border.color: "#ffffff"
                    border.width: 4
                }

                Rectangle {
                    visible: !root.navigationActive
                    anchors.centerIn: parent
                    width: 6
                    height: 6
                    radius: 3
                    color: "#ffffff"
                }
            }
        }

        MapItemView {
            model: ListModel {
                ListElement { label: "P"; latitude: 51.5099; longitude: -0.1337; colorCode: "#111827" }
                ListElement { label: "C"; latitude: 51.5185; longitude: -0.1244; colorCode: "#1f8f68" }
                ListElement { label: "W"; latitude: 51.5044; longitude: -0.1195; colorCode: "#2563eb" }
                ListElement { label: "F"; latitude: 51.4988; longitude: -0.1476; colorCode: "#c98620" }
            }

            delegate: MapQuickItem {
                id: poiMarker

                required property string label
                required property real latitude
                required property real longitude
                required property string colorCode

                coordinate: QtPositioning.coordinate(poiMarker.latitude, poiMarker.longitude)
                anchorPoint.x: 13
                anchorPoint.y: 13
                visible: root.showPois
                sourceItem: Rectangle {
                    width: 26
                    height: 26
                    radius: 13
                    color: poiMarker.colorCode
                    opacity: root.showPois ? 0.94 : 0
                    border.color: "#ffffff"
                    border.width: 2

                    Text {
                        anchors.centerIn: parent
                        text: poiMarker.label
                        color: "#ffffff"
                        font.pixelSize: 9
                        font.weight: Font.Bold
                    }
                }
            }
        }
    }
}
