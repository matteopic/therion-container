FROM ubuntu:26.04 AS root

# Check required libraries and environments in .\therion\.github\workflows\cmake.yml
ARG CC=gcc
ARG CXX=g++
ARG TYPE=Release
ARG PKGS="catch2 libwxgtk3.2-dev libvtk9-dev"

## for apt to be noninteractive
ENV DEBIAN_FRONTEND=noninteractive
ENV DEBCONF_NONINTERACTIVE_SEEN=true

RUN \
    apt-get update && \
    apt-get upgrade -y && \
    apt-get install -y --no-install-recommends \
        texlive-binaries \
        texlive-metapost \
        texlive-lang-czechslovak \
        texlive-lang-cyrillic \
        libproj25 \
        libmagick++-7.q16-5 \
        libfmt10 \
        libshp4 \
        ghostscript \
        imagemagick \
        survex && \
    rm -rf /var/lib/apt/lists/*

FROM root AS compiling
ENV CC=$CC
ENV CXX=$CXX
ENV CTEST_OUTPUT_ON_FAILURE=1
RUN \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        cmake \
        $CXX \
        $CC \
        $PKGS \
        libproj-dev \
        libmagick++-dev \
        libshp-dev \
        ninja-build \
        tcl \
        clang-tidy \
        gettext \
        libfmt-dev \
        pkg-config && \
    rm -rf /var/lib/apt/lists/*

COPY ./therion /usr/src/therion/
WORKDIR /usr/src/therion/

RUN \
    mkdir build && cd build && \
    cmake -G Ninja \
        -DCMAKE_BUILD_TYPE=$TYPE \
        -DCMAKE_COMPILE_WARNING_AS_ERROR=ON \
        -DUSE_BUNDLED_SHAPELIB=OFF \
        -DBUILD_THERION=ON \
        -DBUILD_LOCH=OFF \
        -DBUILD_THBOOK=OFF \
        -DBUILD_XTHERION=OFF \
        -DCMAKE_CXX_FLAGS="-Wno-array-bounds -Wno-stringop-overflow" \
        ..

RUN \
    cmake --build build && \
    cmake --build build -t test && \
    cmake --build build -t samples-verify-crc -- -j 4 && \
    cmake --build build -t samples-verify-ref -- -j 4 && \
    cmake --build build -t install

FROM root
COPY --from=compiling /usr/local/bin/therion /usr/local/bin/
COPY --from=compiling /usr/local/etc/therion.ini /usr/local/etc/therion.ini

ENTRYPOINT ["/usr/local/bin/therion"]
