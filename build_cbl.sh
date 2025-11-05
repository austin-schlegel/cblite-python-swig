#!/usr/bin/env bash
set -e

# Usage: ./build_cbl.sh <commit-or-tag>
if [ -z "$1" ]; then
    echo "Usage: $0 <commit-or-tag>"
    exit 1
fi

CBL_REF=$1
echo "Building Couchbase Lite C at commit/tag: $CBL_REF"

# Paths
CBL_DIR=$(pwd)/couchbase-lite-C
BUILD_DIR=$CBL_DIR/build
INSTALL_DIR=$BUILD_DIR/output
BINDINGS_DIR=$(pwd)/bindings

# 1. Clone Couchbase Lite C if not present
if [ ! -d "$CBL_DIR" ]; then
    git clone https://github.com/couchbase/couchbase-lite-C.git
fi

# 2. Checkout specific commit or tag
cd $CBL_DIR
rm -rf vendor
git clean -xdf
git restore .
# git fetch --all --tags
git checkout $CBL_REF
git submodule update --init --recursive
cd ..

# 3. Create build directory
rm -rf $BUILD_DIR
mkdir -p $BUILD_DIR
cd $BUILD_DIR

# 4. Change cmake to not error out when getting warnings. This is helpful when using various compilers and linux setups. Then run CMake
sed -i 's/set(COMPILE_FLAGS   "${COMPILE_FLAGS}   -Wall -Werror")/set(COMPILE_FLAGS   "${COMPILE_FLAGS}   -Wall")/g' ../CMakeLists.txt
cmake -DCMAKE_BUILD_TYPE=MinSizeRel -DCMAKE_INSTALL_PREFIX=$INSTALL_DIR ..

# 5. Build and install Couchbase Lite C
make -j
make install

# 6. Build Python bindings via SWIG
cd ..
./generate_bindings.sh
