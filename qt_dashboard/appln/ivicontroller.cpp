#include "ivicontroller.h"

IVIController::IVIController(QObject *parent)
    : QObject{parent}
{}


void IVIController::setState(const VehicleState& s) {
    state = s;
    emit speedChanged();
    emit fuelChanged();
    emit warningChanged();
    emit rpmChanged();
    emit leftSignalChanged();
    emit rightSignalChanged();
    emit hazardChanged();
    emit gearChanged();
    emit chargingChanged();
    emit rangeChanged();
    emit steeringAngleChanged();
    emit driveModeChanged();
    emit doorOpenChanged();
}

int IVIController::speed() const {
    return state.speed;
}

float IVIController::fuel() const {
    return state.fuel;
}

bool IVIController::warning() const {
    return state.warning;
}

int IVIController::rpm() const {
    return state.rpm;
}

bool IVIController::leftSignal() const {
    return state.leftSignal;
}

bool IVIController::rightSignal() const {
    return state.rightSignal;
}

bool IVIController::hazard() const {
    return state.hazard;
}

QString IVIController::gear() const {
    return state.gear;
}

bool IVIController::charging() const {
    return state.charging;
}

float IVIController::range() const {
    return state.range;
}

float IVIController::steeringAngle() const {
    return state.steeringAngle;
}

QString IVIController::driveMode() const {
    return state.driveMode;
}

bool IVIController::doorOpen() const {
    return state.doorOpen;
}




