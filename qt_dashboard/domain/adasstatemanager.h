#ifndef ADASSTATEMANAGER_H
#define ADASSTATEMANAGER_H

#include <QObject>
#include <QJsonObject>
#include <QString>
#include <QVariantList>

class ADASStateManager : public QObject
{
    Q_OBJECT

    Q_PROPERTY(bool autopilotActive READ autopilotActive WRITE setAutopilotActive NOTIFY autopilotActiveChanged)
    Q_PROPERTY(QString autopilotState READ autopilotState NOTIFY autopilotStateChanged)
    Q_PROPERTY(bool laneKeepingAvailable READ laneKeepingAvailable NOTIFY laneKeepingAvailableChanged)
    Q_PROPERTY(bool laneChangeActive READ laneChangeActive NOTIFY laneChangeActiveChanged)
    Q_PROPERTY(QString laneChangeDirection READ laneChangeDirection NOTIFY laneChangeDirectionChanged)
    Q_PROPERTY(bool leftBlindSpotWarning READ leftBlindSpotWarning NOTIFY blindSpotWarningChanged)
    Q_PROPERTY(bool rightBlindSpotWarning READ rightBlindSpotWarning NOTIFY blindSpotWarningChanged)
    Q_PROPERTY(int detectedVehicleCount READ detectedVehicleCount NOTIFY detectedObjectsChanged)
    Q_PROPERTY(int pedestrianCount READ pedestrianCount NOTIFY detectedObjectsChanged)
    Q_PROPERTY(int leadVehicleDistance READ leadVehicleDistance NOTIFY leadVehicleDistanceChanged)
    Q_PROPERTY(int laneOffsetCm READ laneOffsetCm NOTIFY laneOffsetCmChanged)
    Q_PROPERTY(int speedLimit READ speedLimit NOTIFY speedLimitChanged)
    Q_PROPERTY(int controlledSpeed READ controlledSpeed NOTIFY speedControlChanged)
    Q_PROPERTY(QString speedCommand READ speedCommand NOTIFY speedControlChanged)
    Q_PROPERTY(QString laneChangeDecision READ laneChangeDecision NOTIFY laneChangeDecisionChanged)
    Q_PROPERTY(QString laneChangeReason READ laneChangeReason NOTIFY laneChangeDecisionChanged)
    Q_PROPERTY(qreal modelYaw READ modelYaw NOTIFY modelAnimationChanged)
    Q_PROPERTY(qreal modelRoll READ modelRoll NOTIFY modelAnimationChanged)
    Q_PROPERTY(QString safetyAlert READ safetyAlert NOTIFY safetyAlertChanged)
    Q_PROPERTY(QVariantList trackedObjects READ trackedObjects NOTIFY detectedObjectsChanged)
    Q_PROPERTY(QVariantList laneLines READ laneLines NOTIFY laneLinesChanged)

public:
    explicit ADASStateManager(QObject *parent = nullptr);

    bool autopilotActive() const;
    QString autopilotState() const;
    bool laneKeepingAvailable() const;
    bool laneChangeActive() const;
    QString laneChangeDirection() const;
    bool leftBlindSpotWarning() const;
    bool rightBlindSpotWarning() const;
    int detectedVehicleCount() const;
    int pedestrianCount() const;
    int leadVehicleDistance() const;
    int laneOffsetCm() const;
    int speedLimit() const;
    int controlledSpeed() const;
    QString speedCommand() const;
    QString laneChangeDecision() const;
    QString laneChangeReason() const;
    qreal modelYaw() const;
    qreal modelRoll() const;
    QString safetyAlert() const;
    QVariantList trackedObjects() const;
    QVariantList laneLines() const;

public slots:
    void setAutopilotActive(bool value);
    void applyRosState(const QJsonObject &aiState,
                       const QJsonObject &adasState,
                       int vehicleSpeed,
                       float steeringAngle,
                       const QString &driveMode);
    void requestLaneChange(const QString &direction);
    void cancelLaneChange();
    void updateVehicleInputs(int speed, float steeringAngle, const QString &driveMode);
    void advanceSimulation();

signals:
    void autopilotActiveChanged();
    void autopilotStateChanged();
    void laneKeepingAvailableChanged();
    void laneChangeActiveChanged();
    void laneChangeDirectionChanged();
    void blindSpotWarningChanged();
    void detectedObjectsChanged();
    void leadVehicleDistanceChanged();
    void laneOffsetCmChanged();
    void speedLimitChanged();
    void speedControlChanged();
    void laneChangeDecisionChanged();
    void modelAnimationChanged();
    void safetyAlertChanged();
    void laneLinesChanged();

private:
    void setAutopilotState(const QString &value);
    void setLaneKeepingAvailable(bool value);
    void setLaneChangeActive(bool value);
    void setLaneChangeDirection(const QString &value);
    void setBlindSpotWarnings(bool left, bool right);
    void setLeadVehicleDistance(int value);
    void setLaneOffsetCm(int value);
    void setSpeedLimit(int value);
    void setSpeedControl(int controlledSpeed, const QString &speedCommand);
    void setLaneChangeDecisionState(const QString &decision, const QString &reason);
    void setModelAnimation(qreal yaw, qreal roll);
    void setSafetyAlert(const QString &value);
    void setTrackedObjects(const QVariantList &objects, int vehicleCount, int pedestrianCount);
    void setLaneLines(const QVariantList &lines);

    int m_tick = 0;
    int m_vehicleSpeed = 0;
    float m_steeringAngle = 0.0f;
    QString m_driveMode = QStringLiteral("eco");

    bool m_autopilotActive = true;
    QString m_autopilotState = QStringLiteral("READY");
    bool m_laneKeepingAvailable = true;
    bool m_laneChangeActive = false;
    QString m_laneChangeDirection = QStringLiteral("none");
    bool m_leftBlindSpotWarning = false;
    bool m_rightBlindSpotWarning = false;
    int m_detectedVehicleCount = 0;
    int m_pedestrianCount = 0;
    int m_leadVehicleDistance = 42;
    int m_laneOffsetCm = 0;
    int m_speedLimit = 70;
    int m_controlledSpeed = 0;
    QString m_speedCommand = QStringLiteral("hold_speed");
    QString m_laneChangeDecision = QStringLiteral("none");
    QString m_laneChangeReason = QStringLiteral("no lane change requested");
    qreal m_modelYaw = 0.0;
    qreal m_modelRoll = 0.0;
    QString m_safetyAlert = QStringLiteral("No active ADAS alerts");
    QVariantList m_trackedObjects;
    QVariantList m_laneLines;
    int m_laneChangeProgress = 0;
};

#endif // ADASSTATEMANAGER_H
