#ifndef THREADSAFEQUEUE_H
#define THREADSAFEQUEUE_H

#pragma once
#include <queue>
#include <mutex>
#include <condition_variable>

template <typename T>
class ThreadSafeQueue {
public:
    void push(const T& item) {
        std::lock_guard<std::mutex> lock(m_mutex);
        m_queue.push(item);
        m_cv.notify_one();
    }

    bool pop(T& item) {
        std::unique_lock<std::mutex> lock(m_mutex);

        m_cv.wait(lock, [this]{
            return !m_queue.empty() || m_stopped;
        });

        if (m_stopped && m_queue.empty())
            return false;

        item = m_queue.front();
        m_queue.pop();
        return true;
    }

    void stop() {
        {
            std::lock_guard<std::mutex> lock(m_mutex);
            m_stopped = true;
        }
        m_cv.notify_all();  // 🔥 wake all waiting threads
    }

private:
    std::queue<T> m_queue;
    std::mutex m_mutex;
    std::condition_variable m_cv;
    bool m_stopped = false;
};

#endif
