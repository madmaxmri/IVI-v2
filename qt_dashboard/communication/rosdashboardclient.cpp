#include "rosdashboardclient.h"

#include "../appln/clustercontroller.h"
#include "../domain/adasstatemanager.h"
#include "../domain/safetywarningmanager.h"
#include "../models/VehicleState.h"

#include <QCoreApplication>
#include <QDir>
#include <QFile>
#include <QHash>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonParseError>
#include <QJsonValue>
#include <QProcessEnvironment>
#include <QtGlobal>

namespace {
constexpr quint8 PacketConnect = 1;
constexpr quint8 PacketConnAck = 2;
constexpr quint8 PacketPublish = 3;
constexpr quint8 PacketSubscribe = 8;
constexpr quint8 PacketSubAck = 9;
constexpr quint8 PacketPingReq = 12;

QHash<QString, QString> loadEnvFileFromAncestors(const QString &startPath)
{
    QHash<QString, QString> values;
    QDir dir(startPath);

    for (int depth = 0; depth < 8; ++depth) {
        const QString envPath = dir.filePath(QStringLiteral(".env"));
        if (QFile::exists(envPath)) {
            QFile file(envPath);
            if (file.open(QIODevice::ReadOnly | QIODevice::Text)) {
                while (!file.atEnd()) {
                    QString line = QString::fromUtf8(file.readLine()).trimmed();
                    if (line.isEmpty() || line.startsWith(QLatin1Char('#')))
                        continue;

                    const int separator = line.indexOf(QLatin1Char('='));
                    if (separator <= 0)
                        continue;

                    const QString key = line.left(separator).trimmed();
                    QString value = line.mid(separator + 1).trimmed();
                    if ((value.startsWith(QLatin1Char('"')) && value.endsWith(QLatin1Char('"')))
                        || (value.startsWith(QLatin1Char('\'')) && value.endsWith(QLatin1Char('\'')))) {
                        value = value.mid(1, value.size() - 2);
                    }
                    values.insert(key, value);
                }
            }
            return values;
        }

        if (!dir.cdUp())
            break;
    }

    return values;
}

QHash<QString, QString> loadEnvFile()
{
#ifdef VEHICLE_WORKSPACE_ROOT
    QHash<QString, QString> workspaceValues = loadEnvFileFromAncestors(QString::fromUtf8(VEHICLE_WORKSPACE_ROOT));
    if (!workspaceValues.isEmpty())
        return workspaceValues;
#endif

    QHash<QString, QString> values = loadEnvFileFromAncestors(QDir::currentPath());
    if (!values.isEmpty())
        return values;

    return loadEnvFileFromAncestors(QCoreApplication::applicationDirPath());
}

double jsonNumber(const QJsonObject &object, const QString &key, double fallback = 0.0)
{
    const QJsonValue value = object.value(key);
    return value.isDouble() ? value.toDouble() : fallback;
}

bool jsonBool(const QJsonObject &object, const QString &key, bool fallback = false)
{
    const QJsonValue value = object.value(key);
    return value.isBool() ? value.toBool() : fallback;
}

QString jsonString(const QJsonObject &object, const QString &key, const QString &fallback = QString())
{
    const QJsonValue value = object.value(key);
    return value.isString() ? value.toString() : fallback;
}

QString normalizedBrokerHost(QString host)
{
    host = host.trimmed();
    if (host.compare(QStringLiteral("localhost"), Qt::CaseInsensitive) == 0)
        return QStringLiteral("127.0.0.1");
    return host;
}
}

RosDashboardClient::RosDashboardClient(ClusterController *clusterController,
                                       ADASStateManager *adasStateManager,
                                       SafetyWarningManager *safetyWarningManager,
                                       QObject *parent)
    : QObject(parent),
      m_clusterController(clusterController),
      m_adasStateManager(adasStateManager),
      m_safetyWarningManager(safetyWarningManager)
{
    connect(&m_socket, &QTcpSocket::connected, this, &RosDashboardClient::sendConnect);
    connect(&m_socket, &QTcpSocket::readyRead, this, &RosDashboardClient::readPackets);
    connect(&m_socket, &QTcpSocket::disconnected, this, [this]() {
        m_pingTimer.stop();
        setConnected(false);
        if (m_running)
            scheduleReconnect();
    });
#if QT_VERSION >= QT_VERSION_CHECK(5, 15, 0)
    connect(&m_socket, &QTcpSocket::errorOccurred, this, [this](QAbstractSocket::SocketError) {
        setLastError(m_socket.errorString());
    });
#else
    connect(&m_socket, QOverload<QAbstractSocket::SocketError>::of(&QTcpSocket::error), this, [this](QAbstractSocket::SocketError) {
        setLastError(m_socket.errorString());
    });
#endif

    m_pingTimer.setInterval(15000);
    connect(&m_pingTimer, &QTimer::timeout, this, &RosDashboardClient::sendPing);

    m_reconnectTimer.setSingleShot(true);
    m_reconnectTimer.setInterval(2500);
    connect(&m_reconnectTimer, &QTimer::timeout, this, &RosDashboardClient::connectToBroker);
}

