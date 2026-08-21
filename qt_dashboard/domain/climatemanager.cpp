#include "climatemanager.h"

#include <algorithm>
#include <QtGlobal>

ClimateManager::ClimateManager(QObject *parent)
    : QObject(parent)
{}

bool ClimateManager::powerOn() const { return m_powerOn; }
double ClimateManager::driverTempC() const { return m_driverTempC; }
double ClimateManager::passengerTempC() const { return m_passengerTempC; }
int ClimateManager::fanLevel() const { return m_fanLevel; }
bool ClimateManager::acOn() const { return m_acOn; }
bool ClimateManager::recircOn() const { return m_recircOn; }
bool ClimateManager::defrostOn() const { return m_defrostOn; }
double ClimateManager::cabinTempC() const { return m_cabinTempC; }
int ClimateManager::humidityPercent() const { return m_humidityPercent; }

void ClimateManager::setPowerOn(bool value)
{
    if (m_powerOn == value)
        return;
    m_powerOn = value;
    emit powerOnChanged();
}

void ClimateManager::setDriverTempC(double value)
{
    const double clamped = std::max(16.0, std::min(28.0, value));
    if (qFuzzyCompare(m_driverTempC, clamped))
        return;
    m_driverTempC = clamped;
    emit driverTempCChanged();
}

void ClimateManager::setPassengerTempC(double value)
{
    const double clamped = std::max(16.0, std::min(28.0, value));
    if (qFuzzyCompare(m_passengerTempC, clamped))
        return;
    m_passengerTempC = clamped;
    emit passengerTempCChanged();
}

void ClimateManager::setFanLevel(int value)
{
    const int clamped = std::max(1, std::min(10, value));
    if (m_fanLevel == clamped)
        return;
    m_fanLevel = clamped;
    emit fanLevelChanged();
}

void ClimateManager::setAcOn(bool value)
{
    if (m_acOn == value)
        return;
    m_acOn = value;
    emit acOnChanged();
}

void ClimateManager::setRecircOn(bool value)
{
    if (m_recircOn == value)
        return;
    m_recircOn = value;
    emit recircOnChanged();
}

void ClimateManager::setDefrostOn(bool value)
{
    if (m_defrostOn == value)
        return;
    m_defrostOn = value;
    emit defrostOnChanged();
}

void ClimateManager::setHumidityPercent(int value)
{
    const int clamped = std::max(20, std::min(95, value));
    if (m_humidityPercent == clamped)
        return;
    m_humidityPercent = clamped;
    emit humidityPercentChanged();
}

void ClimateManager::advanceSimulation()
{
    const double ambient = 27.0;
    const double target = m_powerOn
            ? (m_driverTempC + m_passengerTempC) / 2.0
            : ambient;
    const double response = m_powerOn ? (0.015 + m_fanLevel * 0.006) : 0.01;
    setCabinTempC(m_cabinTempC + (target - m_cabinTempC) * response);

    const int humidityTarget = m_defrostOn ? 34 : (m_recircOn ? 56 : 46);
    setHumidityPercent(qRound(m_humidityPercent + (humidityTarget - m_humidityPercent) * 0.04));
}

void ClimateManager::setCabinTempC(double value)
{
    if (qAbs(m_cabinTempC - value) < 0.05)
        return;
    m_cabinTempC = value;
    emit cabinTempCChanged();
}
