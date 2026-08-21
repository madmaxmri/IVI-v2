#ifndef ROSDASHBOARDCLIENT_H
#define ROSDASHBOARDCLIENT_H

#include <QByteArray>
#include <QObject>
#include <QTimer>
#include <QTcpSocket>

class ADASStateManager;
class ClusterController;
class SafetyWarningManager;

class RosDashboardClient : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool enabled READ enabled WRITE setEnabled NOTIFY enabledChanged)
    Q_PROPERTY(bool connected READ connected NOTIFY connectedChanged)
    Q_PROPERTY(QString brokerHost READ brokerHost WRITE setBrokerHost NOTIFY configurationChanged)
    Q_PROPERTY(quint16 brokerPort READ brokerPort WRITE setBrokerPort NOTIFY configurationChanged)
    Q_PROPERTY(QString topic READ topic WRITE setTopic NOTIFY configurationChanged)
    Q_PROPERTY(QString username READ username WRITE setUsername NOTIFY configurationChanged)
    Q_PROPERTY(QString lastError READ lastError NOTIFY lastErrorChanged)

public:
    explicit RosDashboardClient(ClusterController *clusterController,
                                ADASStateManager *adasStateManager,
                                SafetyWarningManager *safetyWarningManager,
                                QObject *parent = nullptr);

    bool enabled() const;
    bool connected() const;
    QString brokerHost() const;
    quint16 brokerPort() const;
    QString topic() const;
    QString username() const;
    QString lastError() const;
    bool hasPassword() const;

    void setEnabled(bool enabled);
    void setBrokerHost(const QString &brokerHost);
    void setBrokerPort(quint16 brokerPort);
    void setTopic(const QString &topic);
    void setUsername(const QString &username);
    void setPassword(const QString &password);
    void configureFromEnvironment();

public slots:
    void start();
    void stop();

signals:
    void enabledChanged();
    void connectedChanged();
    void configurationChanged();
    void lastErrorChanged();
    void messageReceived(const QString &topic);

private slots:
    void connectToBroker();
    void readPackets();

private:
    void sendConnect();
    void sendSubscribe();
    void sendPing();
    void handlePacket(quint8 packetType, quint8 flags, const QByteArray &payload);
    void handlePublish(quint8 flags, const QByteArray &payload);
    void applyDashboardPayload(const QByteArray &payload);
    void scheduleReconnect();
    void setConnected(bool connected);
    void setLastError(const QString &error);

    QByteArray encodeString(const QString &value) const;
    QByteArray encodeRemainingLength(int length) const;
    bool decodeRemainingLength(int startIndex, int *value, int *bytesUsed) const;
    QString configValue(const QStringList &keys, const QString &fallback, bool preferEnvFile = false) const;
    quint16 configPortValue(const QStringList &keys, quint16 fallback) const;

    ClusterController *m_clusterController = nullptr;
    ADASStateManager *m_adasStateManager = nullptr;
    SafetyWarningManager *m_safetyWarningManager = nullptr;
    QTcpSocket m_socket;
    QTimer m_pingTimer;
    QTimer m_reconnectTimer;
    QByteArray m_buffer;
    QString m_clientId = QStringLiteral("qt_dashboard_ros_client");
    QString m_brokerHost = QStringLiteral("127.0.0.1");
    quint16 m_brokerPort = 1883;
    QString m_topic = QStringLiteral("vehicle/dashboard/state");
    QString m_username = QStringLiteral("vehicle_dashboard");
    QString m_password;
    QString m_lastError;
    quint16 m_nextPacketId = 1;
    bool m_enabled = false;
    bool m_running = false;
    bool m_connected = false;
};

#endif // ROSDASHBOARDCLIENT_H