bool RosDashboardClient::enabled() const { return m_enabled; }
bool RosDashboardClient::connected() const { return m_connected; }
QString RosDashboardClient::brokerHost() const { return m_brokerHost; }
quint16 RosDashboardClient::brokerPort() const { return m_brokerPort; }
QString RosDashboardClient::topic() const { return m_topic; }
QString RosDashboardClient::username() const { return m_username; }
QString RosDashboardClient::lastError() const { return m_lastError; }
bool RosDashboardClient::hasPassword() const { return !m_password.isEmpty(); }

void RosDashboardClient::setEnabled(bool enabled)
{
    if (m_enabled == enabled)
        return;

    m_enabled = enabled;
    emit enabledChanged();
}

void RosDashboardClient::setBrokerHost(const QString &brokerHost)
{
    if (m_brokerHost == brokerHost)
        return;
    m_brokerHost = brokerHost;
    emit configurationChanged();
}

void RosDashboardClient::setBrokerPort(quint16 brokerPort)
{
    if (m_brokerPort == brokerPort)
        return;
    m_brokerPort = brokerPort;
    emit configurationChanged();
}

void RosDashboardClient::setTopic(const QString &topic)
{
    if (m_topic == topic)
        return;
    m_topic = topic;
    emit configurationChanged();
}

void RosDashboardClient::setUsername(const QString &username)
{
    if (m_username == username)
        return;
    m_username = username;
    emit configurationChanged();
}

void RosDashboardClient::setPassword(const QString &password)
{
    m_password = password;
    emit configurationChanged();
}

void RosDashboardClient::configureFromEnvironment()
{
    setBrokerHost(normalizedBrokerHost(configValue({QStringLiteral("MQTT_HOST"), QStringLiteral("VEHICLE_MQTT_HOST")}, m_brokerHost, true)));
    setBrokerPort(configPortValue({QStringLiteral("MQTT_PORT"), QStringLiteral("VEHICLE_MQTT_PORT")}, m_brokerPort));
    setTopic(configValue({QStringLiteral("MQTT_TOPIC"), QStringLiteral("VEHICLE_MQTT_TOPIC")}, m_topic, true));
    setUsername(configValue({QStringLiteral("MQTT_DASHBOARD_USERNAME"), QStringLiteral("MQTT_USERNAME"), QStringLiteral("VEHICLE_MQTT_USERNAME")}, m_username, true));
    setPassword(configValue({QStringLiteral("MQTT_DASHBOARD_PASSWORD"), QStringLiteral("MQTT_PASSWORD"), QStringLiteral("VEHICLE_MQTT_PASSWORD")}, m_password, true));
}

void RosDashboardClient::start()
{
    if (m_running)
        return;

    setEnabled(true);
    if (m_username.isEmpty() || m_password.isEmpty()) {
        setLastError(QStringLiteral("MQTT dashboard credentials are missing. Check root .env."));
        return;
    }

    m_running = true;
    connectToBroker();
}

void RosDashboardClient::stop()
{
    m_running = false;
    m_reconnectTimer.stop();
    m_pingTimer.stop();
    m_socket.disconnectFromHost();
    if (m_socket.state() != QAbstractSocket::UnconnectedState)
        m_socket.abort();
    setConnected(false);
}

void RosDashboardClient::connectToBroker()
{
    if (!m_running)
        return;

    m_buffer.clear();
    setLastError(QString());
    m_socket.abort();
    m_socket.connectToHost(m_brokerHost, m_brokerPort);
}

void RosDashboardClient::sendConnect()
{
    QByteArray variableHeader;
    variableHeader += encodeString(QStringLiteral("MQTT"));
    variableHeader.append(char(4));

    quint8 connectFlags = 0x02;
    if (!m_username.isEmpty())
        connectFlags |= 0x80;
    if (!m_password.isEmpty())
        connectFlags |= 0x40;
    variableHeader.append(char(connectFlags));
    variableHeader.append(char(0));
    variableHeader.append(char(30));

    QByteArray payload;
    payload += encodeString(m_clientId);
    if (!m_username.isEmpty())
        payload += encodeString(m_username);
    if (!m_password.isEmpty())
        payload += encodeString(m_password);

    const QByteArray body = variableHeader + payload;
    QByteArray packet;
    packet.append(char(PacketConnect << 4));
    packet += encodeRemainingLength(body.size());
    packet += body;
    m_socket.write(packet);
}

