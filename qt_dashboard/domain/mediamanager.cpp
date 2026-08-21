#include "mediamanager.h"

#include "../audio/audioinfo.h"
#include "../audio/playercontroller.h"

#include <algorithm>

MediaManager::MediaManager(PlayerController *playerController, QObject *parent)
    : QObject(parent),
      m_playerController(playerController)
{
    if (!m_playerController)
        return;

    connect(m_playerController, &PlayerController::playingChanged,
            this, &MediaManager::mediaStateChanged);
    connect(m_playerController, &PlayerController::currentSongChanged,
            this, &MediaManager::mediaStateChanged);
    connect(m_playerController, &PlayerController::systemVolumeChanged,
            this, &MediaManager::mediaStateChanged);
    connect(m_playerController, &PlayerController::shuffleChanged,
            this, &MediaManager::mediaStateChanged);
    connect(m_playerController, &PlayerController::repeatModeChanged,
            this, &MediaManager::mediaStateChanged);
    connect(m_playerController, &PlayerController::libraryChanged,
            this, &MediaManager::mediaStateChanged);
}

bool MediaManager::playing() const
{
    return m_playerController && m_playerController->playing();
}

QString MediaManager::currentTitle() const
{
    if (!m_playerController || !m_playerController->currentSong())
        return QStringLiteral("No song");
    return m_playerController->currentSong()->title();
}

QString MediaManager::currentArtist() const
{
    if (!m_playerController || !m_playerController->currentSong())
        return {};
    return m_playerController->currentSong()->authorName();
}

double MediaManager::volume() const
{
    return m_playerController ? m_playerController->systemVolume() : 0.0;
}

bool MediaManager::shuffle() const
{
    return m_playerController && m_playerController->shuffle();
}

int MediaManager::repeatMode() const
{
    return m_playerController ? m_playerController->repeatMode() : 0;
}

int MediaManager::librarySize() const
{
    return m_playerController ? m_playerController->rowCount({}) : 0;
}

void MediaManager::playPause()
{
    if (m_playerController)
        m_playerController->playPause();
}

void MediaManager::next()
{
    if (m_playerController)
        m_playerController->switchToNextSong();
}

void MediaManager::previous()
{
    if (m_playerController)
        m_playerController->switchToPreviousSong();
}

void MediaManager::setVolume(double value)
{
    if (!m_playerController)
        return;

    m_playerController->setSystemVolume(std::max(0.0, std::min(1.0, value)));
}

void MediaManager::refresh()
{
    emit mediaStateChanged();
}
