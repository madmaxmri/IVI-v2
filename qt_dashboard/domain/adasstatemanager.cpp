#include "adasstatemanager.h"

#include <QVariantMap>
#include <QtMath>

namespace {
QVariantMap trackedObject(const QString &type,
                          double x,
                          double y,
                          double scale,
                          double rotation,
                          const QString &color,
                          int distanceMeters)
{
    QVariantMap object;
    object.insert(QStringLiteral("type"), type);
    object.insert(QStringLiteral("x"), x);
    object.insert(QStringLiteral("y"), y);
    object.insert(QStringLiteral("scale"), scale);
    object.insert(QStringLiteral("rotation"), rotation);
    object.insert(QStringLiteral("color"), color);
    object.insert(QStringLiteral("distanceMeters"), distanceMeters);
    return object;
}

QVariantMap laneLine(const QString &role, double bottomX, double topX, double confidence)
{
    QVariantMap line;
    line.insert(QStringLiteral("role"), role);
    line.insert(QStringLiteral("bottomX"), bottomX);
    line.insert(QStringLiteral("topX"), topX);
    line.insert(QStringLiteral("confidence"), confidence);
    return line;
}

QString jsonString(const QJsonObject &object, const QString &key, const QString &fallback = QString())
{
    const QJsonValue value = object.value(key);
    return value.isString() ? value.toString() : fallback;
}

bool jsonBool(const QJsonObject &object, const QString &key, bool fallback = false)
{
    const QJsonValue value = object.value(key);
    return value.isBool() ? value.toBool() : fallback;
}

double jsonNumber(const QJsonObject &object, const QString &key, double fallback = 0.0)
{
    const QJsonValue value = object.value(key);
    return value.isDouble() ? value.toDouble() : fallback;
}

QString normalizedDecisionLabel(QString value)
{
    value = value.trimmed().replace(QLatin1Char('_'), QLatin1Char(' ')).toUpper();
    return value.isEmpty() ? QStringLiteral("ROS") : value;
}
}

ADASStateManager::ADASStateManager(QObject *parent)
    : QObject(parent)
{
    advanceSimulation();
}

bool ADASStateManager::autopilotActive() const { return m_autopilotActive; }
QString ADASStateManager::autopilotState() const { return m_autopilotState; }
bool ADASStateManager::laneKeepingAvailable() const { return m_laneKeepingAvailable; }
bool ADASStateManager::laneChangeActive() const { return m_laneChangeActive; }
QString ADASStateManager::laneChangeDirection() const { return m_laneChangeDirection; }
bool ADASStateManager::leftBlindSpotWarning() const { return m_leftBlindSpotWarning; }
bool ADASStateManager::rightBlindSpotWarning() const { return m_rightBlindSpotWarning; }
int ADASStateManager::detectedVehicleCount() const { return m_detectedVehicleCount; }
int ADASStateManager::pedestrianCount() const { return m_pedestrianCount; }
int ADASStateManager::leadVehicleDistance() const { return m_leadVehicleDistance; }
int ADASStateManager::laneOffsetCm() const { return m_laneOffsetCm; }
int ADASStateManager::speedLimit() const { return m_speedLimit; }
int ADASStateManager::controlledSpeed() const { return m_controlledSpeed; }
QString ADASStateManager::speedCommand() const { return m_speedCommand; }
QString ADASStateManager::laneChangeDecision() const { return m_laneChangeDecision; }
QString ADASStateManager::laneChangeReason() const { return m_laneChangeReason; }
qreal ADASStateManager::modelYaw() const { return m_modelYaw; }
qreal ADASStateManager::modelRoll() const { return m_modelRoll; }
QString ADASStateManager::safetyAlert() const { return m_safetyAlert; }
QVariantList ADASStateManager::trackedObjects() const { return m_trackedObjects; }
QVariantList ADASStateManager::laneLines() const { return m_laneLines; }

void ADASStateManager::setAutopilotActive(bool value)
{
    if (m_autopilotActive == value)
        return;

    m_autopilotActive = value;
    emit autopilotActiveChanged();
    setAutopilotState(value ? QStringLiteral("ASSIST") : QStringLiteral("STANDBY"));
}

