#ifndef CANFRAME_H
#define CANFRAME_H

#pragma once
#include <cstdint>

struct CANFrame {
    uint32_t id;
    uint8_t data[8];
};

#endif // CANFRAME_H
