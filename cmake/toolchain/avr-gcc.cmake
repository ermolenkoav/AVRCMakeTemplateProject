##########################################################################
# CMake toolchain file for avr-gcc.
#
# Usage:  cmake -DCMAKE_TOOLCHAIN_FILE=cmake/toolchain/avr-gcc.cmake ...
#         (CMakePresets.json and the root CMakeLists.txt already do this)
#
# The reference environment is the Docker image in docker/ (Ubuntu LTS packages).
# Lookup order for avr-gcc:
#   1. AVR_TOOLCHAIN_ROOT (CMake cache or environment variable): <root>/bin/avr-gcc
#   2. PATH
#
# This file only describes the compiler. MCU, clock, fuses and programmer
# live in cmake/mcuOptions.cmake.
##########################################################################

set(CMAKE_SYSTEM_NAME Generic)
set(CMAKE_SYSTEM_PROCESSOR avr)

if(NOT AVR_TOOLCHAIN_ROOT AND DEFINED ENV{AVR_TOOLCHAIN_ROOT})
    set(AVR_TOOLCHAIN_ROOT "$ENV{AVR_TOOLCHAIN_ROOT}")
endif()
set(AVR_TOOLCHAIN_ROOT "${AVR_TOOLCHAIN_ROOT}" CACHE PATH "Prefix of the avr-gcc installation (contains bin/avr-gcc)")

# Propagate the hints into try_compile() projects, which re-read this file.
list(APPEND CMAKE_TRY_COMPILE_PLATFORM_VARIABLES AVR_TOOLCHAIN_ROOT)

set(_avr_hints)
if(AVR_TOOLCHAIN_ROOT)
    list(APPEND _avr_hints "${AVR_TOOLCHAIN_ROOT}/bin")
endif()

find_program(AVR_GCC avr-gcc HINTS ${_avr_hints} REQUIRED)
get_filename_component(_avr_bin_dir "${AVR_GCC}" DIRECTORY)
get_filename_component(_avr_prefix "${_avr_bin_dir}" DIRECTORY)

# Binutils may be installed in another prefix than gcc, so PATH is searched too.
find_program(AVR_GXX     avr-g++     HINTS "${_avr_bin_dir}" REQUIRED)
find_program(AVR_AR      avr-gcc-ar  HINTS "${_avr_bin_dir}" REQUIRED)
find_program(AVR_RANLIB  avr-gcc-ranlib HINTS "${_avr_bin_dir}" REQUIRED)
find_program(AVR_OBJCOPY avr-objcopy HINTS "${_avr_bin_dir}" REQUIRED)
find_program(AVR_OBJDUMP avr-objdump HINTS "${_avr_bin_dir}" REQUIRED)
find_program(AVR_SIZE    avr-size    HINTS "${_avr_bin_dir}" REQUIRED)

set(CMAKE_C_COMPILER   "${AVR_GCC}")
set(CMAKE_CXX_COMPILER "${AVR_GXX}")
set(CMAKE_ASM_COMPILER "${AVR_GCC}")
set(CMAKE_AR           "${AVR_AR}"      CACHE FILEPATH "Archiver")
set(CMAKE_RANLIB       "${AVR_RANLIB}"  CACHE FILEPATH "Ranlib")
set(CMAKE_OBJCOPY      "${AVR_OBJCOPY}" CACHE FILEPATH "Objcopy")
set(CMAKE_OBJDUMP      "${AVR_OBJDUMP}" CACHE FILEPATH "Objdump")

# There is no host to run test executables on: only compile during checks.
set(CMAKE_TRY_COMPILE_TARGET_TYPE STATIC_LIBRARY)

# Never pick up host libraries/headers; programs (avrdude, simavr...) are host tools.
# avr-libc lives in <prefix>/avr (GCC default layout) or /usr/lib/avr (Debian/Ubuntu).
foreach(_avr_libc_dir "${_avr_prefix}/avr" "${_avr_prefix}/lib/avr")
    if(EXISTS "${_avr_libc_dir}/include/avr/io.h")
        set(CMAKE_FIND_ROOT_PATH "${_avr_libc_dir}")
        break()
    endif()
endforeach()
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)

# Per-configuration defaults. Every configuration is optimized:
# util/delay.h and code size on an 8-bit MCU both require it.
foreach(_lang C CXX ASM)
    set(CMAKE_${_lang}_FLAGS_DEBUG_INIT          "-Og -g")
    set(CMAKE_${_lang}_FLAGS_RELEASE_INIT        "-Os -DNDEBUG")
    set(CMAKE_${_lang}_FLAGS_RELWITHDEBINFO_INIT "-Os -g -DNDEBUG")
    set(CMAKE_${_lang}_FLAGS_MINSIZEREL_INIT     "-Os -DNDEBUG")
endforeach()

unset(_avr_hints)
unset(_avr_libc_dir)
unset(_avr_bin_dir)
unset(_avr_prefix)
unset(_lang)
