# AVR development environment: compiler, CMake, simulator, debugger, programmers.
# Everything comes from the current Ubuntu LTS repositories.
FROM ubuntu:26.04

RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        gcc-avr \
        avr-libc \
        binutils-avr \
        gdb-avr \
        simavr \
        avarice \
        avrdude \
        cmake \
        ninja-build \
        git \
 && rm -rf /var/lib/apt/lists/*

# The sources are bind-mounted and may belong to another uid;
# let git (used for version.h) read them anyway.
RUN git config --system --add safe.directory '*'

WORKDIR /work
CMD ["bash"]
