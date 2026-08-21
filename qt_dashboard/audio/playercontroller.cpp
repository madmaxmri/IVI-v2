#include <QtMultimedia/QMediaDevices>
#include <QtMultimedia/QAudioDevice>
#include <QDate>
#include <QRandomGenerator>
#include <QTime>
#include <algorithm>
#include "playercontroller.h"
#include "audioinfo.h"

PlayerController::PlayerController(QObject *parent)
    : QAbstractListModel{parent}
{
    // Always create an audio output; some environments report no devices yet,
    // but Qt still expects an output object to render sound reliably.
    m_audioOutput = new QAudioOutput(this);
    m_audioOutput->setVolume(0.8);
    m_mediaPlayer.setAudioOutput(m_audioOutput);

    connect(&m_mediaPlayer, &QMediaPlayer::positionChanged,
            this, &PlayerController::positionChanged);
    connect(&m_mediaPlayer, &QMediaPlayer::durationChanged,
            this, &PlayerController::durationChanged);
    connect(&m_mediaPlayer, &QMediaPlayer::mediaStatusChanged,
            this, &PlayerController::handleMediaStatusChanged);

    addAudio("With You",
             "AP Dhillon",
             QUrl("qrc:/assets/audio/With_You.mp3"),
             QUrl("qrc:/assets/audioImage/withYou.jpg"));

    addAudio("What Lovers Do",
             "Maroon 5",
             QUrl("qrc:/assets/audio/What_Lovers_Do.mp3"),
             QUrl("qrc:/assets/audioImage/whatLoversDo.jpg"));

    addAudio("Space Bound",
             "Eminem",
             QUrl("qrc:/assets/audio/Space_Bound.mp3"),
             QUrl("qrc:/assets/audioImage/spaceBound.jpg"));

    addAudio("Overdrive",
             "Post Malone",
             QUrl("qrc:/assets/audio/Overdrive.mp3"),
             QUrl("qrc:/assets/audioImage/overdrive.jpg"));

    addAudio("Dil Nu",
             "AP Dhillon",
             QUrl("qrc:/assets/audio/Dil_Nu.mp3"),
             QUrl("qrc:/assets/audioImage/dilNu.jpg"));

    addAudio("Cowboy In LA",
             "Lany",
             QUrl("qrc:/assets/audio/cowboy_in_LA.mp3"),
             QUrl("qrc:/assets/audioImage/cowboyInLA.jpg"));

    const QDateTime now = QDateTime::currentDateTime();
    if (m_audioList.size() > 0)
        markAudioPlayedAt(m_audioList.at(0), now);
    if (m_audioList.size() > 1)
        markAudioPlayedAt(m_audioList.at(1), now.addSecs(-3600));
    if (m_audioList.size() > 2)
        markAudioPlayedAt(m_audioList.at(2), now.addDays(-2));
    if (m_audioList.size() > 3)
        markAudioPlayedAt(m_audioList.at(3), now.addDays(-5));
    if (m_audioList.size() > 4)
        markAudioPlayedAt(m_audioList.at(4), now.addDays(-12));
    if (m_audioList.size() > 5)
        markAudioPlayedAt(m_audioList.at(5), now.addDays(-24));
}

bool PlayerController::playing() const
{
    return m_playing;
}

qint64 PlayerController::position() const
{
    return m_mediaPlayer.position();
}

qint64 PlayerController::duration() const
{
    return m_mediaPlayer.duration();
}

qreal PlayerController::musicVolume() const
{
    return m_audioOutput ? m_audioOutput->volume() : 0.0;
}

qreal PlayerController::systemVolume() const
{
    return m_systemVolume;
}

bool PlayerController::shuffle() const
{
    return m_shuffle;
}

int PlayerController::repeatMode() const
{
    return m_repeatMode;
}

int PlayerController::todayPlayedCount() const
{
    return playedCountForDays(1);
}

int PlayerController::weekPlayedCount() const
{
    return playedCountForDays(7);
}

int PlayerController::monthPlayedCount() const
{
    return playedCountForDays(30);
}

int PlayerController::libraryRevision() const
{
    return m_libraryRevision;
}

bool PlayerController::containsAudioSource(const QUrl &audioSource) const
{
    return indexOfAudioSource(audioSource) >= 0;
}

int PlayerController::rowCount(const QModelIndex &parent) const
{
    Q_UNUSED(parent);
    return m_audioList.length();
}

