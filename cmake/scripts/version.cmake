# Generates version.h at build time, so the git data is current without re-running CMake.
# configure_file() only touches OUTPUT when the content changes, so nothing is rebuilt
# unless the version actually changed.
#
# cmake -DINPUT=<version.h.in> -DOUTPUT=<version.h> -DSOURCE_DIR=<repo> -DGIT_EXECUTABLE=<git>
#       -DPROJECT_NAME=... -DPROJECT_VERSION=... -DPROJECT_VERSION_MAJOR=...
#       -DPROJECT_VERSION_MINOR=... -DPROJECT_VERSION_PATCH=... -P version.cmake

set(BUILD_NUMBER 0)
set(GIT_HASH "unknown")
set(GIT_DIRTY 0)

if(GIT_EXECUTABLE)
    execute_process(
            COMMAND "${GIT_EXECUTABLE}" rev-list --count HEAD
            WORKING_DIRECTORY "${SOURCE_DIR}"
            OUTPUT_VARIABLE _count OUTPUT_STRIP_TRAILING_WHITESPACE
            RESULT_VARIABLE _result ERROR_QUIET
    )
    if(_result EQUAL 0)
        set(BUILD_NUMBER "${_count}")
    endif()

    execute_process(
            COMMAND "${GIT_EXECUTABLE}" rev-parse --short=8 HEAD
            WORKING_DIRECTORY "${SOURCE_DIR}"
            OUTPUT_VARIABLE _hash OUTPUT_STRIP_TRAILING_WHITESPACE
            RESULT_VARIABLE _result ERROR_QUIET
    )
    if(_result EQUAL 0)
        set(GIT_HASH "${_hash}")
    endif()

    execute_process(
            COMMAND "${GIT_EXECUTABLE}" status --porcelain --untracked-files=no
            WORKING_DIRECTORY "${SOURCE_DIR}"
            OUTPUT_VARIABLE _status OUTPUT_STRIP_TRAILING_WHITESPACE
            RESULT_VARIABLE _result ERROR_QUIET
    )
    if(_result EQUAL 0 AND NOT _status STREQUAL "")
        set(GIT_DIRTY 1)
    endif()
endif()

configure_file("${INPUT}" "${OUTPUT}" @ONLY)
