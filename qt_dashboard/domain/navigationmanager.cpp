#include "navigationmanager.h"

#include <algorithm>
#include <QtGlobal>

NavigationManager::NavigationManager(QObject *parent)
    : QObject(parent)
{}

int NavigationManager::routeMode() const { return m_routeMode; }
bool NavigationManager::navigationActive() const { return m_navigationActive; }
bool NavigationManager::routeResolving() const { return m_routeResolving; }
bool NavigationManager::trafficVisible() const { return m_trafficVisible; }
bool NavigationManager::showPois() const { return m_showPois; }
bool NavigationManager::headingUp() const { return m_headingUp; }
bool NavigationManager::mapDepthEnabled() const { return m_mapDepthEnabled; }
double NavigationManager::routeProgress() const { return m_routeProgress; }
QString NavigationManager::activeInputRole() const { return m_activeInputRole; }
QString NavigationManager::startQuery() const { return m_startQuery; }
QString NavigationManager::destinationQuery() const { return m_destinationQuery; }
QString NavigationManager::startName() const { return m_startName; }
QString NavigationManager::startAddress() const { return m_startAddress; }
QString NavigationManager::destinationName() const { return m_destinationName; }
QString NavigationManager::destinationAddress() const { return m_destinationAddress; }
QString NavigationManager::routeStatusText() const { return m_routeStatusText; }
QString NavigationManager::pendingRouteAction() const { return m_pendingRouteAction; }
QVariant NavigationManager::startCoordinate() const { return m_startCoordinate; }
QVariant NavigationManager::destinationCoordinate() const { return m_destinationCoordinate; }
QString NavigationManager::nextInstruction() const { return m_nextInstruction; }
double NavigationManager::distanceRemainingKm() const { return m_distanceRemainingKm; }
int NavigationManager::etaMinutes() const { return m_etaMinutes; }
int NavigationManager::speedLimit() const { return m_speedLimit; }

void NavigationManager::setRouteMode(int value)
{
    const int clamped = std::max(0, std::min(2, value));
    if (m_routeMode == clamped)
        return;
    m_routeMode = clamped;
    emit routeModeChanged();
}

void NavigationManager::setNavigationActive(bool value)
{
    if (m_navigationActive == value)
        return;
    m_navigationActive = value;
    emit navigationActiveChanged();
}

void NavigationManager::setRouteResolving(bool value)
{
    if (m_routeResolving == value)
        return;
    m_routeResolving = value;
    emit routeResolvingChanged();
}

void NavigationManager::setTrafficVisible(bool value)
{
    if (m_trafficVisible == value)
        return;
    m_trafficVisible = value;
    emit trafficVisibleChanged();
}

void NavigationManager::setShowPois(bool value)
{
    if (m_showPois == value)
        return;
    m_showPois = value;
    emit showPoisChanged();
}

void NavigationManager::setHeadingUp(bool value)
{
    if (m_headingUp == value)
        return;
    m_headingUp = value;
    emit headingUpChanged();
}

void NavigationManager::setMapDepthEnabled(bool value)
{
    if (m_mapDepthEnabled == value)
        return;
    m_mapDepthEnabled = value;
    emit mapDepthEnabledChanged();
}

void NavigationManager::setRouteProgress(double value)
{
    const double clamped = std::max(0.0, std::min(1.0, value));
    if (qAbs(m_routeProgress - clamped) < 0.0001)
        return;
    m_routeProgress = clamped;
    emit routeProgressChanged();
}

void NavigationManager::setActiveInputRole(const QString &value)
{
    if (m_activeInputRole == value)
        return;
    m_activeInputRole = value;
    emit activeInputRoleChanged();
}

void NavigationManager::setStartQuery(const QString &value)
{
    if (m_startQuery == value)
        return;
    m_startQuery = value;
    emit startQueryChanged();
}

void NavigationManager::setDestinationQuery(const QString &value)
{
    if (m_destinationQuery == value)
        return;
    m_destinationQuery = value;
    emit destinationQueryChanged();
}

void NavigationManager::setStartName(const QString &value)
{
    if (m_startName == value)
        return;
    m_startName = value;
    emit startNameChanged();
}

void NavigationManager::setStartAddress(const QString &value)
{
    if (m_startAddress == value)
        return;
    m_startAddress = value;
    emit startAddressChanged();
}

void NavigationManager::setDestinationName(const QString &value)
{
    if (m_destinationName == value)
        return;
    m_destinationName = value;
    emit destinationNameChanged();
}

void NavigationManager::setDestinationAddress(const QString &value)
{
    if (m_destinationAddress == value)
        return;
    m_destinationAddress = value;
    emit destinationAddressChanged();
}

void NavigationManager::setRouteStatusText(const QString &value)
{
    if (m_routeStatusText == value)
        return;
    m_routeStatusText = value;
    emit routeStatusTextChanged();
}

void NavigationManager::setPendingRouteAction(const QString &value)
{
    if (m_pendingRouteAction == value)
        return;
    m_pendingRouteAction = value;
    emit pendingRouteActionChanged();
}

void NavigationManager::setStartCoordinate(const QVariant &value)
{
    if (m_startCoordinate == value)
        return;
    m_startCoordinate = value;
    emit startCoordinateChanged();
}

void NavigationManager::setDestinationCoordinate(const QVariant &value)
{
    if (m_destinationCoordinate == value)
        return;
    m_destinationCoordinate = value;
    emit destinationCoordinateChanged();
}

void NavigationManager::advanceSimulation(int vehicleSpeed)
{
    Q_UNUSED(vehicleSpeed);

    if (m_navigationActive) {
        const double remaining = std::max(0.0, 5.5 * (1.0 - m_routeProgress));
        const int eta = std::max(0, qRound(10.0 * (1.0 - m_routeProgress)));
        const QString instruction = m_routeProgress > 0.68
                ? QStringLiteral("Keep right for destination")
                : (m_routeProgress > 0.34
                   ? QStringLiteral("In 700 m turn right")
                   : QStringLiteral("Continue straight"));
        setGuidance(instruction, remaining, eta);
        setRouteStatusText(QStringLiteral("Guidance active"));
    } else {
        setGuidance(QStringLiteral("Route ready"), 5.5, 10);
        if (!m_routeResolving)
            setRouteStatusText(QStringLiteral("Ready"));
    }

    setSpeedLimit((m_routeMode == 1) ? 55 : 65);
}

void NavigationManager::setGuidance(const QString &instruction, double distanceKm, int etaMinutes)
{
    if (m_nextInstruction == instruction
        && qAbs(m_distanceRemainingKm - distanceKm) < 0.01
        && m_etaMinutes == etaMinutes) {
        return;
    }

    m_nextInstruction = instruction;
    m_distanceRemainingKm = distanceKm;
    m_etaMinutes = etaMinutes;
    emit routeGuidanceChanged();
}

void NavigationManager::setSpeedLimit(int value)
{
    if (m_speedLimit == value)
        return;
    m_speedLimit = value;
    emit speedLimitChanged();
}