void ADASStateManager::applyRosState(const QJsonObject &aiState,
                                     const QJsonObject &adasState,
                                     int vehicleSpeed,
                                     float steeringAngle,
                                     const QString &driveMode)
{
    updateVehicleInputs(vehicleSpeed, steeringAngle, driveMode);

    const QJsonObject adaptiveCruise = adasState.value(QStringLiteral("adaptive_cruise")).toObject();
    const QJsonObject laneDetection = adasState.value(QStringLiteral("lane_detection")).toObject();
    const QJsonObject laneKeepAssist = adasState.value(QStringLiteral("lane_keep_assist")).toObject();
    const QJsonObject speedControl = adasState.value(QStringLiteral("speed_control")).toObject();
    const QJsonObject laneChange = adasState.value(QStringLiteral("lane_change")).toObject();
    const QJsonObject modelAnimation = adasState.value(QStringLiteral("model_animation")).toObject();

    const QString mode = jsonString(adasState, QStringLiteral("mode"), QStringLiteral("monitoring"));
    const QString decision = jsonString(adasState, QStringLiteral("decision"), mode);
    const bool emergencyBrake = jsonBool(adasState, QStringLiteral("emergency_brake"));
    const bool speedAssist = jsonBool(adasState, QStringLiteral("speed_assist"));
    const bool stabilityAssist = jsonBool(adasState, QStringLiteral("stability_assist"));
    const bool adaptiveAvailable = jsonBool(adaptiveCruise, QStringLiteral("available"));
    const bool laneAvailable = jsonBool(laneKeepAssist,
                                        QStringLiteral("available"),
                                        jsonBool(laneDetection, QStringLiteral("available")));
    const bool laneKeepActive = jsonBool(laneKeepAssist, QStringLiteral("active"));
    const bool laneDepartureWarning = jsonBool(laneDetection, QStringLiteral("departure_warning"));
    const double laneOffsetM = jsonNumber(laneDetection, QStringLiteral("offset_m"));
    const int laneOffsetCm = qRound(laneOffsetM * 100.0);
    const int speedLimitValue = qRound(jsonNumber(adaptiveCruise, QStringLiteral("speed_limit"), m_speedLimit));
    const int controlledSpeed = qRound(jsonNumber(speedControl,
                                                 QStringLiteral("controlled_speed"),
                                                 jsonNumber(adaptiveCruise, QStringLiteral("target_speed"), vehicleSpeed)));
    const QString speedCommand = jsonString(speedControl, QStringLiteral("command"), QStringLiteral("hold_speed"));
    const QString laneChangeDecision = jsonString(laneChange, QStringLiteral("decision"), QStringLiteral("none"));
    const QString laneChangeReason = jsonString(laneChange, QStringLiteral("reason"), QStringLiteral("no lane change requested"));
    const QString laneChangeDirection = jsonString(laneChange, QStringLiteral("direction"), QStringLiteral("none"));
    const bool laneChangeActive = jsonBool(laneChange, QStringLiteral("active"));
    const qreal modelYaw = jsonNumber(modelAnimation, QStringLiteral("steering_visual_deg"), steeringAngle * 4.0);
    const qreal modelRoll = jsonNumber(modelAnimation, QStringLiteral("roll_visual_deg"), -steeringAngle * 0.16);

    const bool assistActive = mode == QStringLiteral("assist")
            || mode == QStringLiteral("intervention")
            || emergencyBrake
            || speedAssist
            || stabilityAssist
            || adaptiveAvailable
            || laneKeepActive;

    setAutopilotActive(assistActive);
    setAutopilotState(emergencyBrake ? QStringLiteral("EMERGENCY BRAKING")
                                     : normalizedDecisionLabel(decision));
    setLaneKeepingAvailable(laneAvailable);
    setLaneChangeActive(laneChangeActive);
    if (laneChangeActive)
        setLaneChangeDirection(laneChangeDirection);
    else if (laneDepartureWarning && laneOffsetCm != 0)
        setLaneChangeDirection(laneOffsetCm < 0 ? QStringLiteral("left") : QStringLiteral("right"));
    else
        setLaneChangeDirection(QStringLiteral("none"));
    setLaneChangeDecisionState(laneChangeDecision, laneChangeReason);
    setSpeedControl(controlledSpeed, speedCommand);
    setModelAnimation(modelYaw, modelRoll);
    setBlindSpotWarnings(false, false);
    setLeadVehicleDistance(0);
    setLaneOffsetCm(laneOffsetCm);
    if (speedLimitValue > 0)
        setSpeedLimit(speedLimitValue);

    QString alert = jsonString(adasState, QStringLiteral("driver_message"));
    if (alert.isEmpty())
        alert = jsonString(aiState, QStringLiteral("risk_reason"), QStringLiteral("No active ADAS alerts"));
    if (alert == QStringLiteral("Vehicle state nominal"))
        alert = QStringLiteral("No active ADAS alerts");
    setSafetyAlert(alert);

    QVariantList lines;
    if (laneAvailable) {
        const double leftConfidence = jsonNumber(laneDetection, QStringLiteral("left_confidence"), 0.0);
        const double rightConfidence = jsonNumber(laneDetection, QStringLiteral("right_confidence"), 0.0);
        const double offset = qBound(-0.08, laneOffsetM * 0.10, 0.08);
        lines << laneLine(QStringLiteral("left"), 0.38 + offset, 0.47 + offset, leftConfidence);
        lines << laneLine(QStringLiteral("center"), 0.50 + offset, 0.50 + offset, qMax(leftConfidence, rightConfidence));
        lines << laneLine(QStringLiteral("right"), 0.62 + offset, 0.53 + offset, rightConfidence);
    }
    setLaneLines(lines);
    setTrackedObjects(QVariantList(), 0, 0);
}

