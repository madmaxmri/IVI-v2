#ifndef CANRECEIVERTHREAD_H
#define CANRECEIVERTHREAD_H

#pragma once
#include <QThread>
#include <atomic>
#include "../communication/CANFrame.h"
#include "../utils/ThreadSafeQueue.h"

class CANReceiverThread : public QThread {

    Q_OBJECT
public:

    CANReceiverThread(ThreadSafeQueue<CANFrame>* queue);

    void stop();

protected:
    void run() override;

private:
    ThreadSafeQueue<CANFrame>* m_queue;
    std::atomic<bool> m_running{true};

};

#endif // CANRECEIVERTHREAD_H