void RosDashboardClient::sendSubscribe()
{
    const quint16 packetId = m_nextPacketId++;

    QByteArray body;
    body.append(char((packetId >> 8) & 0xff));
    body.append(char(packetId & 0xff));
    body += encodeString(m_topic);
    body.append(char(0));

    QByteArray packet;
    packet.append(char((PacketSubscribe << 4) | 0x02));
    packet += encodeRemainingLength(body.size());
    packet += body;
    m_socket.write(packet);
}

void RosDashboardClient::sendPing()
{
    if (m_socket.state() == QAbstractSocket::ConnectedState) {
        QByteArray packet;
        packet.append(char(PacketPingReq << 4));
        packet.append(char(0));
        m_socket.write(packet);
    }
}

void RosDashboardClient::readPackets()
{
    m_buffer += m_socket.readAll();

    while (m_buffer.size() >= 2) {
        int remainingLength = 0;
        int remainingLengthBytes = 0;
        if (!decodeRemainingLength(1, &remainingLength, &remainingLengthBytes))
            return;

        const int headerSize = 1 + remainingLengthBytes;
        const int packetSize = headerSize + remainingLength;
        if (m_buffer.size() < packetSize)
            return;

        const quint8 header = quint8(m_buffer.at(0));
        const QByteArray payload = m_buffer.mid(headerSize, remainingLength);
        m_buffer.remove(0, packetSize);
        handlePacket(header >> 4, header & 0x0f, payload);
    }
}

void RosDashboardClient::handlePacket(quint8 packetType, quint8 flags, const QByteArray &payload)
{
    if (packetType == PacketConnAck) {
        if (payload.size() < 2) {
            setLastError(QStringLiteral("Invalid MQTT CONNACK"));
            m_socket.disconnectFromHost();
            return;
        }

        const quint8 returnCode = quint8(payload.at(1));
        if (returnCode != 0) {
            setLastError(QStringLiteral("MQTT connection refused with code %1 for user %2 on %3:%4")
                             .arg(returnCode)
                             .arg(m_username)
                             .arg(m_brokerHost)
                             .arg(m_brokerPort));
            m_socket.disconnectFromHost();
            return;
        }

        setConnected(true);
        sendSubscribe();
        m_pingTimer.start();
        return;
    }

    if (packetType == PacketPublish) {
        handlePublish(flags, payload);
        return;
    }

    if (packetType == PacketSubAck && payload.size() >= 3 && quint8(payload.at(2)) == 0x80)
        setLastError(QStringLiteral("MQTT subscription was rejected for %1").arg(m_topic));
}

void RosDashboardClient::handlePublish(quint8 flags, const QByteArray &payload)
{
    if (payload.size() < 2)
        return;

    const int topicLength = (quint8(payload.at(0)) << 8) | quint8(payload.at(1));
    if (payload.size() < 2 + topicLength)
        return;

    int payloadOffset = 2 + topicLength;
    const quint8 qos = (flags & 0x06) >> 1;
    if (qos > 0)
        payloadOffset += 2;
    if (payload.size() < payloadOffset)
        return;

    const QString topic = QString::fromUtf8(payload.constData() + 2, topicLength);
    if (topic != m_topic)
        return;

    applyDashboardPayload(payload.mid(payloadOffset));
    emit messageReceived(topic);
}

