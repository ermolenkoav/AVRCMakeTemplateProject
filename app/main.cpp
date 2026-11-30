#include <avr/io.h>

#include "blink.h"
#include "wait.h"

int main()
{
    CppLed led(&PORTB, &DDRB, PB1);

    while (true)
    {
        led.toggle();
        wait(500);
    }
}
