# cmake -DOBJDUMP=<avr-objdump> -DINPUT=<elf> -DOUTPUT=<lst> -P objdump.cmake
# Writes a disassembly listing with interleaved source (portable replacement for '>' redirection).
execute_process(
        COMMAND "${OBJDUMP}" -h -S "${INPUT}"
        OUTPUT_FILE "${OUTPUT}"
        COMMAND_ERROR_IS_FATAL ANY
)
