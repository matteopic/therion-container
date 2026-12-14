# Agent Guidance

## Docker build target

The root `Dockerfile` is intended to build Therion in Release mode on the
newest Ubuntu version covered by `therion/.github/workflows/cmake.yml`. It
follows that workflow's Ubuntu 26.04 GCC/Release entry, except that only
Therion is built: Loch, thbook, and XTherion are disabled. It does not
represent the other Ubuntu matrix entries, or the macOS and Windows jobs.

The default build arguments select:

- `CC=gcc` and `CXX=g++`
- `TYPE=Release`
- `PKGS="catch2 libwxgtk3.2-dev libvtk9-dev"`

The `compiling` stage installs those matrix packages, the common Linux
workflow dependencies, and Tcl for Therion's generated build data. It
configures CMake with Ninja, warnings as errors,
system Shapelib, and the GCC Release warning suppressions
`-Wno-array-bounds -Wno-stringop-overflow`. Keep the CMake flags quoted as a
single argument when changing them.

The build stage runs the default build, unit tests, sample CRC and reference
checks, and the install target. `CTEST_OUTPUT_ON_FAILURE=1` makes test failures
show their output. Artifact upload from GitHub Actions is not part of the
Docker build.

The final image is based on the `root` stage, which contains runtime
dependencies. It copies in the installed Therion executable and
`/usr/local/etc/therion.ini`, then starts Therion as its entrypoint. Build-only
dependencies are kept out of the final image.

## Keeping CI and Docker aligned

When updating the newest Ubuntu GCC/Release entry in the workflow, check the
Docker base image, build arguments, package lists, CMake options, test
commands, sample checks, and install behavior for corresponding changes. The
workflow runner already provides GCC and G++; the Docker build installs them
explicitly. Changing `CC` or `CXX` through build arguments may also require
changing the compiler packages installed by the Dockerfile.
