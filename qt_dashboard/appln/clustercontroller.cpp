#include "ClusterController.h"
#include <cmath>

ClusterController::ClusterController(QObject *parent)
    : QObject(parent), m_manager(nullptr)
{}

void ClusterController::setSignalManager(SignalManager* manager)
{
    m_manager = manager;
}


int ClusterController::speed() const {
    return  m_speed;
}

float ClusterController::fuel() const {
    return m_fuel;
}

int ClusterController::rpm() const {
    return m_rpm;
}

bool ClusterController::warning() const {
    return m_warning;
}

bool ClusterController::leftSignal() const {
    return m_leftSignal;
}

bool ClusterController::rightSignal() const {
    return m_rightSignal;
}

bool ClusterController::hazard() const {
    return m_hazard;
}

QString ClusterController::gear() const {
    return m_gear;
}

bool ClusterController::charging() const {
    return m_charging;
}

float ClusterController::range() const {
    return m_range;
}

int ClusterController::distanceTravelled() const {
    return m_distanceTravelled;
}

float ClusterController::steeringAngle() const {
    return m_steeringAngle;
}

QString ClusterController::driveMode() const {
    return m_driveMode;
}

bool ClusterController::doorOpen() const {
    return m_leftDoorOpen || m_rightDoorOpen;
}

bool ClusterController::leftDoorOpen() const {
    return m_leftDoorOpen;
}

bool ClusterController::rightDoorOpen() const {
    return m_rightDoorOpen;
}

void ClusterController::setLeftSignal(bool value)
{
    if (m_leftSignal == value)
        return;
    m_leftSignal = value;
    emit indicatorsChanged();
}

void ClusterController::setRightSignal(bool value)
{
    if (m_rightSignal == value)
        return;
    m_rightSignal = value;
    emit indicatorsChanged();
}

void ClusterController::setHazard(bool value)
{
    if (m_hazard == value)
        return;
    m_hazard = value;
    emit hazardChanged();
}

void ClusterController::setGear(const QString &value)
{
    if (m_gear == value)
        return;
    m_gear = value;
    emit gearChanged();
}

void ClusterController::setCharging(bool value)
{
    if (m_charging == value)
        return;
    m_charging = value;
    emit chargingChanged();
}

void ClusterController::setDoorOpen(bool value)
{
    const bool wasOpen = doorOpen();

    if (m_leftDoorOpen != value) {
        m_leftDoorOpen = value;
        emit leftDoorOpenChanged();
    }

    if (m_rightDoorOpen != value) {
        m_rightDoorOpen = value;
        emit rightDoorOpenChanged();
    }

    if (wasOpen != doorOpen())
        emit doorOpenChanged();
}

void ClusterController::setLeftDoorOpen(bool value)
{
    if (m_leftDoorOpen == value)
        return;

    const bool wasOpen = doorOpen();
    m_leftDoorOpen = value;
    emit leftDoorOpenChanged();
    if (wasOpen != doorOpen())
        emit doorOpenChanged();
}

void ClusterController::setRightDoorOpen(bool value)
{
    if (m_rightDoorOpen == value)
        return;

    const bool wasOpen = doorOpen();
    m_rightDoorOpen = value;
    emit rightDoorOpenChanged();
    if (wasOpen != doorOpen())
        emit doorOpenChanged();
}

void ClusterController::toggleLeftSignal()
{
    setLeftSignal(!m_leftSignal);
}

void ClusterController::toggleRightSignal()
{
    setRightSignal(!m_rightSignal);
}

void ClusterController::toggleHazard()
{
    setHazard(!m_hazard);
}

void ClusterController::toggleCharging()
{
    setCharging(!m_charging);
}

void ClusterController::toggleDoorOpen()
{
    setDoorOpen(!doorOpen());
}

void ClusterController::toggleLeftDoorOpen()
{
    setLeftDoorOpen(!m_leftDoorOpen);
}

void ClusterController::toggleRightDoorOpen()
{
    setRightDoorOpen(!m_rightDoorOpen);
}


void ClusterController::updateFromState() {

    if (!m_manager)
        return;

    applyVehicleState(m_manager->getState());
}

void ClusterController::applyVehicleState(const VehicleState &state)
{

    if (m_speed != state.speed) {
        m_speed = state.speed;
        emit speedChanged();
    }

    if (m_fuel != state.fuel) {
        m_fuel = state.fuel;
        emit fuelChanged();
    }

    if (m_rpm != state.rpm) {
        m_rpm = state.rpm;
        emit rpmChanged();
    }

    if (m_warning != state.warning) {
        m_warning = state.warning;
        emit warningChanged();
    }

    if (m_leftSignal != state.leftSignal || m_rightSignal != state.rightSignal) {
        m_leftSignal = state.leftSignal;
        m_rightSignal = state.rightSignal;

        emit indicatorsChanged();
    }

    if (m_hazard != state.hazard) {
        m_hazard = state.hazard;
        emit hazardChanged();
    }

    if (m_gear != state.gear) {
        m_gear = state.gear;
        emit gearChanged();
    }

    if (m_charging != state.charging) {
        m_charging = state.charging;
        emit chargingChanged();
    }

    if(m_range != state.range) {
        m_range = state.range;
        emit rangeChanged();
    }

    if (m_distanceTravelled != state.distanceTravelled) {
        m_distanceTravelled = state.distanceTravelled;
        emit distanceTravelledChanged();
    }

    if (m_steeringAngle != state.steeringAngle) {
        m_steeringAngle = state.steeringAngle;
        emit steeringAngleChanged();
    }

    if (m_driveMode != state.driveMode) {
        m_driveMode = state.driveMode;
        emit driveModeChanged();
    }

    if (doorOpen() != state.doorOpen) {
        setDoorOpen(state.doorOpen);
    }
}
