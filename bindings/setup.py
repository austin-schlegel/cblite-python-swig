from setuptools import setup, Extension
import os

# Paths
CBASE = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "couchbase-lite-C"))
INCLUDE_DIRS = [
    os.path.join(CBASE, "build", "output", "include"),
    os.path.join(CBASE, "build", "output", "fleece")
]
LIB_DIR = os.path.join(CBASE, "build", "output")  # adjust if different
LIBS = ["CouchbaseLiteC"]

module = Extension(
    "_couchbase_lite",
    sources=["couchbase_lite_wrap.c"],
    include_dirs=[INCLUDE_DIRS],
    libraries=LIBS,
    library_dirs=[LIB_DIR],
    extra_compile_args=["-std=c11", "-fPIC"],
)

setup(
    name="couchbase-lite",
    version="3.2.4",
    author="Your Name",
    description="Python bindings for Couchbase Lite C via SWIG",
    py_modules=["couchbase_lite"],
    ext_modules=[module],
)
