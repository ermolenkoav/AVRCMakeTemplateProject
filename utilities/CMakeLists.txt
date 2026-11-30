add_library(utilities STATIC
        blink.cpp
        wait.cpp
)
target_sources(utilities PUBLIC FILE_SET HEADERS FILES
        blink.h
        wait.h
)
