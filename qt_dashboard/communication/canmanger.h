#ifndef CANMANAGER_H
#define CANMANAGER_H

#pragma once
#include <QObject>
#include <QTimer>
#include <QThread>
#include "CANFrame.h"


class CANManager : public QObject
{
    Q_OBJECT
public:
    explicit CANManager(QObject *parent = nullptr);
    void start();

signals:
    void dataReceived(const CANFrame& frame);

private:


    QTimer timer;

};


#endif // CANMANAGER_H
