# AVR CMake Template Project

A C++23 project template for 8-bit AVR microcontrollers, built with CMake inside Docker.
No toolchain is installed on the host: compiler, CMake, simulator, debugger and programmers
all live in a Docker image based on the current Ubuntu LTS.

The project is configured for **ATmega64 @ 16 MHz** by default. The sample application blinks
an LED on `PB1`.

## Using the template

Nothing in the repository depends on its name: the project and the firmware are named after
the repository folder. To start a new project:

1. Copy the repository (or press **Use this template** on GitHub — enable it in the repository
   settings under *Template repository*) and give the folder/repository the project name, e.g. `rotor`. The firmware becomes `rotor.elf`, the targets
   `rotor-flash`, `rotor-simavr`, …, and `FW_NAME` in `version.h` is `"rotor"`.
2. Set the hardware in `cmake/mcuOptions.cmake` and the version in the root `CMakeLists.txt`
   (`project(... VERSION ...)`).
3. Replace the sample code in `app/`, `utilities/`, `libraries/`.

Characters that are not valid in a CMake target name are replaced with `_`
(`my project` → `my_project`). To use a name that differs from the folder, configure with
`-DFIRMWARE_NAME=<name>`. After renaming the folder, delete `build/` (CMake caches absolute paths).

Below, `<name>` stands for that name.

## Toolchain

`docker/Dockerfile` — Ubuntu 26.04 LTS packages only:

| Tool          | Version |
|---------------|---------|
| avr-gcc       | 14.3    |
| avr-libc      | 2.2.1   |
| avr-binutils  | 2.43.50 |
| avr-gdb       | 15.1    |
| CMake / Ninja | 4.2.3 / 1.13 |
| simavr        | 1.6     |
| AVaRICE       | 2.14    |
| avrdude       | 7.1     |

The only host requirement is Docker (Docker Desktop on macOS/Windows).

## Layout

```
.
├── .github/workflows/cpp.yml # CI: build in Docker, artifacts, releases
├── CMakeLists.txt            # root: toolchain → project() → options → subdirectories
├── CMakePresets.json         # debug / release / relwithdebinfo / ci
├── docker/
│   ├── Dockerfile            # toolchain image
│   └── compose.yaml          # "avr" service: the dev container
├── cmake/
│   ├── toolchain/avr-gcc.cmake  # CMake toolchain file
│   ├── mcuOptions.cmake      # MCU, clock, fuses, programmer (cache variables)
│   ├── compilerOptions.cmake # standards, warnings, AVR flags
│   ├── avr.cmake             # avr_add_firmware(), fuse targets
│   ├── printInfo.cmake       # configuration summary
│   └── scripts/              # build-time helpers (version.h, listing)
├── app/                      # firmware executable (main.cpp)
├── utilities/                # "utilities" library: CLed (blink), wait()
├── libraries/                # one subdirectory per library (uart — stub)
└── resources/version.h.in    # template of the generated version.h
```

## Quick start

```bash
docker compose -f docker/compose.yaml build      # once, ~1 min
docker compose -f docker/compose.yaml run --rm avr cmake --workflow --preset release
```

All `docker compose` commands are run from the repository root. The image is a
project-independent toolchain shared by all projects made from the template; the repository is
mounted at the same path as on the host.

Firmware lands in `build/release/app/`:

| File             | Purpose                                 |
|------------------|-----------------------------------------|
| `<name>.elf`     | image with debug info                   |
| `<name>.hex`     | flash image (Intel HEX)                 |
| `<name>.eep.hex` | EEPROM image                            |
| `<name>.lst`     | disassembly with interleaved source     |
| `<name>.map`     | linker map                              |

Memory usage against the MCU limits is printed after every link.

An interactive shell in the container: `docker compose -f docker/compose.yaml run --rm avr`.

On Linux, add `--user "$(id -u):$(id -g)"` to `docker compose ... run` so that `build/` is not
owned by root.

## Presets

