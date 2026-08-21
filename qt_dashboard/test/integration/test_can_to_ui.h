#ifndef TEST_CAN_TO_UI_H
#define TEST_CAN_TO_UI_H

#include <QObject>

class test_can_to_ui : public QObject
{
    Q_OBJECT
public:
    explicit test_can_to_ui(QObject *parent = nullptr);

signals:
};

#endif // TEST_CAN_TO_UI_H
