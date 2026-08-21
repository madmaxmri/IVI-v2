#ifndef PROCESSINGTHREAD_H
#define PROCESSINGTHREAD_H

#pragma once
#include<QThread>
#include <atomic>

#include "../communication/CANFrame.h"
#include "../utils/ThreadSafeQueue.h"
#include "../appln/ClusterController.h"
#include "../services/SignalManager.h"


class ProcessingThread : public QThread {

    Q_OBJECT

public:
    ProcessingThread(ThreadSafeQueue<CANFrame>* queue,
                     SignalManager* manager, ClusterController* controller);
    void stop();

protected:
    void run() override;

private:

    ThreadSafeQueue<CANFrame>* m_queue;
    SignalManager* m_manager;
    ClusterController* m_controller;

    std::atomic<bool> m_running{true};
};



#endif // PROCEESINGTHREAD_H
