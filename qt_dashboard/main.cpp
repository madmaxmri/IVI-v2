#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QSGRendererInterface>
#include <QQuickWindow>
#include <QtQuickControls2/QQuickStyle>
#include <QDebug>
#include <QDateTime>
#include <QDir>
#include <QFile>
#include <QHash>
#include <QProcessEnvironment>
#include <QTextStream>

#include "appln/clustercontroller.h"
#include "threads/canreceiverthread.h"
#include "threads/processingthread.h"
#include "utils/ThreadSafeQueue.h"
#include "communication/CANFrame.h"
#include "communication/rosdashboardclient.h"
#include "services/SignalManager.h"
#include "services/diagnosticmanger.h"
#include "domain/adasstatemanager.h"
#include "domain/climatemanager.h"
#include "domain/mediamanager.h"
#include "domain/navigationmanager.h"
#include "domain/safetywarningmanager.h"
#include "simulation/scenariosimulator.h"

#include "audio/playercontroller.h"
#include "audio/audiosearchmodel.h"

namespace {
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

QString runtimeConfigValue(const char *name)
{
    const QString key = QString::fromLatin1(name);
    const QProcessEnvironment env = QProcessEnvironment::systemEnvironment();
    if (env.contains(key) && !env.value(key).trimmed().isEmpty())
        return env.value(key).trimmed();

    static const QHash<QString, QString> envFile = loadEnvFile();
    return envFile.value(key).trimmed();
}

bool envFlagEnabled(const char *name, bool defaultValue)
{
    const QString value = runtimeConfigValue(name).trimmed().toLower();
    if (value.isEmpty())
        return defaultValue;

    return value == QStringLiteral("1")
            || value == QStringLiteral("true")
            || value == QStringLiteral("yes")
            || value == QStringLiteral("on");
}

void writeRuntimeDiagnostic(const QString &path,
                            const RosDashboardClient &rosDashboardClient,
                            bool rosDashboardEnabled,
                            bool localCanSimulationEnabled,
                            bool scenarioSimulationEnabled)
{
    if (path.trimmed().isEmpty())
        return;

    QFile file(path.trimmed());
    if (!file.open(QIODevice::WriteOnly | QIODevice::Append | QIODevice::Text))
        return;

    QTextStream out(&file);
    out << QDateTime::currentDateTimeUtc().toString(Qt::ISODate) << '\n';
    out << "currentPath=" << QDir::currentPath() << '\n';
    out << "applicationDirPath=" << QCoreApplication::applicationDirPath() << '\n';
#ifdef VEHICLE_WORKSPACE_ROOT
    out << "workspaceRoot=" << QString::fromUtf8(VEHICLE_WORKSPACE_ROOT) << '\n';
#endif
    out << "rosDashboardEnabled=" << (rosDashboardEnabled ? "true" : "false") << '\n';
    out << "localCanSimulationEnabled=" << (localCanSimulationEnabled ? "true" : "false") << '\n';
    out << "scenarioSimulationEnabled=" << (scenarioSimulationEnabled ? "true" : "false") << '\n';
    out << "mqttHost=" << rosDashboardClient.brokerHost() << '\n';
    out << "mqttPort=" << rosDashboardClient.brokerPort() << '\n';
    out << "mqttTopic=" << rosDashboardClient.topic() << '\n';
    out << "mqttUsername=" << rosDashboardClient.username() << '\n';
    out << "mqttPasswordConfigured=" << (rosDashboardClient.hasPassword() ? "true" : "false") << "\n\n";
}
}

