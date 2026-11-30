add_executable(${PROJECT_NAME} main.cpp)

target_link_libraries(${PROJECT_NAME} PRIVATE
        utilities
        uart
        version
)

# .elf/.hex/.eep.hex/.lst/.map + flash/simavr/avarice targets
avr_add_firmware(${PROJECT_NAME})
