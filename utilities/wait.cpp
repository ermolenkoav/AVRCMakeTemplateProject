#include "wait.h"

#include <util/delay.h>

void wait(uint16_t ms)
{
    while (ms-- > 0)
    {
        _delay_ms(1);
    }
}
