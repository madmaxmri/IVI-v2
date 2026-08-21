#ifndef SCENARIOSIMULATOR_H
#define SCENARIOSIMULATOR_H

#include <QObject>
#include <QTimer>

class ADASStateManager;
class ClimateManager;
class ClusterController;
class DiagnosticManager;
class NavigationManager;
class SafetyWarningManager;

class ScenarioSimulator : public QObject
{
    Q_OBJECT

public:
    explicit ScenarioSimulator(ClusterController *vehicleManager,
                               ADASStateManager *adasManager,
                               NavigationManager *navigationManager,
                               ClimateManager *climateManager,
                               DiagnosticManager *diagnosticManager,
                               SafetyWarningManager *safetyWarningManager,
                               QObject *parent = nullptr);

public slots:
    void start(int intervalMs = 250);
    void stop();

private slots:
    void advance();

private:
    ClusterController *m_vehicleManager = nullptr;
    ADASStateManager *m_adasManager = nullptr;
    NavigationManager *m_navigationManager = nullptr;
    ClimateManager *m_climateManager = nullptr;
    DiagnosticManager *m_diagnosticManager = nullptr;
    SafetyWarningManager *m_safetyWarningManager = nullptr;
    QTimer m_timer;
};

#endif // SCENARIOSIMULATOR_H
