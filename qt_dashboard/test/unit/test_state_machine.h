#ifndef TEST_STATE_MACHINE_H
#define TEST_STATE_MACHINE_H

#include <QObject>

class test_state_machine : public QObject
{
    Q_OBJECT
public:
    explicit test_state_machine(QObject *parent = nullptr);

signals:
};

#endif // TEST_STATE_MACHINE_H
