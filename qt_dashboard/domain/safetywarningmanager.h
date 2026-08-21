#ifndef SAFETYWARNINGMANAGER_H
#define SAFETYWARNINGMANAGER_H

#include <QObject>
#include <QString>

class SafetyWarningManager : public QObject
{
    Q_OBJECT

    Q_PROPERTY(bool active READ active NOTIFY warningChanged)
    Q_PROPERTY(QString level READ level NOTIFY warningChanged)
    Q_PROPERTY(QString message READ message NOTIFY warningChanged)

public:
    explicit SafetyWarningManager(QObject *parent = nullptr);

    bool active() const;
    QString level() const;
    QString message() const;

public slots:
    void evaluate(bool vehicleWarning,
                  const QString &adasAlert,
                  bool diagnosticFault,
                  bool leftBlindSpot,
                  bool rightBlindSpot);

signals:
    void warningChanged();

private:
    void setWarning(bool active, const QString &level, const QString &message);

    bool m_active = false;
    QString m_level = QStringLiteral("nominal");
    QString m_message = QStringLiteral("No active safety warnings");
};

#endif // SAFETYWARNINGMANAGER_H
