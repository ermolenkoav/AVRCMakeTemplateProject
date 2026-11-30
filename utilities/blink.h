#pragma once
/**
 * \file blink.h
 * \brief Simple port access class for LEDs.
 *
 * Based on the CLed example from cmake-avr by Matthias Kleemann
 * (THE ANY BEVERAGE-WARE LICENSE).
 */

#include <stdint.h>

/**
 * \brief Simple access class for LEDs.
 */
class CLed
{
public:
    /**
     * \brief Configures the LED pin as output.
     * \param port PORTx register of the LED
     * \param ddr  DDRx register of the LED
     * \param pin  bit number of the LED in the port
     */
    CLed(volatile uint8_t *port, volatile uint8_t *ddr, uint8_t pin);

    CLed(const CLed &) = delete;
    CLed &operator=(const CLed &) = delete;

    //! switches the LED on
    void on();
    //! switches the LED off
    void off();
    //! toggles the LED
    void toggle();

private:
    volatile uint8_t *m_port; //!< LED port register
    uint8_t m_mask;           //!< bit mask of the LED pin
};
