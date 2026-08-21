#ifndef IVICONTROLLER_H
#define IVICONTROLLER_H

#pragma once
#include <QObject>
#include "../models/VehicleState.h"


class IVIController : public QObject
{
    Q_OBJECT

    Q_PROPERTY(int speed READ speed NOTIFY speedChanged)
    Q_PROPERTY(float fuel READ fuel NOTIFY fuelChanged)
    Q_PROPERTY(bool warning READ warning NOTIFY warningChanged)
    Q_PROPERTY(int rpm READ rpm NOTIFY rpmChanged)
    Q_PROPERTY(bool leftSignal READ leftSignal NOTIFY leftSignalChanged)
    Q_PROPERTY(bool  rightSignal READ rightSignal NOTIFY rightSignalChanged )
    Q_PROPERTY(bool hazard READ hazard NOTIFY hazardChanged )
    Q_PROPERTY(QString gear READ gear NOTIFY gearChanged )
    Q_PROPERTY(bool charging READ charging NOTIFY chargingChanged)
    Q_PROPERTY(float range READ range NOTIFY rangeChanged)
    Q_PROPERTY(float steeringAngle READ steeringAngle NOTIFY steeringAngleChanged)
    Q_PROPERTY(QString driveMode READ driveMode NOTIFY driveModeChanged)
    Q_PROPERTY(bool doorOpen READ doorOpen NOTIFY doorOpenChanged)

public:
    explicit IVIController(QObject *parent = nullptr);

    void setState(const VehicleState& s);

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
    float steeringAngle() const;
    QString driveMode() const;
    bool doorOpen() const;



signals:
    void speedChanged();
    void fuelChanged();
    void warningChanged();
    void rpmChanged();
    void leftSignalChanged();
    void rightSignalChanged();
    void hazardChanged();
    void gearChanged();
    void chargingChanged();
    void rangeChanged();
    void steeringAngleChanged();
    void driveModeChanged();
    void doorOpenChanged();

private:
    VehicleState state;

};

#endif // IVICONTROLLER_H
