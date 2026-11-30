cmake_minimum_required(VERSION 4.2.3)

# Default to the AVR toolchain when it is not given explicitly
# (CMakePresets.json sets it as well).
if(NOT CMAKE_TOOLCHAIN_FILE)
    set(CMAKE_TOOLCHAIN_FILE "${CMAKE_CURRENT_SOURCE_DIR}/cmake/toolchain/avr-gcc.cmake" CACHE FILEPATH "Toolchain file")
endif()

# The project (and the firmware: <name>.elf/.hex, <name>-flash, ...) is named after
# the repository folder, so a copy of the template only needs to be renamed.
# Characters that are not allowed in target names are replaced with '_'.
# Set FIRMWARE_NAME to use another name.
get_filename_component(_folder_name "${CMAKE_CURRENT_SOURCE_DIR}" NAME)
string(REGEX REPLACE "[^A-Za-z0-9_.+-]" "_" _folder_name "${_folder_name}")
set(FIRMWARE_NAME "${_folder_name}" CACHE STRING "Project and firmware name (default: repository folder name)")
unset(_folder_name)

project(${FIRMWARE_NAME}
        VERSION 0.1.0
        DESCRIPTION "AVR firmware"
        LANGUAGES C CXX
)

include(cmake/mcuOptions.cmake)
include(cmake/compilerOptions.cmake)
include(cmake/avr.cmake)

add_subdirectory(resources)
add_subdirectory(utilities)
add_subdirectory(libraries)
add_subdirectory(app)

avr_add_fuse_targets()

include(cmake/printInfo.cmake)
