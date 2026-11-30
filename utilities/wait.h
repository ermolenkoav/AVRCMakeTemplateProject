#pragma once

#include <stdint.h>

/**
 * \brief Busy-waits for the given number of milliseconds.
 *
 * _delay_ms() needs a compile-time constant, so the delay is built from
 * 1 ms steps; the loop overhead adds a few cycles per millisecond.
 */
void wait(uint16_t ms);