void ADASStateManager::requestLaneChange(const QString &direction)
{
    const QString normalized = direction.toLower();
    if (normalized != QStringLiteral("left") && normalized != QStringLiteral("right"))
        return;

    if ((normalized == QStringLiteral("left") && m_leftBlindSpotWarning)
        || (normalized == QStringLiteral("right") && m_rightBlindSpotWarning)) {
        setSafetyAlert(QStringLiteral("Lane change blocked by blind spot object"));
        return;
    }

    setAutopilotActive(true);
    setLaneChangeDirection(normalized);
    setLaneChangeActive(true);
    m_laneChangeProgress = 0;
    setAutopilotState(QStringLiteral("LANE CHANGE"));
}

void ADASStateManager::cancelLaneChange()
{
    setLaneChangeActive(false);
    setLaneChangeDirection(QStringLiteral("none"));
    m_laneChangeProgress = 0;
    setAutopilotState(m_autopilotActive ? QStringLiteral("ASSIST") : QStringLiteral("STANDBY"));
}

void ADASStateManager::updateVehicleInputs(int speed, float steeringAngle, const QString &driveMode)
{
    m_vehicleSpeed = speed;
    m_steeringAngle = steeringAngle;
    m_driveMode = driveMode;
}

void ADASStateManager::advanceSimulation()
{
    ++m_tick;

    const int phase = m_tick % 240;
    const bool leftWarning = phase > 48 && phase < 84;
    const bool rightWarning = phase > 144 && phase < 178;
    setBlindSpotWarnings(leftWarning, rightWarning);

    setLaneKeepingAvailable(m_vehicleSpeed > 8);
    setLeadVehicleDistance(18 + ((m_tick * 3) % 54));
    setLaneOffsetCm(qRound(qSin(m_tick / 14.0) * 18.0 + m_steeringAngle * 0.35f));
    setSpeedLimit((m_tick / 120) % 2 == 0 ? 70 : 55);

    if (!m_laneChangeActive && m_laneKeepingAvailable) {
        if (phase == 96 && !m_leftBlindSpotWarning)
            requestLaneChange(QStringLiteral("left"));
        else if (phase == 196 && !m_rightBlindSpotWarning)
            requestLaneChange(QStringLiteral("right"));
    }

    if (m_laneChangeActive) {
        ++m_laneChangeProgress;
        const bool blocked = (m_laneChangeDirection == QStringLiteral("left") && m_leftBlindSpotWarning)
                || (m_laneChangeDirection == QStringLiteral("right") && m_rightBlindSpotWarning);

        if (blocked) {
            cancelLaneChange();
            setSafetyAlert(QStringLiteral("Lane change cancelled: blind spot occupied"));
        } else if (m_laneChangeProgress > 36) {
            cancelLaneChange();
            setSafetyAlert(QStringLiteral("Lane change complete"));
        } else {
            setSafetyAlert(QStringLiteral("Lane change path clear"));
        }
    } else if (m_leadVehicleDistance < 22 && m_vehicleSpeed > 45) {
        setSafetyAlert(QStringLiteral("Following distance low"));
    } else if (!m_laneKeepingAvailable) {
        setSafetyAlert(QStringLiteral("Lane keeping unavailable at low speed"));
    } else {
        setSafetyAlert(QStringLiteral("No active ADAS alerts"));
    }

    if (!m_laneChangeActive)
        setAutopilotState(m_autopilotActive ? QStringLiteral("ASSIST") : QStringLiteral("STANDBY"));

    QVariantList objects;
    objects << trackedObject(QStringLiteral("vehicle"), 0.50, 0.24, 0.58, 0, QStringLiteral("#cfd3d8"), m_leadVehicleDistance);
    objects << trackedObject(QStringLiteral("vehicle"), 0.24, 0.42, 0.48, -8, leftWarning ? QStringLiteral("#ef4444") : QStringLiteral("#aeb4bd"), 31);
    objects << trackedObject(QStringLiteral("vehicle"), 0.78, 0.50, 0.52, 4, rightWarning ? QStringLiteral("#ef4444") : QStringLiteral("#d4d8dd"), 36);
    objects << trackedObject(QStringLiteral("pedestrian"), 0.64, 0.18, 0.26, 0, QStringLiteral("#f59e0b"), 48);
    setTrackedObjects(objects, 3, 1);

    QVariantList lines;
    lines << laneLine(QStringLiteral("left"), 0.38, 0.47, m_laneKeepingAvailable ? 0.92 : 0.42);
    lines << laneLine(QStringLiteral("center"), 0.50, 0.50, m_laneKeepingAvailable ? 0.96 : 0.55);
    lines << laneLine(QStringLiteral("right"), 0.62, 0.53, m_laneKeepingAvailable ? 0.91 : 0.44);
    setLaneLines(lines);
}