| Preset           | Flags                    | Purpose                              |
|------------------|--------------------------|--------------------------------------|
| `debug`          | `-Og -g`                 | step-by-step debugging               |
| `release`        | `-Os`                    | production firmware                  |
| `relwithdebinfo` | `-Os -g`                 | production code with debug info      |
| `ci`             | `-Os`, warnings = errors | CI (`cmake --workflow --preset ci`)  |

All configurations are optimized: `util/delay.h` and code size on an 8-bit MCU require it.
Each preset builds into `build/<preset>/`.

```bash
docker compose -f docker/compose.yaml run --rm avr cmake --preset debug
docker compose -f docker/compose.yaml run --rm avr cmake --build --preset debug
```

## CMake targets

| Target                | What it does                                                 |
|-----------------------|--------------------------------------------------------------|
| `<name>` (in `all`)   | `.elf`, `.hex`, `.eep.hex`, `.lst`, `.map`, size report      |
| `<name>-flash`        | write flash via avrdude                                      |
| `<name>-flash-eeprom` | write EEPROM via avrdude                                     |
| `<name>-simavr`       | run in simavr with a GDB server on `:1234`                   |
| `<name>-avarice`      | program via JTAG and start the AVaRICE GDB server on `:4242` |
| `fuses-read`          | read fuses via avrdude                                       |
| `fuses-write`         | write `AVR_L_FUSE` / `AVR_H_FUSE` / `AVR_E_FUSE`             |

## Configuration

Hardware settings are cache variables in `cmake/mcuOptions.cmake`. Override them with `-D`
or, permanently, in a git-ignored `CMakeUserPresets.json`:

```json
{
  "version": 10,
  "configurePresets": [
    { "name": "my-board", "inherits": "release",
      "cacheVariables": { "AVR_PROGRAMMER_PORT": "/dev/ttyUSB0" } }
  ]
}
```

| Variable              | Default     | Description                                         |
|-----------------------|-------------|-----------------------------------------------------|
| `FIRMWARE_NAME`       | folder name | project / firmware / target name                    |
| `AVR_MCU`             | `atmega64`  | `-mmcu` value                                       |
| `AVR_F_CPU`           | `16000000`  | clock in Hz → `F_CPU`                               |
| `AVR_L_FUSE`          | `0xFF`      | external crystal, slowly rising power, BOD off      |
| `AVR_H_FUSE`          | `0x89`      | CKOPT, JTAG, SPI on; OCDEN off (`0x09` for OCD)     |
| `AVR_E_FUSE`          | `0xFF`      | native ATmega64 mode (M103C off), WDTON off         |
| `AVR_PROGRAMMER`      | `jtag1`     | avrdude `-c` (`avrdude -c ?` lists ids)             |
| `AVR_PROGRAMMER_PORT` | *(empty)*   | avrdude `-P` / AVaRICE `--jtag`                     |
| `AVRDUDE_EXTRA_ARGS`  | *(empty)*   | extra avrdude arguments                             |
| `AVR_SIMAVR_MCU`      | `atmega128` | simavr core (see below)                             |
| `AVARICE_ARGS`        | `--mkI`     | AVaRICE interface arguments                         |
| `AVR_GDB_PORT`        | `4242`      | AVaRICE GDB server port                             |

> **Check the fuses against the datasheet before `fuses-write`.** The defaults select an
> external 16 MHz crystal; on a board without one the chip stops responding until an external
> clock is applied. Factory defaults are `L=0xE1 H=0x99 E=0xFD` (internal 1 MHz RC,
> ATmega103 compatibility mode).

Warnings can be made fatal for any preset with `-DCMAKE_COMPILE_WARNING_AS_ERROR=ON`.

## Debugging in the simulator

```bash
# terminal 1: container with a fixed name, simavr GDB server
docker compose -f docker/compose.yaml run --rm --name avr-dev avr
cmake --preset debug && cmake --build --preset debug --target <name>-simavr

# terminal 2: avr-gdb in the same container
docker exec -it avr-dev avr-gdb build/debug/app/<name>.elf -ex "target remote :1234"
```

simavr has no ATmega64 core, so `AVR_SIMAVR_MCU` defaults to `atmega128`: same peripherals and
vector table, larger memories.

