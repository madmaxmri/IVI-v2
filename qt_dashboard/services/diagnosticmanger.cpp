#include "diagnosticmanger.h"

DiagnosticManager::DiagnosticManager(QObject *parent)
    : QObject{parent}
{}

QString DiagnosticManager::healthStatus() const
{
    return m_healthStatus;
}

bool DiagnosticManager::hasActiveFault() const
{
    return m_hasActiveFault;
}

int DiagnosticManager::activeDtcCount() const
{
    return m_activeDtcCount;
}

QString DiagnosticManager::lastDtc() const
{
    return m_lastDtc;
}

bool DiagnosticManager::communicationHealthy() const
{
    return m_communicationHealthy;
}

bool DiagnosticManager::adasHealthy() const
{
    return m_adasHealthy;
}

bool DiagnosticManager::powertrainHealthy() const
{
    return m_powertrainHealthy;
}

void DiagnosticManager::advanceSimulation(int vehicleSpeed, bool vehicleWarning)
{
    ++m_tick;

    const bool communicationHealthy = (m_tick % 280) < 260;
    const bool adasHealthy = (m_tick % 360) < 335;
    const bool powertrainHealthy = !vehicleWarning && vehicleSpeed < 175;
    const int faultCount = (communicationHealthy ? 0 : 1)
            + (adasHealthy ? 0 : 1)
            + (powertrainHealthy ? 0 : 1);

    QString lastDtc = QStringLiteral("None");
    if (!communicationHealthy)
        lastDtc = QStringLiteral("U0100");
    else if (!adasHealthy)
        lastDtc = QStringLiteral("C1A00");
    else if (!powertrainHealthy)
        lastDtc = QStringLiteral("P0A0F");

    setDiagnostics(faultCount == 0 ? QStringLiteral("Nominal") : QStringLiteral("Service"),
                   faultCount > 0,
                   faultCount,
                   lastDtc,
                   communicationHealthy,
                   adasHealthy,
                   powertrainHealthy);
}

void DiagnosticManager::setDiagnostics(const QString &healthStatus,
                                       bool hasActiveFault,
                                       int activeDtcCount,
                                       const QString &lastDtc,
                                       bool communicationHealthy,
                                       bool adasHealthy,
                                       bool powertrainHealthy)
{
    if (m_healthStatus == healthStatus
        && m_hasActiveFault == hasActiveFault
        && m_activeDtcCount == activeDtcCount
        && m_lastDtc == lastDtc
        && m_communicationHealthy == communicationHealthy
        && m_adasHealthy == adasHealthy
        && m_powertrainHealthy == powertrainHealthy) {
        return;
    }

    m_healthStatus = healthStatus;
    m_hasActiveFault = hasActiveFault;
    m_activeDtcCount = activeDtcCount;
    m_lastDtc = lastDtc;
    m_communicationHealthy = communicationHealthy;
    m_adasHealthy = adasHealthy;
    m_powertrainHealthy = powertrainHealthy;
    emit diagnosticsChanged();
}