QVariant PlayerController::data(const QModelIndex &index, int role) const
{
    if (index.isValid() && index.row() >= 0 && index.row() < m_audioList.length()) {
        AudioInfo *audioInfo = m_audioList[index.row()];

        switch((Role) role) {
        case AudioTitleRole:
            return audioInfo->title();
        case AudioAuthorNameRole:
            return audioInfo->authorName();
        case AudioSourceRole:
            return audioInfo->audioSource();
        case AudioImageSourceRole:
            return audioInfo->imageSource();
        case AudioLastPlayedAtRole:
            return m_lastPlayedAtBySong.value(audioInfo);
        case AudioPlayedTodayRole:
            return playedToday(audioInfo);
        case AudioPlayedThisWeekRole:
            return playedWithinDays(audioInfo, 7);
        case AudioPlayedThisMonthRole:
            return playedWithinDays(audioInfo, 30);
        }
    }

    return {};
}

QHash<int, QByteArray> PlayerController::roleNames() const
{
    QHash<int, QByteArray> result;

    result[AudioAuthorNameRole] = "audioAuthorName";
    result[AudioTitleRole] = "audioTitle";
    result[AudioSourceRole] = "audioSource";
    result[AudioImageSourceRole] = "audioImageSource";
    result[AudioLastPlayedAtRole] = "audioLastPlayedAt";
    result[AudioPlayedTodayRole] = "playedToday";
    result[AudioPlayedThisWeekRole] = "playedThisWeek";
    result[AudioPlayedThisMonthRole] = "playedThisMonth";

    return result;
}

void PlayerController::switchToNextSong()
{
    const int index = nextIndex();
    if (index >= 0)
        setCurrentSong(m_audioList[index]);
}

void PlayerController::switchToPreviousSong()
{
    const int index = previousIndex();
    if (index >= 0)
        setCurrentSong(m_audioList[index]);
}

void PlayerController::playPause()
{
    m_playing = !m_playing;
    emit playingChanged();

    if (m_playing) {
        markAudioPlayed(m_currentSong);
        m_mediaPlayer.play();
    } else {
        m_mediaPlayer.pause();
    }
}

void PlayerController::pause()
{
    if (!m_playing)
        return;

    m_playing = false;
    emit playingChanged();
    m_mediaPlayer.pause();
}

void PlayerController::changeAudioSource(const QUrl &source)
{
    m_mediaPlayer.stop();
    m_mediaPlayer.setSource(source);

    if (m_playing) {
        m_mediaPlayer.play();
    }
}

void PlayerController::addAudio(const QString &title, const QString &authorName, const QUrl &audioSource, const QUrl &imageSource)
{
    if (containsAudioSource(audioSource))
        return;

    beginInsertRows(QModelIndex(), m_audioList.length(), m_audioList.length());

    AudioInfo *audioInfo = new AudioInfo(this);

    audioInfo->setTitle(title);
    audioInfo->setAuthorName(authorName);
    audioInfo->setAudioSource(audioSource);
    audioInfo->setImageSource(imageSource);

    if (m_audioList.isEmpty()) {
        setCurrentSong(audioInfo);
    }

    m_audioList << audioInfo;

    endInsertRows();
    ++m_libraryRevision;
    emit libraryChanged();
}

void PlayerController::removeAudio(int index)
{
    if (index >= 0 && index < m_audioList.length()) {
        beginRemoveRows(QModelIndex(), index, index);

        AudioInfo *toRemove = m_audioList[index];

        if (toRemove == m_currentSong) {
            if (m_audioList.length() > 1) {
                if (index != 0) {
                    setCurrentSong(m_audioList[index - 1]);
                } else {
                    setCurrentSong(m_audioList[index + 1]);
                }
            } else {
                setCurrentSong(nullptr);
            }
        }

        m_audioList.removeAt(index);
        m_lastPlayedAtBySong.remove(toRemove);
        toRemove->deleteLater();

        endRemoveRows();
        ++m_libraryRevision;
        emit libraryChanged();
        emit playHistoryChanged();
    }
}

int PlayerController::indexOfAudioSource(const QUrl &audioSource) const
{
    for (int i = 0; i < m_audioList.length(); ++i) {
        if (m_audioList.at(i)->audioSource() == audioSource)
            return i;
    }

    return -1;
}

void PlayerController::switchToAudioByIndex(int index)
{
    if (index >= 0 && index < m_audioList.length()) {
        setCurrentSong(m_audioList[index]);
    }
}

void PlayerController::seek(qint64 position)
{
    m_mediaPlayer.setPosition(position);
}

void PlayerController::setMusicVolume(qreal volume)
{
    const qreal clamped = std::max<qreal>(0.0, std::min<qreal>(1.0, volume));
    const float currentVolume = m_audioOutput ? m_audioOutput->volume() : -1.0f;
    const float targetVolume = static_cast<float>(clamped);

    if (!m_audioOutput || qFuzzyCompare(currentVolume, targetVolume))
        return;

    m_audioOutput->setVolume(targetVolume);
    emit musicVolumeChanged();
}

void PlayerController::setSystemVolume(qreal volume)
{
    const qreal clamped = std::max<qreal>(0.0, std::min<qreal>(1.0, volume));
    if (qFuzzyCompare(m_systemVolume, clamped))
        return;

    m_systemVolume = clamped;
    emit systemVolumeChanged();
}

