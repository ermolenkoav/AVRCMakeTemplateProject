##########################################################################
# version.h: project version + git data, regenerated on every build
##########################################################################
find_package(Git QUIET)

set(VERSION_HEADER "${CMAKE_CURRENT_BINARY_DIR}/include/version.h")

add_custom_target(version_header
        COMMAND "${CMAKE_COMMAND}"
                -DINPUT=${CMAKE_CURRENT_SOURCE_DIR}/version.h.in
                -DOUTPUT=${VERSION_HEADER}
                -DSOURCE_DIR=${PROJECT_SOURCE_DIR}
                -DGIT_EXECUTABLE=${GIT_EXECUTABLE}
                -DPROJECT_NAME=${PROJECT_NAME}
                -DPROJECT_VERSION=${PROJECT_VERSION}
                -DPROJECT_VERSION_MAJOR=${PROJECT_VERSION_MAJOR}
                -DPROJECT_VERSION_MINOR=${PROJECT_VERSION_MINOR}
                -DPROJECT_VERSION_PATCH=${PROJECT_VERSION_PATCH}
                -P ${PROJECT_SOURCE_DIR}/cmake/scripts/version.cmake
        BYPRODUCTS "${VERSION_HEADER}"
        COMMENT "Updating version.h"
        VERBATIM
)

add_library(version INTERFACE)
target_include_directories(version INTERFACE "${CMAKE_CURRENT_BINARY_DIR}/include")
add_dependencies(version version_header)