int main(int argc, char *argv[])
{
    qputenv("QT_IM_MODULE", QByteArray("qtvirtualkeyboard"));
    QQuickStyle::setStyle("Basic");

#if QT_VERSION < QT_VERSION_CHECK(6, 0, 0)
    QCoreApplication::setAttribute(Qt::AA_EnableHighDpiScaling);
#endif

    QCoreApplication::addLibraryPath("C:/Qt/6.10.3/msvc2022_64/plugins");

    qputenv("QSG_RHI_BACKEND", "opengl");
    QGuiApplication app(argc, argv);

    qRegisterMetaType<CANFrame>("CANFrame");

    // ================= CORE SYSTEM =================
    ClusterController clusterController;
    ThreadSafeQueue<CANFrame> queue;
    SignalManager signalManager;
    ADASStateManager adasStateManager;
    NavigationManager navigationManager;
    ClimateManager climateManager;
    DiagnosticManager diagnosticManager;
    SafetyWarningManager safetyWarningManager;
    RosDashboardClient rosDashboardClient(&clusterController,
                                          &adasStateManager,
                                          &safetyWarningManager,
                                          &app);

    clusterController.setSignalManager(&signalManager);
    rosDashboardClient.configureFromEnvironment();

    const bool rosDashboardEnabled = envFlagEnabled("VEHICLE_DASHBOARD_MQTT", false);
    const bool localCanSimulationEnabled = envFlagEnabled("VEHICLE_LOCAL_CAN_SIM", !rosDashboardEnabled);
    const bool scenarioSimulationEnabled = envFlagEnabled("VEHICLE_SCENARIO_SIM", !rosDashboardEnabled);
    writeRuntimeDiagnostic(runtimeConfigValue("VEHICLE_DASHBOARD_DEBUG_LOG"),
                           rosDashboardClient,
                           rosDashboardEnabled,
                           localCanSimulationEnabled,
                           scenarioSimulationEnabled);

    // ================= THREADS =================
    CANReceiverThread receiver(&queue);
    ProcessingThread processor(&queue, &signalManager, &clusterController);

    if (localCanSimulationEnabled) {
        receiver.start();
        processor.start();
    } else {
        qDebug() << "Local dashboard CAN simulation disabled.";
    }

    // ================= AUDIO =================
    PlayerController *playerController = new PlayerController(&app);
    qmlRegisterSingletonInstance("PlayerController", 1, 0, "PlayerController", playerController);

    AudioSearchModel *audioSearchModel = new AudioSearchModel(&app);
    qmlRegisterSingletonInstance("AudioSearchModel", 1, 0, "AudioSearchModel", audioSearchModel);

    MediaManager mediaManager(playerController, &app);

    const QUrl style(QStringLiteral("qrc:/Style.qml"));
    qmlRegisterSingletonType(style, "Style", 1, 0, "Style");

    // ================= SIMULATION / TESTING LAYER =================
    ScenarioSimulator scenarioSimulator(&clusterController,
                                        &adasStateManager,
                                        &navigationManager,
                                        &climateManager,
                                        &diagnosticManager,
                                        &safetyWarningManager,
                                        &app);
    if (scenarioSimulationEnabled) {
        scenarioSimulator.start();
    } else {
        qDebug() << "Local dashboard scenario simulation disabled.";
    }

    if (rosDashboardEnabled) {
        rosDashboardClient.start();
    } else {
        qDebug() << "ROS/MQTT dashboard subscription disabled.";
    }

    // ================= QML =================
    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty("clusterController", &clusterController);
    engine.rootContext()->setContextProperty("vehicleStateManager", &clusterController);
    engine.rootContext()->setContextProperty("adasStateManager", &adasStateManager);
    engine.rootContext()->setContextProperty("navigationManager", &navigationManager);
    engine.rootContext()->setContextProperty("climateManager", &climateManager);
    engine.rootContext()->setContextProperty("mediaManager", &mediaManager);
    engine.rootContext()->setContextProperty("diagnosticManager", &diagnosticManager);
    engine.rootContext()->setContextProperty("safetyWarningManager", &safetyWarningManager);
    engine.rootContext()->setContextProperty("rosDashboardClient", &rosDashboardClient);

    const QUrl url(QStringLiteral("qrc:/main.qml"));

    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreated,
        &app,
        [url](QObject *obj, const QUrl &objUrl) {
            if (!obj && url == objUrl)
                QCoreApplication::exit(-1);
        },
        Qt::QueuedConnection
        );

    engine.load(url);

    // ================= CLEAN SHUTDOWN =================
    QObject::connect(&app, &QCoreApplication::aboutToQuit, [&]() {
        qDebug() << "Shutting down threads...";

        scenarioSimulator.stop();
        rosDashboardClient.stop();

        receiver.stop();
        processor.stop();

        receiver.wait();
        processor.wait();

        qDebug() << "Threads stopped cleanly.";
    });

    return app.exec();
}
