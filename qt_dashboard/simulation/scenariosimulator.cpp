#include "scenariosimulator.h"

#include "../appln/clustercontroller.h"
#include "../domain/adasstatemanager.h"
#include "../domain/climatemanager.h"
#include "../domain/navigationmanager.h"
#include "../domain/safetywarningmanager.h"
#include "../services/diagnosticmanger.h"

ScenarioSimulator::ScenarioSimulator(ClusterController *vehicleManager,
                                     ADASStateManager *adasManager,
                                     NavigationManager *navigationManager,
                                     ClimateManager *climateManager,
                                     DiagnosticManager *diagnosticManager,
                                     SafetyWarningManager *safetyWarningManager,
                                     QObject *parent)
    : QObject(parent),
      m_vehicleManager(vehicleManager),
      m_adasManager(adasManager),
      m_navigationManager(navigationManager),
      m_climateManager(climateManager),
      m_diagnosticManager(diagnosticManager),
      m_safetyWarningManager(safetyWarningManager)
{
    connect(&m_timer, &QTimer::timeout, this, &ScenarioSimulator::advance);
}

void ScenarioSimulator::start(int intervalMs)
{
    if (!m_timer.isActive())
        m_timer.start(intervalMs);
}

void ScenarioSimulator::stop()
{
    m_timer.stop();
}

void ScenarioSimulator::advance()
{
    const int speed = m_vehicleManager ? m_vehicleManager->speed() : 0;
    const float steeringAngle = m_vehicleManager ? m_vehicleManager->steeringAngle() : 0.0f;
    const QString driveMode = m_vehicleManager ? m_vehicleManager->driveMode() : QStringLiteral("eco");
    const bool vehicleWarning = m_vehicleManager && m_vehicleManager->warning();

    if (m_adasManager) {
        m_adasManager->updateVehicleInputs(speed, steeringAngle, driveMode);
        m_adasManager->advanceSimulation();
    }

    if (m_navigationManager)
        m_navigationManager->advanceSimulation(speed);

    if (m_climateManager)
        m_climateManager->advanceSimulation();

    if (m_diagnosticManager)
        m_diagnosticManager->advanceSimulation(speed, vehicleWarning);

    if (m_safetyWarningManager && m_adasManager && m_diagnosticManager) {
        m_safetyWarningManager->evaluate(vehicleWarning,
                                         m_adasManager->safetyAlert(),
                                         m_diagnosticManager->hasActiveFault(),
                                         m_adasManager->leftBlindSpotWarning(),
                                         m_adasManager->rightBlindSpotWarning());
    }
}
