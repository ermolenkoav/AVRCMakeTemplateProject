/**
 * \file blink.cpp
 * \brief Simple port access class for LEDs.
 *
 * Based on the CLed example from cmake-avr by Matthias Kleemann
 * (THE ANY BEVERAGE-WARE LICENSE).
 */

#include "blink.h"

CLed::CLed(volatile uint8_t *port, volatile uint8_t *ddr, uint8_t pin)
    : m_port(port)
    , m_mask(static_cast<uint8_t>(1U << pin))
{
    *ddr |= m_mask;
}

void CLed::on()
{
    *m_port |= m_mask;
}

void CLed::off()
{
    *m_port &= static_cast<uint8_t>(~m_mask);
}

void CLed::toggle()
{
    *m_port ^= m_mask;
}
