add_library(uart STATIC uart.cpp)
target_sources(uart PUBLIC FILE_SET HEADERS FILES uart.h)
