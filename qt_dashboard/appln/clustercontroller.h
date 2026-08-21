#ifndef CLUSTERCONTROLLER_H
#define CLUSTERCONTROLLER_H

#pragma once
#include <QObject>
#include "../services/SignalManager.h"

class ClusterController : public QObject
{
    Q_OBJECT

    Q_PROPERTY(int speed READ speed NOTIFY speedChanged)
    Q_PROPERTY(float fuel READ fuel NOTIFY fuelChanged)
    Q_PROPERTY(bool warning READ warning NOTIFY warningChanged)
    Q_PROPERTY(int rpm READ rpm NOTIFY rpmChanged)
    Q_PROPERTY(bool leftSignal READ leftSignal WRITE setLeftSignal NOTIFY indicatorsChanged)
    Q_PROPERTY(bool  rightSignal READ rightSignal WRITE setRightSignal NOTIFY indicatorsChanged )
    Q_PROPERTY(bool hazard READ hazard WRITE setHazard NOTIFY hazardChanged )
    Q_PROPERTY(QString gear READ gear WRITE setGear NOTIFY gearChanged )
    Q_PROPERTY(bool charging READ charging WRITE setCharging NOTIFY chargingChanged)
    Q_PROPERTY(float range READ range NOTIFY rangeChanged)
    Q_PROPERTY(int distanceTravelled READ distanceTravelled NOTIFY distanceTravelledChanged)
    Q_PROPERTY(float steeringAngle READ steeringAngle NOTIFY steeringAngleChanged)
    Q_PROPERTY(QString driveMode READ driveMode NOTIFY driveModeChanged)
    Q_PROPERTY(bool doorOpen READ doorOpen WRITE setDoorOpen NOTIFY doorOpenChanged)
    Q_PROPERTY(bool leftDoorOpen READ leftDoorOpen WRITE setLeftDoorOpen NOTIFY leftDoorOpenChanged)
    Q_PROPERTY(bool rightDoorOpen READ rightDoorOpen WRITE setRightDoorOpen NOTIFY rightDoorOpenChanged)
public:
    explicit ClusterController(QObject *parent = nullptr);

    void setSignalManager(SignalManager* manager);

    int speed() const;
    float fuel() const;

    bool warning() const;
    int rpm() const;
    bool leftSignal() const;
    bool rightSignal() const;
    bool hazard() const;
    QString gear() const;
    bool charging() const ;
    float range() const;
    int distanceTravelled() const;
    float steeringAngle() const;
    QString driveMode() const;
    bool doorOpen() const;
    bool leftDoorOpen() const;
    bool rightDoorOpen() const;

public slots:
    void updateFromState();
    void applyVehicleState(const VehicleState &state);
    void setLeftSignal(bool value);
    void setRightSignal(bool value);
    void setHazard(bool value);
    void setGear(const QString &value);
    void setCharging(bool value);
    void setDoorOpen(bool value);
    void setLeftDoorOpen(bool value);
    void setRightDoorOpen(bool value);
    void toggleLeftSignal();
    void toggleRightSignal();
    void toggleHazard();
    void toggleCharging();
    void toggleDoorOpen();
    void toggleLeftDoorOpen();
    void toggleRightDoorOpen();

signals:
    void speedChanged();
    void fuelChanged();
    void warningChanged();
    void rpmChanged();
    void indicatorsChanged();
    void hazardChanged();
    void gearChanged();
    void chargingChanged();
    void rangeChanged();
    void distanceTravelledChanged();
    void steeringAngleChanged();
    void driveModeChanged();
    void doorOpenChanged();
    void leftDoorOpenChanged();
    void rightDoorOpenChanged();


private:
    SignalManager* m_manager;

    int m_speed = 0;
    float m_fuel = 65;

    bool m_warning = false;
    int m_rpm = 0;
    bool m_leftSignal = false;
    bool m_rightSignal = false;
    bool m_hazard = false;
    QString m_gear = "P";
    bool m_charging = false;
    float m_range = 240.0f;
    int m_distanceTravelled = 0;
    float m_steeringAngle = 0.0f;
    QString m_driveMode = "eco";
    bool m_leftDoorOpen = false;
    bool m_rightDoorOpen = false;
};

#endif // CLUSTERCONTROLLER_H
