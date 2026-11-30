##########################################################################
# AVR helpers: firmware images, flashing, fuses, debugging.
#
#   avr_add_firmware(<target>)
#       Turns an existing executable target into AVR firmware:
#         <target>.elf, .hex (flash), .eep.hex (EEPROM), .lst, .map
#       and prints memory usage after every link. Adds the targets
#         <target>-flash         write flash via avrdude
#         <target>-flash-eeprom  write EEPROM via avrdude
#         <target>-simavr        run in simavr with a GDB server on :1234
#         <target>-avarice       flash via JTAG and start the AVaRICE GDB server
#
#   avr_add_fuse_targets()
#       fuses-read / fuses-write via avrdude using AVR_*_FUSE.
#
# Host tools are optional: the corresponding targets are only created
# when the tool is found.
##########################################################################

find_program(AVRDUDE_EXECUTABLE avrdude)
find_program(SIMAVR_EXECUTABLE simavr)
find_program(AVARICE_EXECUTABLE avarice)

# The avr-size shipped by Debian/Ubuntu (and Homebrew) is patched with an
# AVR-specific report (--format=avr) that shows usage against the MCU limits.
execute_process(
        COMMAND "${AVR_SIZE}" --help
        OUTPUT_VARIABLE _avr_size_help
        ERROR_VARIABLE _avr_size_help
)
if(_avr_size_help MATCHES "--mcu")
    set(AVR_SIZE_ARGS --format=avr --mcu=${AVR_MCU})
else()
    set(AVR_SIZE_ARGS -A)
endif()
unset(_avr_size_help)

set(_avrdude_base_args -p ${AVR_MCU} -c ${AVR_PROGRAMMER})
if(AVR_PROGRAMMER_PORT)
    list(APPEND _avrdude_base_args -P ${AVR_PROGRAMMER_PORT})
endif()
list(APPEND _avrdude_base_args ${AVRDUDE_EXTRA_ARGS})

function(avr_add_firmware target)
    if(NOT TARGET ${target})
        message(FATAL_ERROR "avr_add_firmware: '${target}' is not a target")
    endif()

    set_target_properties(${target} PROPERTIES SUFFIX ".elf")

    # Images are written next to the ELF (the default output directory).
    set(out_dir "${CMAKE_CURRENT_BINARY_DIR}")
    set(elf "$<TARGET_FILE:${target}>")
    set(hex "${out_dir}/${target}.hex")
    set(eep "${out_dir}/${target}.eep.hex")
    set(lst "${out_dir}/${target}.lst")
    set(map "${out_dir}/${target}.map")

    target_link_options(${target} PRIVATE "LINKER:-Map=${map}")

    add_custom_command(TARGET ${target} POST_BUILD
            COMMAND "${CMAKE_OBJCOPY}" -O ihex -R .eeprom -R .fuse -R .lock -R .signature "${elf}" "${hex}"
            COMMAND "${CMAKE_OBJCOPY}" -O ihex -j .eeprom --set-section-flags=.eeprom=alloc,load
                    --change-section-lma .eeprom=0 --no-change-warnings "${elf}" "${eep}"
            COMMAND "${CMAKE_COMMAND}" -DOBJDUMP=${CMAKE_OBJDUMP} -DINPUT=${elf} -DOUTPUT=${lst}
                    -P "${PROJECT_SOURCE_DIR}/cmake/scripts/objdump.cmake"
            COMMAND "${AVR_SIZE}" ${AVR_SIZE_ARGS} "${elf}"
            BYPRODUCTS "${hex}" "${eep}" "${lst}" "${map}"
            COMMENT "Creating HEX/EEPROM/listing for ${target}"
            VERBATIM
    )

    if(AVRDUDE_EXECUTABLE)
        add_custom_target(${target}-flash
                COMMAND "${AVRDUDE_EXECUTABLE}" ${_avrdude_base_args} -U "flash:w:${hex}:i"
                DEPENDS ${target}
                COMMENT "Flashing ${target} to ${AVR_MCU} via ${AVR_PROGRAMMER}"
                USES_TERMINAL
                VERBATIM
        )
        add_custom_target(${target}-flash-eeprom
                COMMAND "${AVRDUDE_EXECUTABLE}" ${_avrdude_base_args} -U "eeprom:w:${eep}:i"
                DEPENDS ${target}
                COMMENT "Writing EEPROM of ${target} to ${AVR_MCU} via ${AVR_PROGRAMMER}"
                USES_TERMINAL
                VERBATIM
        )
    endif()

    if(SIMAVR_EXECUTABLE)
        add_custom_target(${target}-simavr
                COMMAND "${SIMAVR_EXECUTABLE}" -g -m ${AVR_SIMAVR_MCU} -f ${AVR_F_CPU} "${elf}"
                DEPENDS ${target}
                COMMENT "simavr (${AVR_SIMAVR_MCU}): GDB server on localhost:1234 (Ctrl+C to stop)"
                USES_TERMINAL
                VERBATIM
        )
    endif()

    if(AVARICE_EXECUTABLE)
        set(avarice_args ${AVARICE_ARGS})
        if(AVR_PROGRAMMER_PORT)
            list(APPEND avarice_args --jtag ${AVR_PROGRAMMER_PORT})
        endif()
        add_custom_target(${target}-avarice
                COMMAND "${AVARICE_EXECUTABLE}" ${avarice_args} --erase --program --file "${elf}" :${AVR_GDB_PORT}
                DEPENDS ${target}
                COMMENT "AVaRICE: GDB server on localhost:${AVR_GDB_PORT} (Ctrl+C to stop)"
                USES_TERMINAL
                VERBATIM
        )
    endif()
endfunction()

function(avr_add_fuse_targets)
    if(NOT AVRDUDE_EXECUTABLE)
        return()
    endif()

    set(read_args)
    set(write_args)
    foreach(fuse IN ITEMS L H E)
        string(TOLOWER "${fuse}fuse" name)
        if(NOT "${AVR_${fuse}_FUSE}" STREQUAL "")
            list(APPEND read_args -U "${name}:r:-:h")
            list(APPEND write_args -U "${name}:w:${AVR_${fuse}_FUSE}:m")
        endif()
    endforeach()

    add_custom_target(fuses-read
            COMMAND "${AVRDUDE_EXECUTABLE}" ${_avrdude_base_args} ${read_args}
            COMMENT "Reading fuses of ${AVR_MCU}"
            USES_TERMINAL
            VERBATIM
    )
    add_custom_target(fuses-write
            COMMAND "${AVRDUDE_EXECUTABLE}" ${_avrdude_base_args} ${write_args}
            COMMENT "Writing fuses L=${AVR_L_FUSE} H=${AVR_H_FUSE} E=${AVR_E_FUSE} to ${AVR_MCU}"
            USES_TERMINAL
            VERBATIM
    )
endfunction()
