#include "SignalManager.h"

void SignalManager::processFrame(const CANFrame& frame) {

    QMutexLocker locker(&mutex);

    decodeSpeed(frame);
    decodeFuel(frame);
    decodeWarning(frame);
    decodeRpm(frame);
    decodeIndicators(frame);
    decodeHazard(frame);
    decodeGear(frame);
    decodeCharging(frame);
    decodeRange(frame);
    decodeDistanceTravelled(frame);
    decodeSteeringAngle(frame);
    decodeDriveMode(frame);
}

VehicleState SignalManager::getState() const {

    QMutexLocker locker(&mutex);
    return state;
}

void SignalManager::decodeSpeed(const CANFrame& frame) {
    if(frame.id != 0x100) return;
    state.speed = frame.data[0];
}

void SignalManager::decodeFuel(const CANFrame& frame) {
    if(frame.id != 0x104) return;
    state.fuel = frame.data[0];
}

void SignalManager::decodeWarning(const CANFrame& frame) {
    if(frame.id != 0x105) return;
    state.warning = (frame.data[0] & 0x1) != 0;
}

void SignalManager::decodeRpm(const CANFrame& frame) {
    if (frame.id != 0x101) return;
    state.rpm = frame.data[0] * 100;
}

void SignalManager::decodeIndicators(const CANFrame& frame) {
    if (frame.id != 0x102) return;

    uint8_t val = frame.data[0];
    state.leftSignal = (val & 0x1) != 0;
    state.rightSignal = (val & 0x2) != 0;
}

void SignalManager::decodeHazard(const CANFrame& frame) {
    if (frame.id != 0x106) return;
    state.hazard = (frame.data[0] & 0x1) != 0;
}

void SignalManager::decodeGear(const CANFrame& frame) {
    if(frame.id != 0x103) return;

    static const char* gears[] = {"P","R","N","D"};
    int idx = frame.data[0] % 4;
    state.gear = gears[idx];

}

void SignalManager::decodeCharging(const CANFrame& frame) {
    if(frame.id != 0x107) return;
    state.charging = (frame.data[0] & 0x1) != 0;
}

void SignalManager::decodeRange(const CANFrame& frame) {
    if (frame.id != 0x108) return;
    state.range = static_cast<float>(static_cast<int>(frame.data[0])
            | (static_cast<int>(frame.data[1]) << 8));
}

void SignalManager::decodeDistanceTravelled(const CANFrame& frame) {
    if (frame.id != 0x10B) return;
    state.distanceTravelled = static_cast<int>(frame.data[0])
            | (static_cast<int>(frame.data[1]) << 8);
}

void SignalManager::decodeSteeringAngle(const CANFrame& frame) {
    if (frame.id != 0x109) return;
    state.steeringAngle = static_cast<int8_t>(frame.data[0]);
}

void SignalManager::decodeDriveMode(const CANFrame& frame) {
    if (frame.id != 0x10A) return;
    const char* modes[] = {"eco","comfort","sport"};
    state.driveMode = modes[frame.data[0] % 3];
}