void RosDashboardClient::applyDashboardPayload(const QByteArray &payload)
{
    QJsonParseError parseError;
    const QJsonDocument document = QJsonDocument::fromJson(payload, &parseError);
    if (parseError.error != QJsonParseError::NoError || !document.isObject()) {
        setLastError(QStringLiteral("Invalid ROS dashboard JSON: %1").arg(parseError.errorString()));
        return;
    }

    const QJsonObject root = document.object();
    const QJsonObject vehicle = root.value(QStringLiteral("vehicle")).toObject();
    if (vehicle.isEmpty()) {
        setLastError(QStringLiteral("ROS dashboard payload is missing vehicle object"));
        return;
    }

    VehicleState state;
    state.speed = jsonNumber(vehicle, QStringLiteral("speed"));
    state.fuel = jsonNumber(vehicle, QStringLiteral("fuel"), 75.0);
    state.charging = jsonBool(vehicle, QStringLiteral("charging"));
    state.range = jsonNumber(vehicle, QStringLiteral("range"));
    state.warning = jsonBool(vehicle, QStringLiteral("warning"));
    state.rpm = jsonNumber(vehicle, QStringLiteral("rpm"));
    state.leftSignal = jsonBool(vehicle, QStringLiteral("left_signal"));
    state.rightSignal = jsonBool(vehicle, QStringLiteral("right_signal"));
    state.hazard = jsonBool(vehicle, QStringLiteral("hazard"));
    state.gear = jsonString(vehicle, QStringLiteral("gear"), QStringLiteral("P"));
    state.steeringAngle = jsonNumber(vehicle, QStringLiteral("steering_angle"));
    state.driveMode = jsonString(vehicle, QStringLiteral("drive_mode"), QStringLiteral("eco"));
    state.doorOpen = false;

    if (m_clusterController)
        m_clusterController->applyVehicleState(state);

    if (m_adasStateManager) {
        m_adasStateManager->applyRosState(root.value(QStringLiteral("ai")).toObject(),
                                          root.value(QStringLiteral("adas")).toObject(),
                                          qRound(state.speed),
                                          state.steeringAngle,
                                          state.driveMode);
    }

    if (m_safetyWarningManager && m_adasStateManager) {
        m_safetyWarningManager->evaluate(state.warning,
                                         m_adasStateManager->safetyAlert(),
                                         false,
                                         m_adasStateManager->leftBlindSpotWarning(),
                                         m_adasStateManager->rightBlindSpotWarning());
    }
}

void RosDashboardClient::scheduleReconnect()
{
    if (!m_reconnectTimer.isActive())
        m_reconnectTimer.start();
}

void RosDashboardClient::setConnected(bool connected)
{
    if (m_connected == connected)
        return;
    m_connected = connected;
    emit connectedChanged();
}

void RosDashboardClient::setLastError(const QString &error)
{
    if (m_lastError == error)
        return;
    m_lastError = error;
    emit lastErrorChanged();
}

QByteArray RosDashboardClient::encodeString(const QString &value) const
{
    const QByteArray utf8 = value.toUtf8();
    QByteArray encoded;
    encoded.append(char((utf8.size() >> 8) & 0xff));
    encoded.append(char(utf8.size() & 0xff));
    encoded += utf8;
    return encoded;
}

QByteArray RosDashboardClient::encodeRemainingLength(int length) const
{
    QByteArray encoded;
    do {
        quint8 byte = length % 128;
        length /= 128;
        if (length > 0)
            byte |= 128;
        encoded.append(char(byte));
    } while (length > 0);
    return encoded;
}

bool RosDashboardClient::decodeRemainingLength(int startIndex, int *value, int *bytesUsed) const
{
    int multiplier = 1;
    int decoded = 0;

    for (int i = 0; i < 4; ++i) {
        const int index = startIndex + i;
        if (index >= m_buffer.size())
            return false;

        const quint8 byte = quint8(m_buffer.at(index));
        decoded += (byte & 127) * multiplier;
        if ((byte & 128) == 0) {
            *value = decoded;
            *bytesUsed = i + 1;
            return true;
        }
        multiplier *= 128;
    }

    return false;
}

QString RosDashboardClient::configValue(const QStringList &keys, const QString &fallback, bool preferEnvFile) const
{
    const QProcessEnvironment environment = QProcessEnvironment::systemEnvironment();
    const QHash<QString, QString> envFile = loadEnvFile();

    auto fileValue = [&envFile, &keys]() -> QString {
        for (const QString &key : keys) {
            const QString value = envFile.value(key).trimmed();
            if (!value.isEmpty())
                return value;
        }
        return QString();
    };

    auto environmentValue = [&environment, &keys]() -> QString {
        for (const QString &key : keys) {
            if (environment.contains(key) && !environment.value(key).trimmed().isEmpty())
                return environment.value(key).trimmed();
        }
        return QString();
    };

    if (preferEnvFile) {
        const QString value = fileValue();
        if (!value.isEmpty())
            return value;
    }

    const QString envValue = environmentValue();
    if (!envValue.isEmpty())
        return envValue;

    for (const QString &key : keys) {
        const QString value = envFile.value(key).trimmed();
        if (!value.isEmpty())
            return value;
    }

    return fallback;
}

quint16 RosDashboardClient::configPortValue(const QStringList &keys, quint16 fallback) const
{
    bool ok = false;
    const int value = configValue(keys, QString::number(fallback)).toInt(&ok);
    if (!ok || value <= 0 || value > 65535)
        return fallback;

    return quint16(value);
}
