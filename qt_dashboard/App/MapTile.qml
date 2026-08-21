import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtLocation
import QtPositioning
import "../Theme"
import "." as LocalApp

pragma ComponentBehavior: Bound

Item {
    id: root

    property var navigationState: null
    property bool syncingNavigationState: false
    readonly property bool compact: width < 620 || height < 390
    property int routeMode: 0
    property bool navigationActive: false
    property bool routeResolving: false
    property bool trafficVisible: true
    property bool showPois: true
    property bool headingUp: false
    property bool mapDepthEnabled: true
    property real routeProgress: 0.0

    property string activeInputRole: "destination"
    property string startQuery: "Buckingham Palace, London"
    property string destinationQuery: "Firost State"
    property string startName: "Buckingham Palace"
    property string startAddress: "London SW1A"
    property string destinationName: "Firost State"
    property string destinationAddress: "Marynska 22, 00-765"
    property string routeStatusText: "Ready"
    property string pendingRouteAction: "preview"
    property bool pendingStartGeocode: false
    property bool pendingDestinationGeocode: false

    property var startCoordinate: QtPositioning.coordinate(51.5018, -0.1419)
    property var destinationCoordinate: QtPositioning.coordinate(51.5154, -0.1180)

    readonly property var activeRoutePath: buildRoutePath(startCoordinate, destinationCoordinate, routeMode)
    readonly property var traveledRoutePath: progressPath(activeRoutePath, routeProgress)
    readonly property var currentCoordinate: coordinateAtProgress(activeRoutePath, routeProgress)
    readonly property real totalMiles: pathMiles(activeRoutePath)
    readonly property real totalMinutes: minutesFor(totalMiles, routeMode)
    readonly property real remainingMiles: Math.max(0, totalMiles * (1.0 - routeProgress))
    readonly property real remainingMinutes: Math.max(0, totalMinutes * (1.0 - routeProgress))
    readonly property real routeBearing: routeBearingAtProgress(activeRoutePath, routeProgress)
    readonly property real navigationMarkerRotation: routeBearing + maneuverTurnOffset(0)
    readonly property int liveSpeed: Math.max(0, Math.round(clusterController.speed))

    onNavigationStateChanged: syncFromNavigationState()
    onRouteModeChanged: {
        if (!syncingNavigationState)
            resetRoutePreview()
        writeNavigationState()
    }
    onNavigationActiveChanged: writeNavigationState()
    onRouteResolvingChanged: writeNavigationState()
    onTrafficVisibleChanged: writeNavigationState()
    onShowPoisChanged: writeNavigationState()
    onHeadingUpChanged: writeNavigationState()
    onMapDepthEnabledChanged: writeNavigationState()
    onRouteProgressChanged: writeNavigationState()
    onActiveInputRoleChanged: writeNavigationState()
    onStartQueryChanged: writeNavigationState()
    onDestinationQueryChanged: writeNavigationState()
    onStartNameChanged: writeNavigationState()
    onStartAddressChanged: writeNavigationState()
    onDestinationNameChanged: writeNavigationState()
    onDestinationAddressChanged: writeNavigationState()
    onRouteStatusTextChanged: writeNavigationState()
    onPendingRouteActionChanged: writeNavigationState()
    onStartCoordinateChanged: {
        if (!syncingNavigationState)
            resetRoutePreview()
        writeNavigationState()
    }
    onDestinationCoordinateChanged: {
        if (!syncingNavigationState)
            resetRoutePreview()
        writeNavigationState()
    }

    Plugin {
        id: geocodePlugin
        name: "osm"
        PluginParameter { name: "osm.useragent"; value: "untitled2 Qt IVI demo" }
        PluginParameter { name: "osm.mapping.providersrepository.disabled"; value: true }
    }

    GeocodeModel {
        id: startGeocode
        plugin: geocodePlugin
        autoUpdate: false
        limit: 1
        onStatusChanged: {
            if (status === GeocodeModel.Ready)
                root.consumeGeocode("start", startGeocode)
            else if (status === GeocodeModel.Error)
                root.consumeGeocodeFallback("start")
        }
    }

    GeocodeModel {
        id: destinationGeocode
        plugin: geocodePlugin
        autoUpdate: false
        limit: 1
        onStatusChanged: {
            if (status === GeocodeModel.Ready)
                root.consumeGeocode("destination", destinationGeocode)
            else if (status === GeocodeModel.Error)
                root.consumeGeocodeFallback("destination")
        }
    }

    ListModel {
        id: placeModel
        ListElement { name: "Buckingham Palace"; address: "London SW1A"; category: "Start"; latitude: 51.5018; longitude: -0.1419 }
        ListElement { name: "Firost State"; address: "Marynska 22, 00-765"; category: "Parking"; latitude: 51.5154; longitude: -0.1180 }
        ListElement { name: "King's Cross"; address: "Euston Road, N1C"; category: "Station"; latitude: 51.5308; longitude: -0.1238 }
        ListElement { name: "South Bank"; address: "Belvedere Road, SE1"; category: "Work"; latitude: 51.5060; longitude: -0.1140 }
        ListElement { name: "Victoria Hub"; address: "Knightsbridge, SW1"; category: "Charge"; latitude: 51.4975; longitude: -0.1580 }
        ListElement { name: "Hyde Park"; address: "Serpentine Road, W2"; category: "Scenic"; latitude: 51.5073; longitude: -0.1657 }
        ListElement { name: "Tower Bridge"; address: "Tower Bridge Road, SE1"; category: "Scenic"; latitude: 51.5055; longitude: -0.0754 }
    }

    function hasNavigationState() {
        return root.navigationState !== null && root.navigationState !== undefined
    }

    function syncFromNavigationState() {
        if (!hasNavigationState())
            return

        var state = root.navigationState
        root.syncingNavigationState = true
        root.routeMode = state.routeMode
        root.navigationActive = state.navigationActive
        root.routeResolving = state.routeResolving
        root.trafficVisible = state.trafficVisible
        root.showPois = state.showPois
        root.headingUp = state.headingUp
        root.mapDepthEnabled = state.mapDepthEnabled
        root.routeProgress = Math.max(0, Math.min(1, Number(state.routeProgress)))
        root.activeInputRole = state.activeInputRole
        root.startQuery = state.startQuery
        root.destinationQuery = state.destinationQuery
        root.startName = state.startName
        root.startAddress = state.startAddress
        root.destinationName = state.destinationName
        root.destinationAddress = state.destinationAddress
        root.routeStatusText = state.routeStatusText
        root.pendingRouteAction = state.pendingRouteAction

        if (state.startCoordinate)
            root.startCoordinate = state.startCoordinate
        if (state.destinationCoordinate)
            root.destinationCoordinate = state.destinationCoordinate

        root.syncingNavigationState = false
    }

    function writeNavigationState() {
        if (root.syncingNavigationState || !hasNavigationState())
            return

        var state = root.navigationState
        state.routeMode = root.routeMode
        state.navigationActive = root.navigationActive
        state.routeResolving = root.routeResolving
        state.trafficVisible = root.trafficVisible
        state.showPois = root.showPois
        state.headingUp = root.headingUp
        state.mapDepthEnabled = root.mapDepthEnabled
        state.routeProgress = root.routeProgress
        state.activeInputRole = root.activeInputRole
        state.startQuery = root.startQuery
        state.destinationQuery = root.destinationQuery
        state.startName = root.startName
        state.startAddress = root.startAddress
        state.destinationName = root.destinationName
        state.destinationAddress = root.destinationAddress
        state.routeStatusText = root.routeStatusText
        state.pendingRouteAction = root.pendingRouteAction
        state.startCoordinate = root.startCoordinate
        state.destinationCoordinate = root.destinationCoordinate
    }

    function normalizedText(text) {
        return String(text || "").toLowerCase().trim()
    }

    function activeSearchText() {
        return root.activeInputRole === "start" ? root.startQuery : root.destinationQuery
    }

    function routeModeName(mode) {
        if (mode === 1)
            return "Eco"
        if (mode === 2)
            return "Scenic"
        return "Fast"
    }

    function routeModeLabel() {
        return routeModeName(routeMode)
    }

    function parseCoordinate(text) {
        var cleaned = String(text || "").trim()
        var match = cleaned.match(/(-?\d+(?:\.\d+)?)\s*[, ]\s*(-?\d+(?:\.\d+)?)/)
        if (!match)
            return null

        var lat = Number(match[1])
        var lon = Number(match[2])
        if (!isFinite(lat) || !isFinite(lon) || Math.abs(lat) > 90 || Math.abs(lon) > 180)
            return null

        return QtPositioning.coordinate(lat, lon)
    }

    function coordinateLabel(coordinate) {
        return coordinate.latitude.toFixed(5) + ", " + coordinate.longitude.toFixed(5)
    }

    function placeIndexFor(text) {
        var query = normalizedText(text)
        if (query.length === 0)
            return -1

        for (var i = 0; i < placeModel.count; ++i) {
            var place = placeModel.get(i)
            if (normalizedText(place.name) === query || normalizedText(place.address) === query)
                return i
        }

        return -1
    }

    function matchesPlace(index) {
        var query = normalizedText(activeSearchText())
        if (query.length === 0)
            return true

        var place = placeModel.get(index)
        return normalizedText(place.name).indexOf(query) !== -1
                || normalizedText(place.address).indexOf(query) !== -1
                || normalizedText(place.category).indexOf(query) !== -1
    }

    function setEndpoint(role, coordinate, name, address) {
        if (role === "start") {
            startCoordinate = coordinate
            startName = name
            startAddress = address.length > 0 ? address : coordinateLabel(coordinate)
            startQuery = name
        } else {
            destinationCoordinate = coordinate
            destinationName = name
            destinationAddress = address.length > 0 ? address : coordinateLabel(coordinate)
            destinationQuery = name
        }
    }

    function selectPlace(index) {
        var place = placeModel.get(Math.max(0, Math.min(index, placeModel.count - 1)))
        setEndpoint(activeInputRole,
                    QtPositioning.coordinate(Number(place.latitude), Number(place.longitude)),
                    place.name,
                    place.address)
        root.focus = true
        routeStatusText = "Coordinates ready"
        resetRoutePreview()
    }

    function fallbackCoordinateFor(text, role) {
        var source = String(text || role)
        var hash = 0
        for (var i = 0; i < source.length; ++i)
            hash = ((hash << 5) - hash + source.charCodeAt(i)) | 0

        var anchor = role === "start" ? destinationCoordinate : startCoordinate
        var latOffset = (((hash & 0xff) / 255.0) - 0.5) * 0.08
        var lonOffset = ((((hash >> 8) & 0xff) / 255.0) - 0.5) * 0.12
        return QtPositioning.coordinate(anchor.latitude + latOffset, anchor.longitude + lonOffset)
    }

    function addressFromLocation(location, fallback) {
        if (location && location.address && location.address.text && location.address.text.length > 0)
            return location.address.text
        return fallback
    }

    function resolveEndpoint(role, text) {
        var query = String(text || "").trim()
        if (query.length === 0)
            return true

        var parsed = parseCoordinate(query)
        if (parsed !== null) {
            setEndpoint(role, parsed, role === "start" ? "Start point" : "Destination", coordinateLabel(parsed))
            return true
        }

        var placeIndex = placeIndexFor(query)
        if (placeIndex >= 0) {
            var place = placeModel.get(placeIndex)
            setEndpoint(role,
                        QtPositioning.coordinate(Number(place.latitude), Number(place.longitude)),
                        place.name,
                        place.address)
            return true
        }

        if (role === "start") {
            pendingStartGeocode = true
            startGeocode.cancel()
            startGeocode.query = query
            startGeocode.update()
        } else {
            pendingDestinationGeocode = true
            destinationGeocode.cancel()
            destinationGeocode.query = query
            destinationGeocode.update()
        }

        return false
    }

    function consumeGeocode(role, model) {
        if ((role === "start" && !pendingStartGeocode) || (role === "destination" && !pendingDestinationGeocode))
            return

        if (model.count > 0) {
            var location = model.get(0)
            var query = role === "start" ? startQuery : destinationQuery
            setEndpoint(role, location.coordinate, query, addressFromLocation(location, query))
        } else {
            consumeGeocodeFallback(role)
            return
        }

        if (role === "start")
            pendingStartGeocode = false
        else
            pendingDestinationGeocode = false

        routeStatusText = "Coordinates ready"
        finalizeRouteActionIfReady()
    }

    function consumeGeocodeFallback(role) {
        if ((role === "start" && !pendingStartGeocode) || (role === "destination" && !pendingDestinationGeocode))
            return

        var query = role === "start" ? startQuery : destinationQuery
        var coordinate = fallbackCoordinateFor(query, role)
        setEndpoint(role, coordinate, query, "Estimated: " + coordinateLabel(coordinate))

        if (role === "start")
            pendingStartGeocode = false
        else
            pendingDestinationGeocode = false

        routeStatusText = "Offline coordinate estimate"
        finalizeRouteActionIfReady()
    }

    function resolveRoute(action) {
        pendingRouteAction = action
        routeResolving = true
        routeStatusText = "Resolving coordinates"
        pendingStartGeocode = false
        pendingDestinationGeocode = false

        var startResolved = resolveEndpoint("start", startQuery)
        var destinationResolved = resolveEndpoint("destination", destinationQuery)

        if (startResolved && destinationResolved)
            finalizeRouteActionIfReady()
        else
            geocodeFallbackTimer.restart()
    }

    function finalizeRouteActionIfReady() {
        if (pendingStartGeocode || pendingDestinationGeocode)
            return

        geocodeFallbackTimer.stop()
        routeResolving = false
        routeProgress = 0
        navigationActive = false
        fitTimer.restart()

        if (pendingRouteAction === "navigate") {
            navigationActive = true
            headingUp = true
            mapView.followNavigation()
        }
    }

    function previewRoute() {
        resolveRoute("preview")
    }

    function navigateRoute() {
        if (navigationActive) {
            routeResolving = false
            navigationActive = false
            mapView.fitRoute()
            return
        }

        resolveRoute("navigate")
    }

    function resetRoutePreview() {
        routeResolving = false
        navigationActive = false
        routeProgress = 0
        fitTimer.restart()
    }

    function routePoint(a, b, t, offset) {
        var dLat = b.latitude - a.latitude
        var dLon = b.longitude - a.longitude
        var length = Math.max(0.00001, Math.sqrt(dLat * dLat + dLon * dLon))
        var pLat = -dLon / length
        var pLon = dLat / length
        return QtPositioning.coordinate(a.latitude + dLat * t + pLat * offset,
                                      a.longitude + dLon * t + pLon * offset)
    }

    function buildRoutePath(start, destination, mode) {
        var directSpan = Math.max(Math.abs(destination.latitude - start.latitude),
                                  Math.abs(destination.longitude - start.longitude))
        var curve = Math.max(0.0025, Math.min(0.035, directSpan * 0.42))

        if (mode === 1) {
            return [
                start,
                routePoint(start, destination, 0.22, -curve * 0.32),
                routePoint(start, destination, 0.48, -curve * 0.18),
                routePoint(start, destination, 0.72, -curve * 0.08),
                destination
            ]
        }

        if (mode === 2) {
            return [
                start,
                routePoint(start, destination, 0.18, curve * 0.48),
                routePoint(start, destination, 0.38, curve * 0.90),
                routePoint(start, destination, 0.60, curve * 0.62),
                routePoint(start, destination, 0.82, curve * 0.34),
                destination
            ]
        }

        return [
            start,
            routePoint(start, destination, 0.34, curve * 0.12),
            routePoint(start, destination, 0.68, -curve * 0.10),
            destination
        ]
    }

    function interpolateCoordinate(a, b, amount) {
        return QtPositioning.coordinate(a.latitude + (b.latitude - a.latitude) * amount,
                                      a.longitude + (b.longitude - a.longitude) * amount)
    }

    function coordinateAtProgress(path, progress) {
        if (!path || path.length === 0)
            return startCoordinate
        if (path.length === 1 || progress <= 0)
            return path[0]
        if (progress >= 1)
            return path[path.length - 1]

        var scaled = progress * (path.length - 1)
        var index = Math.floor(scaled)
        return interpolateCoordinate(path[index], path[index + 1], scaled - index)
    }

    function routeBearingAtProgress(path, progress) {
        if (!path || path.length < 2)
            return bearingBetween(startCoordinate, destinationCoordinate)

        var scaled = Math.max(0, Math.min(1, progress)) * (path.length - 1)
        var index = Math.floor(scaled)
        if (index >= path.length - 1)
            index = path.length - 2

        return bearingBetween(path[index], path[index + 1])
    }

    function progressPath(path, progress) {
        var result = []
        if (!path || path.length === 0)
            return result

        result.push(path[0])
        if (progress <= 0)
            return result
        if (progress >= 1)
            return path

        var scaled = progress * (path.length - 1)
        var lastWholeIndex = Math.floor(scaled)
        for (var i = 1; i <= lastWholeIndex; ++i)
            result.push(path[i])

        if (lastWholeIndex < path.length - 1)
            result.push(interpolateCoordinate(path[lastWholeIndex], path[lastWholeIndex + 1], scaled - lastWholeIndex))

        return result
    }

    function distanceBetween(a, b) {
        var earthMiles = 3958.7613
        var lat1 = a.latitude * Math.PI / 180.0
        var lat2 = b.latitude * Math.PI / 180.0
        var dLat = (b.latitude - a.latitude) * Math.PI / 180.0
        var dLon = (b.longitude - a.longitude) * Math.PI / 180.0
        var h = Math.sin(dLat / 2) * Math.sin(dLat / 2)
                + Math.cos(lat1) * Math.cos(lat2) * Math.sin(dLon / 2) * Math.sin(dLon / 2)
        return earthMiles * 2 * Math.atan2(Math.sqrt(h), Math.sqrt(1 - h))
    }

    function pathMiles(path) {
        var miles = 0
        for (var i = 1; path && i < path.length; ++i)
            miles += distanceBetween(path[i - 1], path[i])
        return Math.max(0.1, miles)
    }

    function minutesFor(miles, mode) {
        var speed = mode === 0 ? 34 : (mode === 1 ? 29 : 23)
        return Math.max(1, miles / speed * 60.0 + (mode === 2 ? 4 : (mode === 1 ? 2 : 0)))
    }

    function formatDistance(miles) {
        if (miles >= 1.0)
            return miles.toFixed(1) + " mi"
        return Math.round(miles * 5280) + " ft"
    }

    function formatMinutes(minutes) {
        if (minutes >= 60)
            return Math.floor(minutes / 60) + "h " + Math.round(minutes % 60) + "m"
        return Math.max(1, Math.round(minutes)) + " min"
    }

    function routeChargeText(mode, miles) {
        var rate = mode === 1 ? 0.72 : (mode === 2 ? 0.94 : 1.05)
        return "-" + Math.max(1, Math.round(miles * rate)) + "%"
    }

    function bearingBetween(a, b) {
        var lat1 = a.latitude * Math.PI / 180.0
        var lat2 = b.latitude * Math.PI / 180.0
        var deltaLon = (b.longitude - a.longitude) * Math.PI / 180.0
        var y = Math.sin(deltaLon) * Math.cos(lat2)
        var x = Math.cos(lat1) * Math.sin(lat2) - Math.sin(lat1) * Math.cos(lat2) * Math.cos(deltaLon)
        return (Math.atan2(y, x) * 180.0 / Math.PI + 360.0) % 360.0
    }

    function maneuverText(offset) {
        var step = Math.min(3, Math.floor(routeProgress * 4) + offset)
        var action = routeMode === 2
                ? ["Take the riverside road", "Keep left by the park", "Continue through the scenic curve", "Arrive at " + destinationName]
                : (routeMode === 1
                   ? ["Start smoothly toward " + destinationName, "Keep a steady speed", "Use the lower-consumption road", "Arrive at " + destinationName]
                   : ["Head toward " + destinationName, "Take the direct connector", "Keep right on the fastest road", "Arrive at " + destinationName])
        return action[step]
    }

    function maneuverTurnOffset(offset) {
        var text = maneuverText(offset).toLowerCase()
        if (text.indexOf("left") !== -1)
            return -45
        if (text.indexOf("right") !== -1)
            return 45
        return 0
    }

    function maneuverIcon(offset) {
        var icons = routeMode === 2
                ? ["Front Arrow.svg", "left-arrow.svg", "Straight Arrow.svg", "Navigation Icon.svg"]
                : (routeMode === 1
                   ? ["Straight Arrow.svg", "Front Arrow.svg", "Straight Arrow.svg", "Navigation Icon.svg"]
                   : ["Front Arrow.svg", "Straight Arrow.svg", "Back Arrow.svg", "Navigation Icon.svg"])
        var step = Math.min(3, Math.floor(routeProgress * 4) + offset)
        return "qrc:/assets/icons/" + icons[step]
    }

    Timer {
        id: geocodeFallbackTimer
        interval: 3800
        repeat: false
        onTriggered: {
            root.consumeGeocodeFallback("start")
            root.consumeGeocodeFallback("destination")
        }
    }

    LocalApp.MapView {
        id: mapView
        anchors.fill: parent
        routePath: root.activeRoutePath
        traveledPath: root.traveledRoutePath
        currentCoordinate: root.currentCoordinate
        startCoordinate: root.startCoordinate
        startName: root.startName
        destinationCoordinate: root.destinationCoordinate
        destinationName: root.destinationName
        navigationActive: root.navigationActive
        navigationMarkerRotation: root.navigationMarkerRotation
        trafficVisible: root.trafficVisible
        showPois: root.showPois
        headingUp: root.headingUp
        mapDepthEnabled: root.mapDepthEnabled
    }

    Timer {
        id: fitTimer
        interval: 30
        repeat: false
        onTriggered: mapView.fitRoute()
    }

    Timer {
        id: navigationTimer
        interval: 90
        repeat: true
        running: root.navigationActive
        onTriggered: {
            root.routeProgress = Math.min(1.0, root.routeProgress + 0.0042)
            mapView.followNavigation()
            if (root.routeProgress >= 1.0)
                root.navigationActive = false
        }
    }

    Component.onCompleted: {
        syncFromNavigationState()
        fitTimer.start()

        if (routeResolving)
            Qt.callLater(function() { root.resolveRoute(root.pendingRouteAction) })
    }

    Rectangle {
        id: searchBox
        z: 5
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.leftMargin: 16
        anchors.topMargin: 16
        width: root.compact ? Math.max(210, parent.width - 84) : Math.min(440, parent.width * 0.42)
        height: 92
        radius: 18
        color: Styles.panel
        border.color: Styles.line
        border.width: 1

        ColumnLayout {
            anchors.fill: parent
            anchors.leftMargin: 14
            anchors.rightMargin: 14
            anchors.topMargin: 10
            anchors.bottomMargin: 10
            spacing: 6

            PlannerField {
                id: startFieldRow
                Layout.fillWidth: true
                marker: "A"
                inputRole: "start"
                textValue: root.startQuery
                onEdited: function(value) { root.startQuery = value }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 1
                color: Styles.line
            }

            PlannerField {
                id: destinationFieldRow
                Layout.fillWidth: true
                marker: "B"
                inputRole: "destination"
                textValue: root.destinationQuery
                onEdited: function(value) { root.destinationQuery = value }
            }
        }
    }

    Column {
        id: searchResults
        z: 6
        anchors.left: searchBox.left
        anchors.right: searchBox.right
        anchors.top: searchBox.bottom
        anchors.topMargin: 8
        spacing: 6
        visible: !root.compact && (startFieldRow.fieldFocus || destinationFieldRow.fieldFocus)

        Repeater {
            model: placeModel.count
            delegate: PlaceResult {
                id: placeResultDelegate

                required property int index

                width: searchResults.width
                placeIndex: placeResultDelegate.index
                visible: root.matchesPlace(placeResultDelegate.index)
                height: visible ? 46 : 0
            }
        }
    }

    Row {
        id: modeRow
        z: 5
        anchors.left: searchBox.right
        anchors.leftMargin: 10
        anchors.top: searchBox.top
        spacing: 8
        visible: !root.compact && parent.width > 760

        ModePill { label: "Fast"; selected: root.routeMode === 0; onClicked: root.routeMode = 0 }
        ModePill { label: "Eco"; selected: root.routeMode === 1; onClicked: root.routeMode = 1 }
        ModePill { label: "Scenic"; selected: root.routeMode === 2; onClicked: root.routeMode = 2 }
    }

    Column {
        id: controlStack
        z: 5
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.rightMargin: 16
        anchors.topMargin: 16
        spacing: 8

        MapRoundButton { label: "+"; onClicked: mapView.zoomIn() }
        MapRoundButton { label: "-"; onClicked: mapView.zoomOut() }
        MapRoundButton { label: root.headingUp ? "HDG" : "N"; onClicked: root.headingUp = !root.headingUp }
        MapRoundButton { iconSource: Styles.iconPath("Navigation Icon.svg"); onClicked: mapView.followNavigation() }
    }

    Rectangle {
        id: routeOptions
        z: 5
        visible: !root.compact && parent.width > 820
        anchors.right: controlStack.left
        anchors.rightMargin: 10
        anchors.top: controlStack.top
        width: Math.min(300, parent.width * 0.30)
        height: 272
        radius: 18
        color: Styles.panel
        border.color: Styles.line
        border.width: 1

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 8

            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: "Route planner"
                    color: Styles.text
                    font.pixelSize: 13
                    font.weight: Font.Bold
                }
                Item { Layout.fillWidth: true }
                Text {
                    text: root.routeStatusText
                    color: Styles.textMuted
                    font.pixelSize: 9
                    font.weight: Font.Bold
                    elide: Text.ElideRight
                    Layout.maximumWidth: 118
                }
            }

            PlannerEndpoint {
                Layout.fillWidth: true
                marker: "A"
                title: root.startName
                coordinateText: root.coordinateLabel(root.startCoordinate)
            }

            PlannerEndpoint {
                Layout.fillWidth: true
                marker: "B"
                title: root.destinationName
                coordinateText: root.coordinateLabel(root.destinationCoordinate)
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 1
                color: Styles.line
            }

            RouteChoiceRow { Layout.fillWidth: true; Layout.preferredHeight: 42; mode: 0 }
            RouteChoiceRow { Layout.fillWidth: true; Layout.preferredHeight: 42; mode: 1 }
            RouteChoiceRow { Layout.fillWidth: true; Layout.preferredHeight: 42; mode: 2 }
        }
    }

    Rectangle {
        id: guidanceCard
        z: 5
        visible: root.navigationActive && !root.compact
        anchors.left: routeCard.left
        anchors.bottom: routeCard.top
        anchors.bottomMargin: 10
        width: routeCard.width
        height: 96
        radius: 18
        color: Styles.panel
        border.color: Styles.line
        border.width: 1

        RowLayout {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 12

            Rectangle {
                Layout.preferredWidth: 48
                Layout.preferredHeight: 48
                radius: 24
                color: Styles.text

                Image {
                    anchors.centerIn: parent
                    width: 22
                    height: 22
                    source: root.maneuverIcon(0)
                    opacity: 0.94
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4

                Text {
                    text: root.maneuverText(0)
                    color: Styles.text
                    font.pixelSize: 14
                    font.weight: Font.Bold
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }

                Text {
                    text: "Then " + root.maneuverText(1)
                    color: Styles.textMuted
                    font.pixelSize: 10
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }

                RowLayout {
                    Layout.fillWidth: true
                    MetricBlock { value: root.formatDistance(root.remainingMiles); label: "Left" }
                    MetricBlock { value: root.formatMinutes(root.remainingMinutes); label: "ETA" }
                    MetricBlock { value: root.liveSpeed + " mph"; label: "Speed" }
                }
            }
        }
    }

    Rectangle {
        id: routeCard
        z: 5
        visible: !root.navigationActive
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.leftMargin: root.compact ? 10 : 16
        anchors.bottomMargin: root.compact ? 10 : 16
        width: root.compact ? Math.min(parent.width - 20, 300) : Math.min(500, parent.width * 0.43)
        height: root.compact ? 92 : 152
        radius: root.compact ? 14 : 18
        color: Styles.panel
        border.color: Styles.line
        border.width: 1

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: root.compact ? 10 : 14
            spacing: root.compact ? 5 : 8

            RowLayout {
                Layout.fillWidth: true
                spacing: root.compact ? 6 : 10

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        text: root.startName + " to " + root.destinationName
                        color: Styles.text
                        font.pixelSize: root.compact ? 11 : 15
                        font.weight: Font.Bold
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }

                    Text {
                        text: root.compact
                              ? root.routeModeLabel() + " | " + root.formatDistance(root.totalMiles) + " | " + root.formatMinutes(root.totalMinutes)
                              : root.routeModeLabel() + " route | " + root.coordinateLabel(root.startCoordinate) + " -> " + root.coordinateLabel(root.destinationCoordinate)
                        color: Styles.textMuted
                        font.pixelSize: root.compact ? 8 : 9
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                }

                ActionButton {
                    label: "Preview"
                    active: false
                    onClicked: root.previewRoute()
                }

                ActionButton {
                    label: root.navigationActive ? "End" : "Navigate"
                    active: true
                    onClicked: root.navigateRoute()
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 4
                radius: 2
                color: Styles.line

                Rectangle {
                    width: Math.max(6, parent.width * root.routeProgress)
                    height: parent.height
                    radius: 2
                    color: "#1f8f68"
                }
            }

            RowLayout {
                Layout.fillWidth: true
                MetricBlock { value: root.formatDistance(root.remainingMiles); label: "Distance" }
                MetricBlock { value: root.formatMinutes(root.remainingMinutes); label: "Arrival" }
                MetricBlock { value: root.routeChargeText(root.routeMode, root.totalMiles); label: "Charge" }
                MetricBlock { visible: !root.compact; value: root.routeStatusText; label: "Status" }
            }
        }
    }

    Row {
        z: 5
        anchors.left: routeCard.right
        anchors.leftMargin: 10
        anchors.bottom: routeCard.bottom
        spacing: 8
        visible: !root.navigationActive && !root.compact && parent.width > 780

        ModePill { label: "Traffic"; selected: root.trafficVisible; onClicked: root.trafficVisible = !root.trafficVisible }
        ModePill { label: "POI"; selected: root.showPois; onClicked: root.showPois = !root.showPois }
        ModePill { label: "3D"; selected: root.mapDepthEnabled; onClicked: root.mapDepthEnabled = !root.mapDepthEnabled }
    }

    component PlannerField: RowLayout {
        id: plannerField
        property string marker: ""
        property string inputRole: "destination"
        property string textValue: ""
        property alias fieldFocus: fieldInput.activeFocus
        signal edited(string value)
        spacing: 9

        Rectangle {
            Layout.preferredWidth: 22
            Layout.preferredHeight: 22
            radius: 11
            color: fieldInput.activeFocus ? Styles.text : Styles.panelAlt
            border.color: Styles.line

            Text {
                anchors.centerIn: parent
                text: plannerField.marker
                color: fieldInput.activeFocus ? Styles.buttonText : Styles.text
                font.pixelSize: 10
                font.weight: Font.Bold
            }
        }

        TextField {
            id: fieldInput
            Layout.fillWidth: true
            text: plannerField.textValue
            placeholderText: plannerField.marker === "A" ? "Start" : "Destination"
            background: null
            color: Styles.text
            placeholderTextColor: Styles.textMuted
            font.pixelSize: 12
            inputMethodHints: Qt.ImhNoPredictiveText
            onTextChanged: plannerField.edited(text)
            onActiveFocusChanged: if (activeFocus) root.activeInputRole = plannerField.inputRole
            onAccepted: root.previewRoute()
        }
    }

    component PlannerEndpoint: RowLayout {
        id: plannerEndpoint

        property string marker: ""
        property string title: ""
        property string coordinateText: ""
        spacing: 8

        Rectangle {
            Layout.preferredWidth: 20
            Layout.preferredHeight: 20
            radius: 10
            color: Styles.text

            Text {
                anchors.centerIn: parent
                text: plannerEndpoint.marker
                color: Styles.buttonText
                font.pixelSize: 9
                font.weight: Font.Bold
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            Text {
                text: plannerEndpoint.title
                color: Styles.text
                font.pixelSize: 10
                font.weight: Font.Bold
                elide: Text.ElideRight
                Layout.fillWidth: true
            }
            Text {
                text: plannerEndpoint.coordinateText
                color: Styles.textMuted
                font.pixelSize: 8
                elide: Text.ElideRight
                Layout.fillWidth: true
            }
        }
    }

    component RouteChoiceRow: Rectangle {
        id: choiceRow
        property int mode: 0
        readonly property var candidatePath: root.buildRoutePath(root.startCoordinate, root.destinationCoordinate, mode)
        readonly property real candidateMiles: root.pathMiles(candidatePath)
        readonly property real candidateMinutes: root.minutesFor(candidateMiles, mode)
        readonly property bool selected: root.routeMode === mode

        radius: 12
        color: selected ? Styles.panelAlt : "transparent"
        border.color: selected ? Styles.line : "transparent"
        border.width: 1

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 10
            anchors.rightMargin: 10
            spacing: 8

            Text {
                text: root.routeModeName(choiceRow.mode)
                color: Styles.text
                font.pixelSize: 11
                font.weight: Font.Bold
                Layout.preferredWidth: 54
            }

            Text {
                text: root.formatDistance(choiceRow.candidateMiles)
                color: Styles.textMuted
                font.pixelSize: 9
                font.weight: Font.Bold
                Layout.fillWidth: true
            }

            Text {
                text: root.formatMinutes(choiceRow.candidateMinutes)
                color: Styles.textMuted
                font.pixelSize: 9
                font.weight: Font.Bold
                Layout.preferredWidth: 48
                horizontalAlignment: Text.AlignRight
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.routeMode = choiceRow.mode
        }
    }

    component PlaceResult: Rectangle {
        id: placeResult
        property int placeIndex: 0
        readonly property var placeInfo: placeModel.get(placeIndex)

        radius: 14
        color: Styles.panel
        border.color: Styles.line
        border.width: 1
        opacity: visible ? 1 : 0

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            spacing: 10

            Text {
                text: root.activeInputRole === "start" ? "A" : "B"
                color: Styles.text
                font.pixelSize: 11
                font.weight: Font.Bold
                Layout.preferredWidth: 18
                horizontalAlignment: Text.AlignHCenter
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                Text {
                    text: placeResult.placeInfo.name
                    color: Styles.text
                    font.pixelSize: 11
                    font.weight: Font.Bold
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }

                Text {
                    text: placeResult.placeInfo.address
                    color: Styles.textMuted
                    font.pixelSize: 9
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
            }

            Text {
                text: root.coordinateLabel(QtPositioning.coordinate(Number(placeResult.placeInfo.latitude), Number(placeResult.placeInfo.longitude)))
                color: Styles.textMuted
                font.pixelSize: 8
                font.weight: Font.Bold
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.selectPlace(placeResult.placeIndex)
        }
    }

    component MetricBlock: ColumnLayout {
        id: metricBlock
        property string value: ""
        property string label: ""
        spacing: 0
        Layout.minimumWidth: 58

        Text {
            text: metricBlock.value
            color: Styles.text
            font.pixelSize: root.compact ? 9 : 11
            font.weight: Font.Bold
            elide: Text.ElideRight
            Layout.fillWidth: true
        }

        Text {
            text: metricBlock.label
            color: Styles.textMuted
            font.pixelSize: root.compact ? 7 : 8
            font.weight: Font.Medium
            elide: Text.ElideRight
            Layout.fillWidth: true
        }
    }

    component ModePill: Rectangle {
        id: modePill
        property string label: ""
        property bool selected: false
        signal clicked()

        width: Math.max(46, modeLabel.implicitWidth + 22)
        height: 32
        radius: 16
        color: selected ? Styles.text : Styles.panel
        border.color: selected ? Styles.text : Styles.line
        border.width: 1

        Text {
            id: modeLabel
            anchors.centerIn: parent
            text: modePill.label
            color: modePill.selected ? Styles.buttonText : Styles.text
            font.pixelSize: 10
            font.weight: Font.Bold
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: modePill.clicked()
        }
    }

    component MapRoundButton: Rectangle {
        id: roundButton
        property string label: ""
        property string iconSource: ""
        signal clicked()

        width: 38
        height: 38
        radius: 19
        color: Styles.panel
        border.color: Styles.line
        border.width: 1

        Image {
            anchors.centerIn: parent
            width: 16
            height: 16
            source: roundButton.iconSource
            visible: roundButton.iconSource.length > 0
            opacity: 0.78
        }

        Text {
            anchors.centerIn: parent
            text: roundButton.label
            visible: roundButton.iconSource.length === 0
            color: Styles.text
            font.pixelSize: roundButton.label.length > 1 ? 9 : 18
            font.weight: Font.Bold
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: roundButton.clicked()
        }
    }

    component ActionButton: Rectangle {
        id: actionButton
        property string label: ""
        property bool active: false
        signal clicked()

        Layout.preferredWidth: root.compact ? (active ? 72 : 58) : (active ? 92 : 78)
        Layout.preferredHeight: root.compact ? 26 : 32
        radius: 16
        color: active ? Styles.text : Styles.panelAlt
        border.color: active ? Styles.text : Styles.line
        border.width: 1

        Text {
            anchors.centerIn: parent
            text: actionButton.label
            color: actionButton.active ? Styles.buttonText : Styles.text
            font.pixelSize: root.compact ? 9 : 10
            font.weight: Font.Bold
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: actionButton.clicked()
        }
    }
}
