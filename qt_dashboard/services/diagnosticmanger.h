#ifndef DIAGNOSTICMANAGER_H
#define DIAGNOSTICMANAGER_H

#include <QObject>
#include <QString>

class DiagnosticManager : public QObject
{
    Q_OBJECT

    Q_PROPERTY(QString healthStatus READ healthStatus NOTIFY diagnosticsChanged)
    Q_PROPERTY(bool hasActiveFault READ hasActiveFault NOTIFY diagnosticsChanged)
    Q_PROPERTY(int activeDtcCount READ activeDtcCount NOTIFY diagnosticsChanged)
    Q_PROPERTY(QString lastDtc READ lastDtc NOTIFY diagnosticsChanged)
    Q_PROPERTY(bool communicationHealthy READ communicationHealthy NOTIFY diagnosticsChanged)
    Q_PROPERTY(bool adasHealthy READ adasHealthy NOTIFY diagnosticsChanged)
    Q_PROPERTY(bool powertrainHealthy READ powertrainHealthy NOTIFY diagnosticsChanged)

public:
    explicit DiagnosticManager(QObject *parent = nullptr);

    QString healthStatus() const;
    bool hasActiveFault() const;
    int activeDtcCount() const;
    QString lastDtc() const;
    bool communicationHealthy() const;
    bool adasHealthy() const;
    bool powertrainHealthy() const;

public slots:
    void advanceSimulation(int vehicleSpeed, bool vehicleWarning);

signals:
    void diagnosticsChanged();

private:
    void setDiagnostics(const QString &healthStatus,
                        bool hasActiveFault,
                        int activeDtcCount,
                        const QString &lastDtc,
                        bool communicationHealthy,
                        bool adasHealthy,
                        bool powertrainHealthy);

    int m_tick = 0;
    QString m_healthStatus = QStringLiteral("Nominal");
    bool m_hasActiveFault = false;
    int m_activeDtcCount = 0;
    QString m_lastDtc = QStringLiteral("None");
    bool m_communicationHealthy = true;
    bool m_adasHealthy = true;
    bool m_powertrainHealthy = true;
};

#endif // DIAGNOSTICMANAGER_H
