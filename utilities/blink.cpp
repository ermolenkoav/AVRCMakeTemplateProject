/**
 * \file blink.cpp
 * \brief Simple port access class for LEDs.
 */

#include "blink.h"

CppLed::CppLed(volatile uint8_t *port, volatile uint8_t *ddr, uint8_t pin)
    : m_port(port)
    , m_mask(static_cast<uint8_t>(1U << pin))
{
    *ddr |= m_mask;
}

void CppLed::on()
{
    *m_port |= m_mask;
}

void CppLed::off()
{
    *m_port &= static_cast<uint8_t>(~m_mask);
}

void CppLed::toggle()
{
    *m_port ^= m_mask;
}
