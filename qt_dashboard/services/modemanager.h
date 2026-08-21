#ifndef MODEMANAGER_H
#define MODEMANAGER_H

#include <QObject>

class ModeManager : public QObject
{
    Q_OBJECT
public:
    explicit ModeManager(QObject *parent = nullptr);

signals:
};

#endif // MODEMANAGER_H