void PlayerController::setShuffle(bool enabled)
{
    if (m_shuffle == enabled)
        return;
    m_shuffle = enabled;
    emit shuffleChanged();
}

void PlayerController::setRepeatMode(int mode)
{
    const int normalized = std::max(0, std::min(2, mode));
    if (m_repeatMode == normalized)
        return;
    m_repeatMode = normalized;
    emit repeatModeChanged();
}

void PlayerController::toggleShuffle()
{
    setShuffle(!m_shuffle);
}

void PlayerController::cycleRepeatMode()
{
    setRepeatMode((m_repeatMode + 1) % 3);
}

AudioInfo *PlayerController::currentSong() const
{
    return m_currentSong;
}

void PlayerController::setCurrentSong(AudioInfo *newCurrentSong)
{
    if (m_currentSong == newCurrentSong)
        return;
    m_currentSong = newCurrentSong;
    emit currentSongChanged();

    if (m_currentSong) {
        changeAudioSource(m_currentSong->audioSource());
        if (m_playing)
            markAudioPlayed(m_currentSong);
    } else {
        m_mediaPlayer.stop();
        m_mediaPlayer.setSource(QUrl());
        m_playing = false;
        emit playingChanged();
    }
}

int PlayerController::nextIndex() const
{
    if (m_audioList.isEmpty())
        return -1;

    const int currentIndex = m_audioList.indexOf(m_currentSong);
    if (m_shuffle && m_audioList.length() > 1) {
        int randomIndex = currentIndex;
        while (randomIndex == currentIndex) {
            randomIndex = QRandomGenerator::global()->bounded(m_audioList.length());
        }
        return randomIndex;
    }

    if (currentIndex < 0 || currentIndex + 1 >= m_audioList.length())
        return 0;

    return currentIndex + 1;
}

int PlayerController::previousIndex() const
{
    if (m_audioList.isEmpty())
        return -1;

    const int currentIndex = m_audioList.indexOf(m_currentSong);
    if (currentIndex <= 0)
        return m_audioList.length() - 1;

    return currentIndex - 1;
}

void PlayerController::handleMediaStatusChanged(QMediaPlayer::MediaStatus status)
{
    if (status != QMediaPlayer::EndOfMedia)
        return;

    if (m_repeatMode == 2) {
        m_mediaPlayer.setPosition(0);
        m_mediaPlayer.play();
        m_playing = true;
        markAudioPlayed(m_currentSong);
        emit playingChanged();
        return;
    }

    const int currentIndex = m_audioList.indexOf(m_currentSong);
    const bool atEnd = currentIndex >= 0 && currentIndex + 1 >= m_audioList.length();
    if (atEnd && !m_shuffle && m_repeatMode == 0) {
        m_playing = false;
        emit playingChanged();
        return;
    }

    switchToNextSong();
    playCurrent();
}

void PlayerController::playCurrent()
{
    if (!m_currentSong)
        return;

    m_playing = true;
    markAudioPlayed(m_currentSong);
    emit playingChanged();
    m_mediaPlayer.play();
}

void PlayerController::markAudioPlayed(AudioInfo *audioInfo)
{
    markAudioPlayedAt(audioInfo, QDateTime::currentDateTime());
}

void PlayerController::markAudioPlayedAt(AudioInfo *audioInfo, const QDateTime &playedAt)
{
    if (!audioInfo || !playedAt.isValid())
        return;

    const int row = m_audioList.indexOf(audioInfo);
    if (row < 0)
        return;

    m_lastPlayedAtBySong.insert(audioInfo, playedAt);
    emit dataChanged(QAbstractListModel::index(row, 0),
                     QAbstractListModel::index(row, 0),
                     QList<int>{AudioLastPlayedAtRole,
                                AudioPlayedTodayRole,
                                AudioPlayedThisWeekRole,
                                AudioPlayedThisMonthRole});
    emit playHistoryChanged();
}

bool PlayerController::playedToday(AudioInfo *audioInfo) const
{
    const QDateTime playedAt = m_lastPlayedAtBySong.value(audioInfo);
    return playedAt.isValid() && playedAt.date() == QDate::currentDate();
}

bool PlayerController::playedWithinDays(AudioInfo *audioInfo, int days) const
{
    const QDateTime playedAt = m_lastPlayedAtBySong.value(audioInfo);
    if (!playedAt.isValid() || days <= 0)
        return false;

    const QDateTime cutoff(QDate::currentDate().addDays(-(days - 1)), QTime(0, 0));
    return playedAt >= cutoff;
}

int PlayerController::playedCountForDays(int days) const
{
    int count = 0;
    for (AudioInfo *audioInfo : m_audioList) {
        if (playedWithinDays(audioInfo, days))
            ++count;
    }
    return count;
}
