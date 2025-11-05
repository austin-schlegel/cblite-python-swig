#!/usr/bin/env bash
set -e

# Paths
CBL_DIR=$(pwd)/couchbase-lite-C      # adjust if headers are elsewhere
INCLUDE_DIRS=(
    "$CBL_DIR/build/output/include"
    "$CBL_DIR/build/output/include/fleece"
)
BINDINGS_DIR=$(pwd)/bindings                  # script lives in bindings folder

# Output include flags for SWIG
INCLUDE_FLAGS=""
for dir in "${INCLUDE_DIRS[@]}"; do
    INCLUDE_FLAGS="$INCLUDE_FLAGS -I$dir"
done

echo "Generating Python bindings using SWIG..."

# Path to SWIG interface
SWIG_INTERFACE="$BINDINGS_DIR/couchbase_lite.i"

# Run SWIG (C++ mode)
swig -c++ -python $INCLUDE_FLAGS "$SWIG_INTERFACE"

echo "SWIG wrapper generated: couchbase_lite_wrap.c"
echo "You can now build the Python extension with:"
echo "  python3 setup.py build_ext --inplace"
