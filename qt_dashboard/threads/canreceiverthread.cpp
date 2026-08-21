#include "CANReceiverThread.h"
#include <cstdlib>
#include <ctime>
#include <QThread>

CANReceiverThread::CANReceiverThread(ThreadSafeQueue<CANFrame>* queue) :  m_queue(queue) {}

void CANReceiverThread::run() {


    int speed = 0;
    int rpm = 1000;
    float fuel = 100;
    float distanceTravelled = 6312.0f;

    bool left = false;
    bool right = false;
    bool hazard = false;

    int gear = 0;

    while (m_running) {
        {
            CANFrame frame;
            //speed
            frame.id = 0x100;
            speed += rand() % 5;
            if (speed > 180) speed = 0;
            frame.data[0] = static_cast<uint8_t>(speed);
            m_queue->push(frame);
        }

        {
            CANFrame frame;
            //rpm
            frame.id = 0x101;
            rpm = 800 + speed * 40 + (rand() % 300);
            if(rpm > 8000) rpm = 8000;
            frame.data[0] = static_cast<uint8_t>(rpm/100);
            m_queue->push(frame);
        }

        {
            CANFrame frame;
            //indicators
            frame.id = 0x102;
            if(rand() % 50 == 0) left = !left;
            if(rand() %50 ==0) right = !right;
            uint8_t val = 0;
            if(left) val |= 0x1;
            if(right) val |= 0x2;
            frame.data[0] = val;
            m_queue->push(frame);
        }

        {
            CANFrame frame;
            //gear
            frame.id = 0x103;
            if(rand() % 100 == 0) {
                gear = (gear + 1) % 4;
            }

            frame.data[0] = static_cast<uint8_t>(gear);
            m_queue->push(frame);
        }

        {
            CANFrame frame;
            //fuel
            frame.id = 0x104;
            fuel -= (rand() % 2);
            if(fuel < 0) fuel = 100;
            frame.data[0] = static_cast<uint8_t>(fuel);
            m_queue->push(frame);
        }

        {
            CANFrame frame;
            //warning
            frame.id = 0x105;
            bool warning = fuel < 15 || (rand() % 200 == 0);
            frame.data[0] = warning ? 1:0;
            m_queue->push(frame);
        }

        {
            CANFrame frame;
            //hazard
            frame.id = 0x106;
            if(rand() % 200 == 0) hazard = !hazard;
            frame.data[0] = hazard ? 1:0;
            m_queue->push(frame);
        }

        {
            CANFrame frame;
            //charging
            frame.id = 0x107;
            bool charging = (rand() % 100 < 5);
            frame.data[0] = charging ? 1:0;
            m_queue->push(frame);
        }


        {
            CANFrame frame;
            //range
            frame.id = 0x108;
            int range = fuel*3;
            frame.data[0] = static_cast<uint8_t>(range & 0xff);
            frame.data[1] = static_cast<uint8_t>((range >> 8) & 0xff);
            m_queue->push(frame);
        }

        {
            CANFrame frame;
            //distance travelled
            frame.id = 0x10B;
            distanceTravelled += static_cast<float>(speed) / 36000.0f;
            int distanceKm = static_cast<int>(distanceTravelled);
            frame.data[0] = static_cast<uint8_t>(distanceKm & 0xff);
            frame.data[1] = static_cast<uint8_t>((distanceKm >> 8) & 0xff);
            m_queue->push(frame);
        }


        {
            CANFrame frame;
            //steeringAngle
            frame.id = 0x109;
            int angle = (rand() % 60) - 30;
            frame.data[0] = static_cast<uint8_t>(angle);
            m_queue->push(frame);
        }


        {
            CANFrame frame;
            //driveMode
            frame.id = 0x10A;
            int mode = rand() % 3;
            frame.data[0] = static_cast<uint8_t>(mode);
            m_queue->push(frame);
        }


        QThread::msleep(100);



    }
}

void CANReceiverThread::stop() {
    m_running = false;
}
