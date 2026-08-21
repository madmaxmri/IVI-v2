#ifndef NAVIGATIONMANAGER_H
#define NAVIGATIONMANAGER_H

#include <QObject>
#include <QString>
#include <QVariant>

class NavigationManager : public QObject
{
    Q_OBJECT

    Q_PROPERTY(int routeMode READ routeMode WRITE setRouteMode NOTIFY routeModeChanged)
    Q_PROPERTY(bool navigationActive READ navigationActive WRITE setNavigationActive NOTIFY navigationActiveChanged)
    Q_PROPERTY(bool routeResolving READ routeResolving WRITE setRouteResolving NOTIFY routeResolvingChanged)
    Q_PROPERTY(bool trafficVisible READ trafficVisible WRITE setTrafficVisible NOTIFY trafficVisibleChanged)
    Q_PROPERTY(bool showPois READ showPois WRITE setShowPois NOTIFY showPoisChanged)
    Q_PROPERTY(bool headingUp READ headingUp WRITE setHeadingUp NOTIFY headingUpChanged)
    Q_PROPERTY(bool mapDepthEnabled READ mapDepthEnabled WRITE setMapDepthEnabled NOTIFY mapDepthEnabledChanged)
    Q_PROPERTY(double routeProgress READ routeProgress WRITE setRouteProgress NOTIFY routeProgressChanged)
    Q_PROPERTY(QString activeInputRole READ activeInputRole WRITE setActiveInputRole NOTIFY activeInputRoleChanged)
    Q_PROPERTY(QString startQuery READ startQuery WRITE setStartQuery NOTIFY startQueryChanged)
    Q_PROPERTY(QString destinationQuery READ destinationQuery WRITE setDestinationQuery NOTIFY destinationQueryChanged)
    Q_PROPERTY(QString startName READ startName WRITE setStartName NOTIFY startNameChanged)
    Q_PROPERTY(QString startAddress READ startAddress WRITE setStartAddress NOTIFY startAddressChanged)
    Q_PROPERTY(QString destinationName READ destinationName WRITE setDestinationName NOTIFY destinationNameChanged)
    Q_PROPERTY(QString destinationAddress READ destinationAddress WRITE setDestinationAddress NOTIFY destinationAddressChanged)
    Q_PROPERTY(QString routeStatusText READ routeStatusText WRITE setRouteStatusText NOTIFY routeStatusTextChanged)
    Q_PROPERTY(QString pendingRouteAction READ pendingRouteAction WRITE setPendingRouteAction NOTIFY pendingRouteActionChanged)
    Q_PROPERTY(QVariant startCoordinate READ startCoordinate WRITE setStartCoordinate NOTIFY startCoordinateChanged)
    Q_PROPERTY(QVariant destinationCoordinate READ destinationCoordinate WRITE setDestinationCoordinate NOTIFY destinationCoordinateChanged)
    Q_PROPERTY(QString nextInstruction READ nextInstruction NOTIFY routeGuidanceChanged)
    Q_PROPERTY(double distanceRemainingKm READ distanceRemainingKm NOTIFY routeGuidanceChanged)
    Q_PROPERTY(int etaMinutes READ etaMinutes NOTIFY routeGuidanceChanged)
    Q_PROPERTY(int speedLimit READ speedLimit NOTIFY speedLimitChanged)

public:
    explicit NavigationManager(QObject *parent = nullptr);

    int routeMode() const;
    bool navigationActive() const;
    bool routeResolving() const;
    bool trafficVisible() const;
    bool showPois() const;
    bool headingUp() const;
    bool mapDepthEnabled() const;
    double routeProgress() const;
    QString activeInputRole() const;
    QString startQuery() const;
    QString destinationQuery() const;
    QString startName() const;
    QString startAddress() const;
    QString destinationName() const;
    QString destinationAddress() const;
    QString routeStatusText() const;
    QString pendingRouteAction() const;
    QVariant startCoordinate() const;
    QVariant destinationCoordinate() const;
    QString nextInstruction() const;
    double distanceRemainingKm() const;
    int etaMinutes() const;
    int speedLimit() const;

public slots:
    void setRouteMode(int value);
    void setNavigationActive(bool value);
    void setRouteResolving(bool value);
    void setTrafficVisible(bool value);
    void setShowPois(bool value);
    void setHeadingUp(bool value);
    void setMapDepthEnabled(bool value);
    void setRouteProgress(double value);
    void setActiveInputRole(const QString &value);
    void setStartQuery(const QString &value);
    void setDestinationQuery(const QString &value);
    void setStartName(const QString &value);
    void setStartAddress(const QString &value);
    void setDestinationName(const QString &value);
    void setDestinationAddress(const QString &value);
    void setRouteStatusText(const QString &value);
    void setPendingRouteAction(const QString &value);
    void setStartCoordinate(const QVariant &value);
    void setDestinationCoordinate(const QVariant &value);
    void advanceSimulation(int vehicleSpeed);

signals:
    void routeModeChanged();
    void navigationActiveChanged();
    void routeResolvingChanged();
    void trafficVisibleChanged();
    void showPoisChanged();
    void headingUpChanged();
    void mapDepthEnabledChanged();
    void routeProgressChanged();
    void activeInputRoleChanged();
    void startQueryChanged();
    void destinationQueryChanged();
    void startNameChanged();
    void startAddressChanged();
    void destinationNameChanged();
    void destinationAddressChanged();
    void routeStatusTextChanged();
    void pendingRouteActionChanged();
    void startCoordinateChanged();
    void destinationCoordinateChanged();
    void routeGuidanceChanged();
    void speedLimitChanged();

private:
    void setGuidance(const QString &instruction, double distanceKm, int etaMinutes);
    void setSpeedLimit(int value);

    int m_routeMode = 0;
    bool m_navigationActive = false;
    bool m_routeResolving = false;
    bool m_trafficVisible = true;
    bool m_showPois = true;
    bool m_headingUp = false;
    bool m_mapDepthEnabled = true;
    double m_routeProgress = 0.0;
    QString m_activeInputRole = QStringLiteral("destination");
    QString m_startQuery = QStringLiteral("Buckingham Palace, London");
    QString m_destinationQuery = QStringLiteral("Firost State");
    QString m_startName = QStringLiteral("Buckingham Palace");
    QString m_startAddress = QStringLiteral("London SW1A");
    QString m_destinationName = QStringLiteral("Firost State");
    QString m_destinationAddress = QStringLiteral("Marynska 22, 00-765");
    QString m_routeStatusText = QStringLiteral("Ready");
    QString m_pendingRouteAction = QStringLiteral("preview");
    QVariant m_startCoordinate;
    QVariant m_destinationCoordinate;
    QString m_nextInstruction = QStringLiteral("Continue on current route");
    double m_distanceRemainingKm = 5.5;
    int m_etaMinutes = 10;
    int m_speedLimit = 65;
};

#endif // NAVIGATIONMANAGER_H
