````markdown
# Couchbase Lite C Python Bindings (SWIG Attempt)

## Overview

This project explored generating **Python bindings** for the [Couchbase Lite C library](https://github.com/couchbase/couchbase-lite-C) using **SWIG** (Simplified Wrapper and Interface Generator).

The goal was to automate the process of exposing the Couchbase Lite C API to Python — replacing the more manual approach previously used with **CFFI**.

---

## Approach

1. **Couchbase Lite C** (version 3.2.4) was cloned and built locally:

```bash
cmake -DCMAKE_BUILD_TYPE=MinSizeRel -DCMAKE_INSTALL_PREFIX=`pwd`/output ..
make install
````

This produced headers under:

```
build/output/include/cbl/
build/output/fleece/
```

2. A SWIG interface file (`couchbase_lite.i`) was created to include the core Couchbase Lite C and Fleece headers:

```swig
%module couchbase_lite

%{
#include "fleece/Fleece.h"
#include "fleece/FLSlice.h"
#include "cbl/CBLBase.h"
#include "cbl/CBLBlob.h"
#include "cbl/CBLDatabase.h"
#include "cbl/CBLDocument.h"
#include "cbl/CBLLog.h"
#include "cbl/CBLQuery.h"
#include "cbl/CBLReplicator.h"
%}

%include "fleece/Fleece.h"
%include "fleece/FLSlice.h"
%include "cbl/CBLBase.h"
%include "cbl/CBLBlob.h"
%include "cbl/CBLDatabase.h"
%include "cbl/CBLDocument.h"
%include "cbl/CBLLog.h"
%include "cbl/CBLQuery.h"
%include "cbl/CBLReplicator.h"
```

3. The bindings were generated using SWIG in **C++ mode**:

```bash
swig -c++ -python -I../couchbase-lite-C/build/output/include \
     -I../couchbase-lite-C/build/output/fleece \
     couchbase_lite.i
```

4. The wrapper was compiled with Python:

```bash
python3 setup.py build_ext --inplace CC=g++ CXX=g++
```

---

## Problems Encountered

Despite multiple adjustments, SWIG consistently failed to process the Couchbase Lite C headers:

### 1. Syntax errors across multiple headers

```
CBLBase.h:37: Error: Syntax error in input(1)
CBLBlob.h:57: Error: Syntax error - possibly a missing semicolon (';')
CBLDatabase.h:80: Error: Syntax error in input(1)
CBLDocument.h:29: Error: Syntax error - possibly a missing semicolon (';')
CBLLog.h:42: Error: Syntax error in input(1)
CBLQuery.h:60: Error: Syntax error - possibly a missing semicolon (';')
CBLReplicator.h:34: Error: Syntax error - possibly a missing semicolon (';')
```

### 2. Root causes

* **Modern C++ features** in the headers
  Many Couchbase Lite headers are “C-first” but contain inline C++ operators and constructs like:

```c++
explicit operator bool() const noexcept FLPURE { return buf != nullptr; }
```

SWIG supports limited C++, but struggles with these modern features.

* **Macros and attributes**
  Macros such as `FLPURE`, `FL_NULLABLE`, `CBLAPI`, and `CBL_DEPRECATED` expand into compiler-specific attributes and annotations that confuse SWIG’s parser.

* **`extern "C"` blocks with inline code**
  Several headers combine `extern "C"` linkage with inline C++ functions, which SWIG fails to parse correctly even in C++ mode.

* **Header interdependencies**
  Each header includes multiple other headers, making it difficult to isolate only the pure C API for wrapping.

---

## Attempts to Fix

* Added macro stubs to neutralize problematic attributes:

```c
#define FLPURE
#define FL_NULLABLE
```

* Switched to `-c++` mode in SWIG.
* Compiled with `g++` instead of `gcc`.
* Limited the `%include` set to only basic headers (e.g., `CBLBase.h`, `FLSlice.h`).
* Wrapped headers inside `#ifndef SWIG` guards to hide C++-only code.

None of these changes resolved the fundamental parsing issues.

---

## Conclusion

### ❌ SWIG is **not a viable tool** for generating full Python bindings for Couchbase Lite C.

The Couchbase Lite C and Fleece headers:

* Contain embedded modern C++ constructs.
* Depend on complex macros and attributes.
* Have cross-included definitions that confuse SWIG’s parser.

These characteristics make the codebase **too complex for SWIG’s parser**, even in C++ mode.

---

## Recommended Path Forward

### ✅ Use **CFFI (C Foreign Function Interface)**

* The Couchbase team already uses CFFI for their Python bindings.
* CFFI directly interfaces with the compiled shared library (`libcblite.so`) without parsing C++ headers.
* Function prototypes can be manually declared or partially auto-generated from header files.

CFFI avoids SWIG’s parsing limitations and provides a reliable, maintainable bridge between Python and the Couchbase Lite C API.

---

## Summary

| Approach               | Result                                 | Notes                                          |
| ---------------------- | -------------------------------------- | ---------------------------------------------- |
| SWIG (C mode)          | ❌ Fails immediately                    | Doesn’t handle modern C++ features             |
| SWIG (C++ mode)        | ❌ Fails on macros and inline operators | SWIG parser not robust enough                  |
| Manual macro stripping | ⚠️ Builds partially                    | Fragile and unmaintainable                     |
| CFFI                   | ✅ Recommended                          | Actively used by Couchbase for Python bindings |

---

## Next Steps

1. Drop the SWIG-based approach.
2. Implement Python bindings using **CFFI**, targeting only the C API exposed in:

   * `CouchbaseLite.h`
   * `Fleece.h`
3. Load `libcblite.so` dynamically and manually bind only the required symbols for your application.

---

**Status:** *SWIG attempt deprecated. Moving forward with CFFI implementation.*

```
```