void ADASStateManager::setAutopilotState(const QString &value)
{
    if (m_autopilotState == value)
        return;
    m_autopilotState = value;
    emit autopilotStateChanged();
}

void ADASStateManager::setLaneKeepingAvailable(bool value)
{
    if (m_laneKeepingAvailable == value)
        return;
    m_laneKeepingAvailable = value;
    emit laneKeepingAvailableChanged();
}

void ADASStateManager::setLaneChangeActive(bool value)
{
    if (m_laneChangeActive == value)
        return;
    m_laneChangeActive = value;
    emit laneChangeActiveChanged();
}

void ADASStateManager::setLaneChangeDirection(const QString &value)
{
    if (m_laneChangeDirection == value)
        return;
    m_laneChangeDirection = value;
    emit laneChangeDirectionChanged();
}

void ADASStateManager::setBlindSpotWarnings(bool left, bool right)
{
    if (m_leftBlindSpotWarning == left && m_rightBlindSpotWarning == right)
        return;

    m_leftBlindSpotWarning = left;
    m_rightBlindSpotWarning = right;
    emit blindSpotWarningChanged();
}

void ADASStateManager::setLeadVehicleDistance(int value)
{
    if (m_leadVehicleDistance == value)
        return;
    m_leadVehicleDistance = value;
    emit leadVehicleDistanceChanged();
}

void ADASStateManager::setLaneOffsetCm(int value)
{
    if (m_laneOffsetCm == value)
        return;
    m_laneOffsetCm = value;
    emit laneOffsetCmChanged();
}

void ADASStateManager::setSpeedLimit(int value)
{
    if (m_speedLimit == value)
        return;
    m_speedLimit = value;
    emit speedLimitChanged();
}

void ADASStateManager::setSpeedControl(int controlledSpeed, const QString &speedCommand)
{
    if (m_controlledSpeed == controlledSpeed && m_speedCommand == speedCommand)
        return;

    m_controlledSpeed = controlledSpeed;
    m_speedCommand = speedCommand;
    emit speedControlChanged();
}

void ADASStateManager::setLaneChangeDecisionState(const QString &decision, const QString &reason)
{
    if (m_laneChangeDecision == decision && m_laneChangeReason == reason)
        return;

    m_laneChangeDecision = decision;
    m_laneChangeReason = reason;
    emit laneChangeDecisionChanged();
}

void ADASStateManager::setModelAnimation(qreal yaw, qreal roll)
{
    if (qFuzzyCompare(m_modelYaw, yaw) && qFuzzyCompare(m_modelRoll, roll))
        return;

    m_modelYaw = yaw;
    m_modelRoll = roll;
    emit modelAnimationChanged();
}

void ADASStateManager::setSafetyAlert(const QString &value)
{
    if (m_safetyAlert == value)
        return;
    m_safetyAlert = value;
    emit safetyAlertChanged();
}

void ADASStateManager::setTrackedObjects(const QVariantList &objects, int vehicleCount, int pedestrianCount)
{
    const bool objectsChanged = m_trackedObjects != objects;
    const bool countsChanged = m_detectedVehicleCount != vehicleCount || m_pedestrianCount != pedestrianCount;

    if (!objectsChanged && !countsChanged)
        return;

    m_trackedObjects = objects;
    m_detectedVehicleCount = vehicleCount;
    m_pedestrianCount = pedestrianCount;
    emit detectedObjectsChanged();
}

void ADASStateManager::setLaneLines(const QVariantList &lines)
{
    if (m_laneLines == lines)
        return;
    m_laneLines = lines;
    emit laneLinesChanged();
}
