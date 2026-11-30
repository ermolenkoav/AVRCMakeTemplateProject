##########################################################################
# Build type (single-config generators only)
##########################################################################
set(AVR_BUILD_TYPES Debug Release RelWithDebInfo MinSizeRel)

get_property(_is_multi_config GLOBAL PROPERTY GENERATOR_IS_MULTI_CONFIG)
if(NOT _is_multi_config)
    if(NOT CMAKE_BUILD_TYPE)
        set(CMAKE_BUILD_TYPE Release CACHE STRING "Build type" FORCE)
    endif()
    set_property(CACHE CMAKE_BUILD_TYPE PROPERTY STRINGS ${AVR_BUILD_TYPES})
    if(NOT CMAKE_BUILD_TYPE IN_LIST AVR_BUILD_TYPES)
        message(FATAL_ERROR "Unknown CMAKE_BUILD_TYPE '${CMAKE_BUILD_TYPE}'. Use one of: ${AVR_BUILD_TYPES}")
    endif()
endif()
unset(_is_multi_config)

##########################################################################
# Language standards
##########################################################################
set(CMAKE_C_STANDARD 23)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

set(CMAKE_CXX_STANDARD 23)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
# C++20 modules are not used: skip the dependency scanning step
set(CMAKE_CXX_SCAN_FOR_MODULES OFF)

# Treat warnings as errors with -DCMAKE_COMPILE_WARNING_AS_ERROR=ON
# (built into CMake; the CI preset turns it on).

##########################################################################
# Flags for every target of the firmware.
# The whole project is built for a single MCU, so these are global.
##########################################################################
add_compile_definitions(F_CPU=${AVR_F_CPU}UL)

add_compile_options(
        -mmcu=${AVR_MCU}
        -Wall
        -Wextra
        -Wpedantic
        -Wshadow
        -Wundef
        -funsigned-char
        -funsigned-bitfields
        -fshort-enums
        -ffunction-sections
        -fdata-sections
        # No libstdc++/unwinder on AVR: disable features that need runtime support
        $<$<COMPILE_LANGUAGE:CXX>:-fno-exceptions>
        $<$<COMPILE_LANGUAGE:CXX>:-fno-rtti>
        $<$<COMPILE_LANGUAGE:CXX>:-fno-threadsafe-statics>
        $<$<COMPILE_LANGUAGE:CXX>:-fno-use-cxa-atexit>
)

add_link_options(
        -mmcu=${AVR_MCU}
        LINKER:--gc-sections
        LINKER:--relax
)
