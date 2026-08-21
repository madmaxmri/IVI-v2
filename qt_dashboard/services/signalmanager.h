#ifndef SIGNALMANAGER_H
#define SIGNALMANAGER_H

#pragma once
#include "../models/VehicleState.h"
#include "../communication/CANFrame.h"
#include <QMutex>

class SignalManager {

public:
    void processFrame(const CANFrame& frame);

    // Get full state
    VehicleState getState() const;

private:
    mutable QMutex mutex;
    VehicleState state;

    // Inuternal decodes helpers
    void decodeSpeed(const CANFrame& frame);
    void decodeFuel(const CANFrame& frame);
    void decodeWarning(const CANFrame& frame);
    void decodeRpm(const CANFrame& frame);
    void decodeIndicators(const CANFrame& frame);
    void decodeHazard(const CANFrame& frame);
    void decodeGear(const CANFrame& frame);
    void decodeCharging(const CANFrame& frame);
    void decodeRange(const CANFrame& frame);
    void decodeDistanceTravelled(const CANFrame& frame);
    void decodeSteeringAngle(const CANFrame& frame);
    void decodeDriveMode(const CANFrame& frame);



};



#endif // SIGNALMANAGER_H
