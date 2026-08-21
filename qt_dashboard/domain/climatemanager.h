#ifndef CLIMATEMANAGER_H
#define CLIMATEMANAGER_H

#include <QObject>

class ClimateManager : public QObject
{
    Q_OBJECT

    Q_PROPERTY(bool powerOn READ powerOn WRITE setPowerOn NOTIFY powerOnChanged)
    Q_PROPERTY(double driverTempC READ driverTempC WRITE setDriverTempC NOTIFY driverTempCChanged)
    Q_PROPERTY(double passengerTempC READ passengerTempC WRITE setPassengerTempC NOTIFY passengerTempCChanged)
    Q_PROPERTY(int fanLevel READ fanLevel WRITE setFanLevel NOTIFY fanLevelChanged)
    Q_PROPERTY(bool acOn READ acOn WRITE setAcOn NOTIFY acOnChanged)
    Q_PROPERTY(bool recircOn READ recircOn WRITE setRecircOn NOTIFY recircOnChanged)
    Q_PROPERTY(bool defrostOn READ defrostOn WRITE setDefrostOn NOTIFY defrostOnChanged)
    Q_PROPERTY(double cabinTempC READ cabinTempC NOTIFY cabinTempCChanged)
    Q_PROPERTY(int humidityPercent READ humidityPercent WRITE setHumidityPercent NOTIFY humidityPercentChanged)

public:
    explicit ClimateManager(QObject *parent = nullptr);

    bool powerOn() const;
    double driverTempC() const;
    double passengerTempC() const;
    int fanLevel() const;
    bool acOn() const;
    bool recircOn() const;
    bool defrostOn() const;
    double cabinTempC() const;
    int humidityPercent() const;

public slots:
    void setPowerOn(bool value);
    void setDriverTempC(double value);
    void setPassengerTempC(double value);
    void setFanLevel(int value);
    void setAcOn(bool value);
    void setRecircOn(bool value);
    void setDefrostOn(bool value);
    void setHumidityPercent(int value);
    void advanceSimulation();

signals:
    void powerOnChanged();
    void driverTempCChanged();
    void passengerTempCChanged();
    void fanLevelChanged();
    void acOnChanged();
    void recircOnChanged();
    void defrostOnChanged();
    void cabinTempCChanged();
    void humidityPercentChanged();

private:
    void setCabinTempC(double value);

    bool m_powerOn = true;
    double m_driverTempC = 21.0;
    double m_passengerTempC = 21.0;
    int m_fanLevel = 3;
    bool m_acOn = true;
    bool m_recircOn = false;
    bool m_defrostOn = false;
    double m_cabinTempC = 24.0;
    int m_humidityPercent = 46;
};

#endif // CLIMATEMANAGER_H
