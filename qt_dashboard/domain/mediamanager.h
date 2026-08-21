#ifndef MEDIAMANAGER_H
#define MEDIAMANAGER_H

#include <QObject>
#include <QString>

class PlayerController;

class MediaManager : public QObject
{
    Q_OBJECT

    Q_PROPERTY(bool playing READ playing NOTIFY mediaStateChanged)
    Q_PROPERTY(QString currentTitle READ currentTitle NOTIFY mediaStateChanged)
    Q_PROPERTY(QString currentArtist READ currentArtist NOTIFY mediaStateChanged)
    Q_PROPERTY(double volume READ volume WRITE setVolume NOTIFY mediaStateChanged)
    Q_PROPERTY(bool shuffle READ shuffle NOTIFY mediaStateChanged)
    Q_PROPERTY(int repeatMode READ repeatMode NOTIFY mediaStateChanged)
    Q_PROPERTY(int librarySize READ librarySize NOTIFY mediaStateChanged)

public:
    explicit MediaManager(PlayerController *playerController, QObject *parent = nullptr);

    bool playing() const;
    QString currentTitle() const;
    QString currentArtist() const;
    double volume() const;
    bool shuffle() const;
    int repeatMode() const;
    int librarySize() const;

public slots:
    void playPause();
    void next();
    void previous();
    void setVolume(double value);
    void refresh();

signals:
    void mediaStateChanged();

private:
    PlayerController *m_playerController = nullptr;
};

#endif // MEDIAMANAGER_H
