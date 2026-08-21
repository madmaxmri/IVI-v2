#ifndef TEST_SIGNAL_MANGER_H
#define TEST_SIGNAL_MANGER_H

#include <QObject>

class test_signal_manger : public QObject
{
    Q_OBJECT
public:
    explicit test_signal_manger(QObject *parent = nullptr);

signals:
};

#endif // TEST_SIGNAL_MANGER_H