To attach a debugger on the host instead, start the container with
`docker compose -f docker/compose.yaml run --rm --service-ports avr` — ports 1234 (simavr) and
4242 (AVaRICE) are published.

The Ubuntu `gdb-avr` package prints `Python Exception ... _execute_unwinders function is missing`;
this is a packaging issue and does not affect debugging.

## Flashing and JTAG debugging

The programmer must be visible inside the container.

- **Linux:** uncomment `devices:` in `docker/compose.yaml` (e.g. `/dev/ttyUSB0`), set
  `AVR_PROGRAMMER_PORT` to the same path and run
  `cmake --build --preset release --target <name>-flash` (or `<name>-avarice`) in the container.
- **macOS / Windows:** Docker Desktop cannot pass USB or serial devices into containers.
  Either flash from a Linux machine, or bridge the serial port to TCP on the host and point
  avrdude at it with `-DAVR_PROGRAMMER_PORT=net:host.docker.internal:<port>`
  (works for serial programmers such as `jtag1`; the bridge itself, e.g. `socat`, is a host tool).

For JTAG debugging `JTAGEN` and `OCDEN` must be programmed (`AVR_H_FUSE=0x09`).

## CLion

1. **Settings → Build, Execution, Deployment → Toolchains → + → Docker**, image
   `avr-dev:ubuntu-26.04` (build it first with `docker compose -f docker/compose.yaml build`).
2. **Settings → … → CMake**: enable the presets from `CMakePresets.json` and select the Docker
   toolchain for them.

Without the Docker toolchain CLion cannot configure the project (there is no avr-gcc on the host).

## Adding code

- **New library:** create `libraries/<name>/` with
  ```cmake
  add_library(<name> STATIC <name>.cpp)
  target_sources(<name> PUBLIC FILE_SET HEADERS FILES <name>.h)
  ```
  add `add_subdirectory(<name>)` to `libraries/CMakeLists.txt` and link it in
  `app/CMakeLists.txt`. The header directory propagates to everything that links the library.
- **Another firmware:** `add_executable(...)` + `avr_add_firmware(<target>)`.
- C++ is compiled with `-fno-exceptions -fno-rtti -fno-threadsafe-statics`: there is no
  standard library runtime on AVR.

## Version information

`version.h` is generated in the build directory on every build (it is rewritten only when the
content changes, so it causes no unnecessary rebuilds). Link the `version` target to use it:

| Macro              | Value                                                   |
|--------------------|---------------------------------------------------------|
| `FW_NAME`          | project name (`FIRMWARE_NAME`)                          |
| `FW_VERSION`       | `project(VERSION)` from the root `CMakeLists.txt`       |
| `FW_VERSION_MAJOR/MINOR/PATCH` | its components                              |
| `FW_BUILD_NUMBER`  | number of commits on the current branch                 |
| `FW_GIT_HASH`      | short commit hash                                       |
| `FW_GIT_DIRTY`     | `1` if built with uncommitted changes                   |

## CI

`.github/workflows/cpp.yml` runs on pushes and pull requests to `main`/`dev`, on `*.*.*` tags
and manually (*Run workflow*, available once the file is on the default branch).

| Job       | When             | What it does                                                        |
|-----------|------------------|---------------------------------------------------------------------|
| `build`   | always           | builds the Docker image, runs `cmake --workflow --preset ci` (warnings are errors), uploads `.elf`/`.hex`/`.map` as the `firmware` artifact |
| `release` | tags `*.*.*`     | publishes a GitHub release with the `.elf`/`.hex` files             |

The workflow has read-only permissions; only `release` may write (`contents: write`).
A newer push to the same branch or PR cancels the running build. The checkout fetches the full
history, so `FW_BUILD_NUMBER` matches local builds.

To publish a release:

```bash
git tag 1.0.0 && git push origin 1.0.0
```

Remember to bump `project(... VERSION ...)` in `CMakeLists.txt` to match the tag.

## Licenses

The `CLed` class in `utilities/blink.*` is based on the
[cmake-avr](https://github.com/mkleemann/cmake-avr) examples by Matthias Kleemann
("THE ANY BEVERAGE-WARE LICENSE").
