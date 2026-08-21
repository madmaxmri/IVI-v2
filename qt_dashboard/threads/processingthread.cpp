#include "processingthread.h"
#include <QMetaObject>

ProcessingThread::ProcessingThread(
    ThreadSafeQueue<CANFrame>* queue,
    SignalManager* manager,
    ClusterController* controller)
    : m_queue(queue), m_manager(manager), m_controller(controller)
{}

void ProcessingThread::run()
{
    CANFrame frame;

    while (m_running && m_queue->pop(frame)) {

        m_manager->processFrame(frame);

        VehicleState state = m_manager->getState();

        QMetaObject::invokeMethod(
            m_controller,
            "updateFromState",
            Qt::QueuedConnection );
    }
}

void ProcessingThread::stop()
{
    m_running = false;
    m_queue->stop();
}
