#include "canmanger.h"
#include <random>

CANManager::CANManager(QObject *parent)
    : QObject{parent}
{}

void CANManager::start() {
    std::mt19937 rng{std::random_device{}()};
    std::uniform_int_distribution<int>dist(0,120);


    connect(&timer, &QTimer::timeout, this, [&](){
        CANFrame frame;

        frame.id = 0x100;
        frame.data[0] = dist(rng);




        emit dataReceived(frame);
    });

    timer.start(100);
}
