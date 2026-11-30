##########################################################################
# Target hardware. All values are cache variables, so they can be
# overridden without editing this file:
#   cmake --preset release -DAVR_PROGRAMMER_PORT=/dev/tty.usbserial-AH0356TT
# or permanently in CMakeUserPresets.json (git-ignored).
##########################################################################

# MCU and clock
set(AVR_MCU   atmega64 CACHE STRING "Target MCU, avr-gcc -mmcu value (see 'avr-gcc --target-help')")
set(AVR_F_CPU 16000000 CACHE STRING "CPU clock in Hz (becomes F_CPU)")

# Fuses for ATmega64 + external 16 MHz crystal.
# Verify against the datasheet (section "Memory Programming") before writing:
# a wrong clock source fuse can make the chip unreachable without an external clock.
#
#   LFUSE 0xFF: CKSEL=1111 + SUT=11 -> external crystal >= 1 MHz, slowly rising power,
#               BOD disabled (0x1F = same with BOD enabled at 4.0 V).
#   HFUSE 0x89: CKOPT programmed (required for crystals above 8 MHz), JTAGEN and SPIEN
#               programmed, OCDEN unprogrammed, boot reset vector disabled.
#               Use 0x09 (OCDEN programmed) for on-chip debugging with AVaRICE.
#   EFUSE 0xFF: M103C unprogrammed -> native ATmega64 mode (the factory default 0xFD
#               enables ATmega103 compatibility mode), WDTON unprogrammed.
set(AVR_L_FUSE 0xFF CACHE STRING "Low fuse byte")
set(AVR_H_FUSE 0x89 CACHE STRING "High fuse byte")
set(AVR_E_FUSE 0xFF CACHE STRING "Extended fuse byte (leave empty for MCUs without one)")

# Programmer (avrdude). 'avrdude -c ?' lists programmer ids.
# jtag1 = Atmel JTAG ICE mkI and its clones (serial, usually via an FTDI adapter).
set(AVR_PROGRAMMER      jtag1 CACHE STRING "avrdude programmer id (-c)")
set(AVR_PROGRAMMER_PORT ""    CACHE STRING "avrdude port (-P), e.g. /dev/tty.usbserial-AH0356TT or usb; empty = avrdude default")
set(AVRDUDE_EXTRA_ARGS  ""    CACHE STRING "Extra avrdude arguments (;-separated list), e.g. -B;4")

# Debugging
# simavr has no ATmega64 core; ATmega128 has the same peripherals and vector table.
if(AVR_MCU STREQUAL "atmega64")
    set(_simavr_mcu atmega128)
else()
    set(_simavr_mcu ${AVR_MCU})
endif()
set(AVR_SIMAVR_MCU ${_simavr_mcu} CACHE STRING "MCU core used by simavr (see 'simavr --list-cores')")
unset(_simavr_mcu)

set(AVARICE_ARGS "--mkI" CACHE STRING "AVaRICE interface arguments (;-separated list), e.g. --mkI or --mkII")
set(AVR_GDB_PORT 4242    CACHE STRING "TCP port of the AVaRICE GDB server")
