#ifndef VEHICLESTATE_H
#define VEHICLESTATE_H

#include <QString>

struct VehicleState
{
    float speed = 0;
    float fuel = 75.0;
    bool charging = false;
    float range = 0;
    int distanceTravelled = 0;
    bool warning = false;
    double rpm = 0;
    bool leftSignal = false;
    bool rightSignal = false;
    bool hazard = false;
    QString gear = "P";
    float steeringAngle = 0;
    QString driveMode = "eco";
    bool doorOpen = false;
};

#endif // VEHICLESTATE_H
