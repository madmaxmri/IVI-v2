#ifndef PLAYERCONTROLLER_H
#define PLAYERCONTROLLER_H

#include <QtMultimedia/QMediaPlayer>
#include <QtMultimedia/QAudioOutput>
#include <QAbstractListModel>
#include <QDateTime>
#include <QHash>
#include <QList>
#include "audioinfo.h"

class PlayerController: public QAbstractListModel
{
    Q_OBJECT
    Q_PROPERTY(bool playing READ playing NOTIFY playingChanged FINAL)
    Q_PROPERTY(AudioInfo* currentSong READ currentSong WRITE setCurrentSong NOTIFY currentSongChanged FINAL)
    Q_PROPERTY(qint64 position READ position NOTIFY positionChanged FINAL)
    Q_PROPERTY(qint64 duration READ duration NOTIFY durationChanged FINAL)
    Q_PROPERTY(qreal musicVolume READ musicVolume WRITE setMusicVolume NOTIFY musicVolumeChanged FINAL)
    Q_PROPERTY(qreal systemVolume READ systemVolume WRITE setSystemVolume NOTIFY systemVolumeChanged FINAL)
    Q_PROPERTY(bool shuffle READ shuffle WRITE setShuffle NOTIFY shuffleChanged FINAL)
    Q_PROPERTY(int repeatMode READ repeatMode WRITE setRepeatMode NOTIFY repeatModeChanged FINAL)
    Q_PROPERTY(int todayPlayedCount READ todayPlayedCount NOTIFY playHistoryChanged FINAL)
    Q_PROPERTY(int weekPlayedCount READ weekPlayedCount NOTIFY playHistoryChanged FINAL)
    Q_PROPERTY(int monthPlayedCount READ monthPlayedCount NOTIFY playHistoryChanged FINAL)
    Q_PROPERTY(int libraryRevision READ libraryRevision NOTIFY libraryChanged FINAL)

public:
    enum Role {
        AudioTitleRole = Qt::UserRole + 1,
        AudioAuthorNameRole,
        AudioSourceRole,
        AudioImageSourceRole,
        AudioLastPlayedAtRole,
        AudioPlayedTodayRole,
        AudioPlayedThisWeekRole,
        AudioPlayedThisMonthRole
    };

    explicit PlayerController(QObject *parent = nullptr);

    bool playing() const;
    qint64 position() const;
    qint64 duration() const;
    qreal musicVolume() const;
    qreal systemVolume() const;
    bool shuffle() const;
    int repeatMode() const;
    int todayPlayedCount() const;
    int weekPlayedCount() const;
    int monthPlayedCount() const;
    int libraryRevision() const;
    Q_INVOKABLE bool containsAudioSource(const QUrl &audioSource) const;
    virtual int rowCount(const QModelIndex &parent) const override;
    virtual QVariant data(const QModelIndex &index, int role) const override;
    virtual QHash<int, QByteArray> roleNames() const override;

    AudioInfo *currentSong() const;
    void setCurrentSong(AudioInfo *newCurrentSong);

public slots:
    void switchToNextSong();
    void switchToPreviousSong();
    void playPause();
    void pause();
    void changeAudioSource(const QUrl &source);
    void addAudio(const QString& title,
                  const QString& authorName,
                  const QUrl& audioSource,
                  const QUrl& imageSource);
    void removeAudio(int index);
    void switchToAudioByIndex(int index);
    void seek(qint64 position);
    void setMusicVolume(qreal volume);
    void setSystemVolume(qreal volume);
    void setShuffle(bool enabled);
    void setRepeatMode(int mode);
    void toggleShuffle();
    void cycleRepeatMode();

signals:
    void playingChanged();

    void currentSongChanged();
    void positionChanged();
    void durationChanged();
    void musicVolumeChanged();
    void systemVolumeChanged();
    void shuffleChanged();
    void repeatModeChanged();
    void playHistoryChanged();
    void libraryChanged();

private:
    int indexOfAudioSource(const QUrl &audioSource) const;
    int nextIndex() const;
    int previousIndex() const;
    void handleMediaStatusChanged(QMediaPlayer::MediaStatus status);
    void playCurrent();
    void markAudioPlayed(AudioInfo *audioInfo);
    void markAudioPlayedAt(AudioInfo *audioInfo, const QDateTime &playedAt);
    bool playedToday(AudioInfo *audioInfo) const;
    bool playedWithinDays(AudioInfo *audioInfo, int days) const;
    int playedCountForDays(int days) const;

    bool m_playing = false;
    QMediaPlayer m_mediaPlayer;
    QAudioOutput *m_audioOutput = nullptr;
    QList<AudioInfo*> m_audioList;
    AudioInfo *m_currentSong = nullptr;
    QHash<AudioInfo*, QDateTime> m_lastPlayedAtBySong;
    int m_libraryRevision = 0;
    qreal m_systemVolume = 0.8;
    bool m_shuffle = false;
    int m_repeatMode = 0; // 0 off, 1 all, 2 one
};

#endif // PLAYERCONTROLLER_H
