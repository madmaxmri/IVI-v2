#include "safetywarningmanager.h"

SafetyWarningManager::SafetyWarningManager(QObject *parent)
    : QObject(parent)
{}

bool SafetyWarningManager::active() const { return m_active; }
QString SafetyWarningManager::level() const { return m_level; }
QString SafetyWarningManager::message() const { return m_message; }

void SafetyWarningManager::evaluate(bool vehicleWarning,
                                    const QString &adasAlert,
                                    bool diagnosticFault,
                                    bool leftBlindSpot,
                                    bool rightBlindSpot)
{
    if (diagnosticFault) {
        setWarning(true, QStringLiteral("fault"), QStringLiteral("Vehicle diagnostic fault active"));
        return;
    }

    if (vehicleWarning) {
        setWarning(true, QStringLiteral("warning"), QStringLiteral("Vehicle warning signal active"));
        return;
    }

    if (leftBlindSpot || rightBlindSpot) {
        setWarning(true, QStringLiteral("caution"), QStringLiteral("Blind spot occupied"));
        return;
    }

    if (!adasAlert.isEmpty() && adasAlert != QStringLiteral("No active ADAS alerts")) {
        setWarning(true, QStringLiteral("assist"), adasAlert);
        return;
    }

    setWarning(false, QStringLiteral("nominal"), QStringLiteral("No active safety warnings"));
}

void SafetyWarningManager::setWarning(bool active, const QString &level, const QString &message)
{
    if (m_active == active && m_level == level && m_message == message)
        return;

    m_active = active;
    m_level = level;
    m_message = message;
    emit warningChanged();
}
